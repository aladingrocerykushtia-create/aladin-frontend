import 'package:flutter/foundation.dart';
import '../utils/data_reload.dart';
import '../models/product.dart';
import '../models/category.dart' as models;
import '../services/api_service.dart';
import '../config/api_config.dart';

class ProductProvider with ChangeNotifier {
  ProductProvider() {
    // Listen for global reload requests (triggered on auth change)
    reloadCounter.addListener(() {
      fetchProducts(force: true);
    });
  }

  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;
  bool _hasLoadedAll = false;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLoadedAll => _hasLoadedAll;

  // Extract unique categories from products
  List<models.Category> get categories {
    final categoryMap = <String, String>{};

    for (final product in _products) {
      if (product.categoryId.isNotEmpty &&
          !categoryMap.containsKey(product.categoryId)) {
        categoryMap[product.categoryId] = product.categoryId;
      }
    }

    return categoryMap.keys.map((categoryName) {
      return models.Category(
        id: categoryName,
        nameBn: _getCategoryNameBn(categoryName),
        nameEn: categoryName,
        icon: _getCategoryIcon(categoryName),
      );
    }).toList();
  }

  // Helper method to get Bengali category names
  String _getCategoryNameBn(String categoryName) {
    final Map<String, String> categoryNameMap = {
      'Fresh Market': 'কাঁচা বাজার',
      'Spices & Garnish': 'মসলা / Garnish',
      'Pantry': 'মুদিপণ্য',
      'Vegetables': 'সবজি',
      'Fruits': 'ফলমূল',
      'Meat & Fish': 'মাছ ও মাংস',
      'Dairy': 'দুগ্ধজাত',
      'Beverages': 'পানীয়',
    };
    return categoryNameMap[categoryName] ?? categoryName;
  }

  // Helper method to get category icons
  String _getCategoryIcon(String categoryName) {
    final Map<String, String> iconMap = {
      'Fresh Market': '🥬',
      'Spices & Garnish': '🌶️',
      'Pantry': '🛒',
      'Vegetables': '🥕',
      'Fruits': '🍎',
      'Meat & Fish': '🐟',
      'Dairy': '🥛',
      'Beverages': '🥤',
    };
    return iconMap[categoryName] ?? '📦';
  }

  // Fetch all goods
  Future<void> fetchProducts({
    int limit = 100,
    bool activeOnly = true,
    String? category,
    bool force = false,
  }) async {
    if (!force && _hasLoadedAll && (category == null || category.isEmpty)) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String url = ApiConfig.goodsUrl;
      final queryParams = <String>[];

      queryParams.add('limit=$limit');
      queryParams.add('activeOnly=$activeOnly');
      // NOTE: Category filtering is done locally to avoid overwriting the
      // full goods list (home screen categories depend on the full list).

      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await ApiService.get(url, requiresAuth: true);

      if (response['success'] == true && response['goods'] != null) {
        final List<dynamic> goodsList = response['goods'] as List<dynamic>;
        _products = goodsList.map((item) {
          final Map<String, dynamic> goodData = item as Map<String, dynamic>;
          final String id = goodData['id'] as String;
          final Map<String, dynamic> data =
              goodData['data'] as Map<String, dynamic>;

          return Product(
            id: id,
            categoryId: data['category'] as String? ?? '',
            nameBn: data['name'] as String? ?? '',
            nameEn: data['name'] as String? ?? '',
            unit: data['unit'] as String? ?? '',
            price: (data['perUnitPrice'] as num?)?.toDouble() ?? 0.0,
            available: data['available'] as bool? ?? true,
          );
        }).toList();
        _hasLoadedAll = true;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      debugPrint('Error fetching products: $e');
      rethrow;
    }
  }

  List<Product> productsByCategory(String categoryId) {
    if (categoryId.trim().isEmpty) return products;
    return _products.where((p) => p.categoryId == categoryId).toList();
  }

  // Search products
  Future<List<Product>> searchProducts(
    String query, {
    bool activeOnly = true,
    String? category,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    // Backend does not currently expose a search endpoint; search locally.
    // Ensure we have products loaded.
    if (_products.isEmpty) {
      await fetchProducts(activeOnly: activeOnly);
    }

    return _products.where((p) {
      if (category != null && category.isNotEmpty && p.categoryId != category) {
        return false;
      }
      return p.nameBn.toLowerCase().contains(q) ||
          p.nameEn.toLowerCase().contains(q);
    }).toList();
  }

  // Get products by category
  Future<void> fetchProductsByCategory(String category) async {
    // Deprecated: do not overwrite the full goods list when viewing a category.
    // Keep this method for compatibility; ensure full list is loaded.
    await fetchProducts(force: false);
  }

  // Get product by ID
  Future<Product?> getProductById(String id) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/goods/$id';
      final response = await ApiService.get(url, requiresAuth: true);

      if (response['success'] == true && response['good'] != null) {
        final Map<String, dynamic> data =
            response['good'] as Map<String, dynamic>;

        return Product(
          id: id,
          categoryId: data['category'] as String? ?? '',
          nameBn: data['name'] as String? ?? '',
          nameEn: data['name'] as String? ?? '',
          unit: data['unit'] as String? ?? '',
          price: (data['perUnitPrice'] as num?)?.toDouble() ?? 0.0,
          available: data['available'] as bool? ?? true,
        );
      }

      return null;
    } catch (e) {
      debugPrint('Error fetching product by ID: $e');
      rethrow;
    }
  }

  // Create a new product (Admin only)
  Future<String?> createProduct(Product product) async {
    try {
      final response = await ApiService.post(ApiConfig.goodsUrl, {
        'name': product.nameEn.isNotEmpty ? product.nameEn : product.nameBn,
        'category': product.categoryId,
        'unit': product.unit,
        'perUnitPrice': product.price,
        'available': product.available,
      }, requiresAuth: true);

      if (response['success'] == true && response['id'] != null) {
        await fetchProducts(); // Refresh the list
        return response['id'] as String;
      }

      return null;
    } catch (e) {
      debugPrint('Error creating product: $e');
      rethrow;
    }
  }

  // Update a product (Admin only)
  Future<void> updateProduct(String id, Product product) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/goods/$id';
      await ApiService.put(url, {
        'name': product.nameEn.isNotEmpty ? product.nameEn : product.nameBn,
        'category': product.categoryId,
        'unit': product.unit,
        'perUnitPrice': product.price,
        'available': product.available,
      }, requiresAuth: true);

      await fetchProducts(); // Refresh the list
    } catch (e) {
      debugPrint('Error updating product: $e');
      rethrow;
    }
  }

  // Delete a product (Admin only)
  Future<void> deleteProduct(String id) async {
    try {
      final url = '${ApiConfig.baseUrl}/api/goods/$id';
      await ApiService.delete(url, requiresAuth: true);

      _products.removeWhere((product) => product.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting product: $e');
      rethrow;
    }
  }
}
