import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'presentation/controllers/auth_provider.dart';
import 'presentation/controllers/product_provider.dart';
import 'presentation/controllers/cart_provider.dart';
import 'presentation/controllers/admin_settings_provider.dart';
import 'presentation/controllers/sales_report_provider.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/cart_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/admin_dashboard_screen.dart';
import 'presentation/screens/admin_users_screen.dart';
import 'presentation/screens/admin_products_screen.dart';
import 'presentation/screens/admin_settings_screen.dart';
import 'presentation/screens/register_screen.dart';
import 'presentation/screens/sales_report_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SalesReportProvider()),
        ChangeNotifierProvider(create: (_) => AdminSettingsProvider()),
      ],
      child: MaterialApp(
        title: 'Fashion On The Way',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/cart': (context) => const CartScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/admin-dashboard': (context) => const AdminDashboardScreen(),
          '/admin-users': (context) => const AdminUsersScreen(),
          '/admin-products': (context) => const AdminProductsScreen(),
          '/sales-report': (context) => const SalesReportScreen(),
          '/admin-settings': (context) => const AdminSettingsScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthStatus();
    });
  }

  Future<void> _checkAuthStatus() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuthStatus();

    if (mounted) {
      if (authProvider.isAuthenticated) {
        if (authProvider.isAdmin) {
          Navigator.of(context).pushReplacementNamed('/admin-dashboard');
        } else {
          Navigator.of(context).pushReplacementNamed('/home');
        }
      } else {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
