# Firebase to REST API Migration Guide

## ✅ Completed Changes

This project has been successfully migrated from Firebase to REST API backend. Here's what was changed:

### 1. **Removed Firebase Dependencies**
- ❌ Removed `firebase_core`
- ❌ Removed `cloud_firestore`
- ❌ Removed `firebase_auth`
- ✅ Added `http` for API requests
- ✅ Added `shared_preferences` for local storage

### 2. **New Files Created**

#### Configuration
- `lib/config/api_config.dart` - API endpoints and base URL configuration

#### Services
- `lib/services/api_service.dart` - HTTP request service with authentication

#### Models
- `lib/models/app_user.dart` - User model for REST API

#### Providers
- `lib/providers/auth_provider.dart` - ⚠️ **UPDATED** - Now uses REST API
- `lib/providers/order_provider.dart` - ⚠️ **UPDATED** - Now uses REST API
- `lib/providers/product_provider.dart` - ✅ **NEW** - Manages products/goods

### 3. **Removed Files**
- ❌ `lib/firebase_options.dart`
- ❌ `android/app/google-services.json`
- ❌ `firebase.json`
- ❌ `firestore.indexes.json`
- ❌ `firestore.rules`

---

## 🚀 Next Steps

### Step 1: Configure API Base URL

Open `lib/config/api_config.dart` and update the `baseUrl`:

```dart
class ApiConfig {
  // Change this to your server's IP address or domain
  static const String baseUrl = 'http://localhost:3000';
  
  // For testing on physical device, use your computer's IP:
  // static const String baseUrl = 'http://192.168.1.100:3000';
  
  // For production:
  // static const String baseUrl = 'https://api.yourdomain.com';
}
```

**Finding Your Local IP (Windows):**
```powershell
ipconfig
```
Look for "IPv4 Address" under your active network adapter.

### Step 2: Start Your Backend Server

Navigate to your backend directory and start the server:

```bash
cd path/to/backend
node server.js
```

Make sure your backend is running on the port you configured in `baseUrl`.

### Step 3: Update Screens Using Product Data

You'll need to update any screens that fetch or display products to use the new `ProductProvider`:

**Before (Firebase):**
```dart
// Old direct Firestore calls
FirebaseFirestore.instance.collection('products').get()...
```

**After (REST API):**
```dart
// Use ProductProvider
final productProvider = Provider.of<ProductProvider>(context);
await productProvider.fetchProducts();
final products = productProvider.products;
```

---

## 📱 Authentication Flow Changes

### Registration Flow
1. User registers with email/password → `authProvider.register()`
2. User receives 6-digit verification code via email
3. User verifies email with code → `authProvider.verifyEmail()`
4. User can now login

### Login Flow
1. User logs in with email/password → `authProvider.login()`
2. Backend returns user data and JWT token
3. Token is stored in SharedPreferences
4. Token is automatically added to all API requests

### Example Usage:

```dart
// Register
await authProvider.register(
  email: 'user@example.com',
  password: 'password123',
  displayName: 'John Doe',
);

// Verify Email
await authProvider.verifyEmail(
  email: 'user@example.com',
  code: '123456',
);

// Login
await authProvider.login(
  email: 'user@example.com',
  password: 'password123',
);

// Check auth state
if (authProvider.isAuthenticated) {
  // User is logged in
}

// Logout
await authProvider.signOut();
```

---

## 🛍️ Product/Goods Management

### Fetching Products

```dart
final productProvider = Provider.of<ProductProvider>(context, listen: false);

// Get all products
await productProvider.fetchProducts();

// Get products by category
await productProvider.fetchProductsByCategory('Electronics');

// Search products
final results = await productProvider.searchProducts('laptop');

// Get product by ID
final product = await productProvider.getProductById('product-id');
```

### Creating/Updating Products (Admin Only)

```dart
// Create product
final newProduct = Product(
  id: '',
  name: 'Laptop',
  category: 'Electronics',
  unit: 'piece',
  price: 999.99,
  description: 'High-performance laptop',
  stock: 10,
);

final productId = await productProvider.createProduct(newProduct);

// Update product
await productProvider.updateProduct(productId, updatedProduct);

// Delete product
await productProvider.deleteProduct(productId);
```

---

## 📦 Order Management

### Creating Orders

```dart
final orderProvider = Provider.of<OrderProvider>(context, listen: false);

final order = Order(
  id: '',
  userId: authProvider.user!.uid,
  userEmail: authProvider.user!.email,
  items: cartProvider.items,
  totalAmount: cartProvider.totalAmount,
  deliveryAddress: '123 Main St',
  phoneNumber: '+1234567890',
  notes: 'Please call before delivery',
  status: 'pending',
  createdAt: DateTime.now(),
);

final orderId = await orderProvider.createOrder(order);
```

### Fetching Orders

```dart
// Fetch all orders (admin) or user's orders
await orderProvider.fetchOrders();

// Update order status (admin only)
await orderProvider.updateOrderStatus(orderId, 'confirmed');
```

---

## 🔐 Authorization

The API uses role-based authorization:

- **admin**: Can manage products, view all orders, update order status
- **user**: Can view products, create orders, view their own orders

The authorization is handled automatically by the backend based on the JWT token.

---

## ⚠️ Important Notes

1. **CORS**: If testing from web, make sure your backend has CORS enabled
2. **HTTPS**: For production, always use HTTPS
3. **Token Expiration**: The current implementation doesn't handle token expiration. Consider adding token refresh logic
4. **Error Handling**: Update your UI screens to handle API errors appropriately
5. **Loading States**: Use `isLoading` property from providers to show loading indicators

---

## 🐛 Troubleshooting

### "Connection refused" error
- Check if backend server is running
- Verify the `baseUrl` in `api_config.dart` matches your server
- If using physical device, use your computer's local IP (not localhost)

### "401 Unauthorized" error
- User might not be logged in
- Token might be invalid or expired
- Try logging out and logging in again

### "403 Forbidden" error
- User doesn't have permission for this action
- Admin-only endpoints require admin role

### Products not loading
- Verify backend is running and accessible
- Check that user is logged in (most endpoints require authentication)
- Check backend logs for errors

---

## 📚 API Documentation

Refer to the following docs for complete API reference:
- `docs/AUTH_API.md` - Authentication endpoints
- `docs/GOODS_API.md` - Product/goods management
- `docs/ORDERS_API.md` - Order management
- `docs/AUTHORIZATION.md` - Role-based access control

---

## ✅ Migration Checklist

- [x] Remove Firebase dependencies
- [x] Create API service layer
- [x] Update AuthProvider for REST API
- [x] Update OrderProvider for REST API
- [x] Create ProductProvider
- [x] Remove Firebase configuration files
- [ ] Update API base URL in `api_config.dart`
- [ ] Start backend server
- [ ] Update UI screens to use ProductProvider
- [ ] Test registration flow
- [ ] Test login flow
- [ ] Test product fetching
- [ ] Test order creation
- [ ] Test admin features

---

Good luck with your migration! 🚀
