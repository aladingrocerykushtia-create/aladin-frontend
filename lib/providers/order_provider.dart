import 'package:flutter/foundation.dart';
import '../utils/data_reload.dart';
import '../models/order.dart' as models;
import '../services/api_service.dart';
import '../config/api_config.dart';

class OrderProvider with ChangeNotifier {
  OrderProvider() {
    // Reload orders when auth changes (e.g., sign-in/sign-out)
    reloadCounter.addListener(() {
      fetchOrders(force: true);
    });
  }

  List<models.Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  bool _hasLoaded = false;

  List<models.Order> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLoaded => _hasLoaded;

  // Fetch all orders (admin) or user's orders
  Future<void> fetchOrders({bool force = false}) async {
    if (!force && _hasLoaded) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String url = ApiConfig.ordersUrl;

      // If userId is provided, it will be filtered by the backend based on auth
      // The backend automatically filters orders by userId for non-admin users

      final response = await ApiService.get(url, requiresAuth: true);

      if (response['success'] == true && response['orders'] != null) {
        final List<dynamic> ordersList = response['orders'] as List<dynamic>;
        _orders = ordersList.map((orderData) {
          final Map<String, dynamic> data = orderData as Map<String, dynamic>;
          return models.Order.fromMap(data, data['id'] as String);
        }).toList();
        _hasLoaded = true;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _hasLoaded = false;
      notifyListeners();
      debugPrint('Error fetching orders: $e');
      rethrow;
    }
  }

  // Get orders for a specific user
  // Note: The API automatically filters orders by user based on JWT token
  // This method is kept for compatibility but just calls fetchOrders()
  Future<void> fetchUserOrders(String userId) async {
    // The backend automatically filters by userId from the JWT token
    // No need for a separate endpoint
    await fetchOrders(force: false);
  }

  // Create a new order
  Future<String> createOrder(models.Order order) async {
    try {
      final response = await ApiService.post(ApiConfig.ordersUrl, {
        'items': order.items.map((item) {
          return {
            'goodId': item.productId,
            'name': item.productNameBn, // Using Bengali name
            'quantity': item.quantity,
            'price': item.unitPrice,
          };
        }).toList(),
        'deliveryAddress': order.deliveryLocation,
        'phone': order.userPhone,
        'notes': '', // Order model doesn't have notes field
      }, requiresAuth: true);

      if (response['success'] == true && response['id'] != null) {
        // Refresh orders after creating
        await fetchOrders(force: true);
        return response['id'] as String;
      } else {
        throw Exception('Failed to create order');
      }
    } catch (e) {
      debugPrint('Error creating order: $e');
      rethrow;
    }
  }

  // Update order status (Admin can update, User can cancel own order)
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/orders/$orderId';
      await ApiService.put(url, {'status': status}, requiresAuth: true);

      // Update local order
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index >= 0) {
        await fetchOrders(force: true); // Refresh to get updated data
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating order status: $e');
      rethrow;
    }
  }

  // Delete an order (Admin only)
  Future<void> deleteOrder(String orderId) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/orders/$orderId';
      await ApiService.delete(url, requiresAuth: true);

      _orders.removeWhere((order) => order.id == orderId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting order: $e');
      rethrow;
    }
  }

  // Get a specific order by ID
  Future<models.Order?> getOrderById(String orderId) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/orders/$orderId';
      final response = await ApiService.get(url, requiresAuth: true);

      if (response['success'] == true && response['order'] != null) {
        final Map<String, dynamic> data =
            response['order'] as Map<String, dynamic>;
        return models.Order.fromMap(data, orderId);
      }

      return null;
    } catch (e) {
      debugPrint('Error fetching order by ID: $e');
      rethrow;
    }
  }
}
