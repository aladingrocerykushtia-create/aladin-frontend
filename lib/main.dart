import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/cart_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/push_notification_controller.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'theme/app_theme.dart';
import 'utils/navigation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Bengali locale for date formatting
  await initializeDateFormatting('bn_BD', null);

  runApp(const AladinApp());
}

class AladinApp extends StatelessWidget {
  const AladinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProxyProvider2<
          AuthProvider,
          OrderProvider,
          PushNotificationController
        >(
          create: (_) => PushNotificationController(),
          update: (_, auth, orders, controller) {
            final c = controller ?? PushNotificationController();
            c.sync(auth, orders);
            return c;
          },
        ),
      ],
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        title: 'Aladin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        builder: (context, child) {
          // Improves keyboard dismiss UX globally.
          return GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: child,
          );
        },
        routes: {'/login': (context) => const LoginScreen()},
        home: const AppNavigator(),
      ),
    );
  }
}

class AppNavigator extends StatelessWidget {
  const AppNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        // Show loading screen while initializing auth
        if (!auth.isInitialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Show login screen if not authenticated
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        // Show admin dashboard if user is admin
        if (auth.isAdmin) {
          return const AdminDashboardScreen();
        }

        // Show main navigation with bottom tabs for regular users
        return const MainNavigationScreen();
      },
    );
  }
}
