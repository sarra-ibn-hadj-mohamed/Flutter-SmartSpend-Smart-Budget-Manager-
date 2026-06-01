import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/constants/app_theme.dart';
import 'services/api_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'providers/notification_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/transactions/add_transaction_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService.init();
  await NotificationService.init();
  runApp(const ProviderScope(child: SmartSpendApp()));
}

final _router = GoRouter(
  redirect: (context, state) async {
    final isLoggedIn  = await StorageService.isLoggedIn();
    final isAuthRoute = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    if (!isLoggedIn && !isAuthRoute) return '/login';
    if (isLoggedIn && isAuthRoute) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/login',    builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/dashboard',       builder: (_, __) => const MainNavigationScreen(initialIndex: 0)),
    GoRoute(path: '/transactions',    builder: (_, __) => const MainNavigationScreen(initialIndex: 1)),
    GoRoute(path: '/budget',          builder: (_, __) => const MainNavigationScreen(initialIndex: 2)),
    GoRoute(path: '/notifications',   builder: (_, __) => const MainNavigationScreen(initialIndex: 3)),
    GoRoute(path: '/add-transaction', builder: (_, __) => const AddTransactionScreen()),
  ],
  initialLocation: '/login',
);

class SmartSpendApp extends StatelessWidget {
  const SmartSpendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SmartSpend',
      theme: AppTheme.theme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      // ✅ Clé globale pour les SnackBars depuis n'importe quel provider
      scaffoldMessengerKey: snackbarKey,
    );
  }
}
