# Aladin - Setup Guide

## Project Overview
Aladin is a Flutter grocery ordering app with Bengali language support. Users can browse categories (কাঁচা বাজার, মসলা, মুদিপণ্য), add items to cart, place orders with delivery information, and view order receipts. Admins can manage orders through a separate dashboard.

## Current Status
✅ **Complete Project Structure**
- All core screens implemented (Home, Products, Cart, Receipt, Admin Dashboard)
- Data models for Category, Product, CartItem, Order
- State management with Provider (Auth, Cart, Orders)
- UI matching provided mockups with purple/gold theme
- Bengali font support via Google Fonts

⚠️ **Firebase Setup Required**
The app is ready to run locally with static data, but Firebase needs to be configured for production features:

## Quick Start (Without Firebase)
1. Run the app to test UI and navigation:
   ```bash
   flutter run
   ```
   This will work with sample hardcoded data for categories and products.

## Firebase Setup (For Production)

### Step 1: Create Firebase Project
1. Go to https://console.firebase.google.com/
2. Create a new project named "Aladin"
3. Enable Google Analytics (optional)

### Step 2: Install FlutterFire CLI
```bash
dart pub global activate flutterfire_cli
```

### Step 3: Configure Firebase
```bash
flutterfire configure
```
- Select your Firebase project
- Choose platforms: Android, iOS, Web
- This generates `lib/firebase_options.dart`

### Step 4: Enable Firebase Services
In Firebase Console:
1. **Authentication**: 
   - Enable Anonymous sign-in (for customers)
   - Enable Email/Password (for admin accounts)
   
2. **Cloud Firestore**:
   - Create database in production mode
   - Add security rules:
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /orders/{orderId} {
         allow read: if request.auth != null;
         allow create: if request.auth != null;
         allow delete: if request.auth.token.email.matches('.*admin.*');
       }
       match /categories/{categoryId} {
         allow read: if true;
         allow write: if request.auth.token.email.matches('.*admin.*');
       }
       match /products/{productId} {
         allow read: if true;
         allow write: if request.auth.token.email.matches('.*admin.*');
       }
     }
   }
   ```

### Step 5: Platform-Specific Setup

#### Android
1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/`
3. File should be automatically referenced in `android/app/build.gradle.kts`

#### iOS
1. Download `GoogleService-Info.plist` from Firebase Console
2. Open `ios/Runner.xcworkspace` in Xcode
3. Drag `GoogleService-Info.plist` into the Runner folder
4. Ensure "Copy items if needed" is checked

#### Web
Configuration is auto-generated in `firebase_options.dart`

### Step 6: Uncomment Firebase Initialization
In `lib/main.dart`, uncomment:
```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// In main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Step 7: Seed Initial Data (Optional)
You can add categories and products directly in Firestore Console or create a script:

**Categories Collection:**
```json
{
  "nameBn": "কাঁচা বাজার",
  "nameEn": "Fresh Market",
  "icon": "🥬"
}
```

**Products Collection:**
```json
{
  "categoryId": "category_doc_id",
  "nameBn": "কাঁচা মরিচ",
  "nameEn": "Green Chili",
  "unit": "২৫০ গ্রাম",
  "price": 30,
  "available": true
}
```

### Step 8: Create Admin Account
1. In Firebase Console > Authentication
2. Add user with email containing "admin" (e.g., admin@aladin.com)
3. This user will have admin privileges

## Testing
```bash
# Run tests
flutter test

# Run specific test
flutter test test/widget_test.dart
```

## Building for Release

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Project Structure
```
lib/
├── main.dart                    # App entry point
├── firebase_options.dart        # Firebase config (generated)
├── models/                      # Data models
│   ├── category.dart
│   ├── product.dart
│   ├── cart_item.dart
│   └── order.dart
├── providers/                   # State management
│   ├── auth_provider.dart
│   ├── cart_provider.dart
│   └── order_provider.dart
└── screens/                     # UI screens
    ├── home_screen.dart
    ├── products_screen.dart
    ├── cart_screen.dart
    ├── order_receipt_screen.dart
    └── admin_dashboard_screen.dart
```

## Key Features
- **Category Navigation**: Browse কাঁচা বাজার, মসলা, মুদিপণ্য
- **Cart Management**: Add/remove items, adjust quantities
- **Order Placement**: Delivery info input, order summary
- **Order Receipt**: Bengali-formatted receipt with date
- **Admin Dashboard**: Real-time order monitoring, complete/delete orders
- **Anonymous Auth**: Customers don't need accounts
- **Admin Access**: Email-based admin detection

## Troubleshooting

### "Firebase not configured" error
Uncomment Firebase initialization in `main.dart` after running `flutterfire configure`

### Admin dashboard not accessible
Login with an email containing "admin" or update `auth_provider.dart` to implement custom claims

### Firestore permission denied
Check security rules in Firebase Console and ensure user is authenticated

### Bengali text not displaying correctly
Ensure `google_fonts` package is properly installed and fonts are loading

## Next Steps
1. Configure Firebase following steps above
2. Replace hardcoded product data with Firestore queries
3. Add image upload for products
4. Implement search functionality
5. Add order status tracking
6. Create customer order history view

## Support
For issues or questions, refer to:
- Flutter docs: https://docs.flutter.dev/
- Firebase docs: https://firebase.google.com/docs/flutter/setup
- FlutterFire: https://firebase.flutter.dev/
