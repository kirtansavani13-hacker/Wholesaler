import 'package:flutter/material.dart';
import 'models/wholesaler.dart';
import 'screens/home_screen.dart';
import 'screens/admin_login_screen.dart';
import 'screens/add_wholesaler_screen.dart';
import 'screens/edit_wholesaler_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String adminLogin = '/admin-login';
  static const String addWholesaler = '/add-wholesaler';
  static const String editWholesaler = '/edit-wholesaler';

  static Map<String, WidgetBuilder> get routes => {
        home: (context) => const HomeScreen(),
        adminLogin: (context) => const AdminLoginScreen(),
        addWholesaler: (context) => const AddWholesalerScreen(),
      };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == editWholesaler) {
      final wholesaler = settings.arguments as Wholesaler;
      return MaterialPageRoute(
        builder: (context) => EditWholesalerScreen(wholesaler: wholesaler),
      );
    }
    return null;
  }
}
