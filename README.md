# Aladin

Aladin is a Flutter-based grocery ordering experience inspired by the idea of a magical delivery genie. Customers can browse categorized goods, place delivery orders, and receive an itemized receipt while admins fulfill requests on a lightweight Firebase backend.

## Feature Overview
- Category-first browsing: কাঁচাবাজার (Fresh Market), মসলা (Spices & Garnish), মুদিপণ্য (Pantry)
- Item detail chips combining product name, unit weight, and unit price
- Cart flow with quantity pickers, delivery location entry, and order summary receipt
- Separate customer and admin spaces; admins complete orders and clear them to conserve Firebase free-tier storage
- Multilingual UI support for Bangla and English labeling

## Planned Stack
- Flutter 3.35 on stable channel
- Firebase Core + Cloud Firestore for real-time order storage
- Optional Firebase Authentication for role-based (user/admin) views
- Google Fonts package for Bangla-friendly typography (e.g., Noto Sans Bengali)

## Local Development
```bash
flutter pub get
flutter run
```

Before running on Android, ensure an emulator or physical device is attached. For iOS, open the `ios` directory in Xcode and set up signing.

## Firebase Setup Checklist
1. Create a Firebase project and add Android/iOS/Web apps.
2. Download the config files (`google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`) and place them in the respective platform directories.
3. Enable Cloud Firestore, set up security rules with role checks, and seed category/product data if desired.
4. (Optional) Enable Firebase Authentication and pre-create admin accounts.

## Next Steps
- Sketch data models for categories, products, cart items, and orders.
- Add core dependencies via `flutter pub add firebase_core cloud_firestore google_fonts provider`.
- Implement navigation shell and sample category/product screens based on the shared UI mockups.
