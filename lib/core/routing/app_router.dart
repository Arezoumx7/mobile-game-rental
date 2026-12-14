import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/board_games/presentation/admin_dashboard_screen.dart';
import '../../features/board_games/presentation/owner_dashboard_screen.dart';
import '../../features/board_games/presentation/user_dashboard_screen.dart';
import '../models/user_model.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final user = ref.watch(authProvider);

  String homeRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return '/admin';
      case UserRole.owner:
        return '/owner';
      case UserRole.user:
        return '/user';
    }
  }

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isPublicRoute =
          loc == '/splash' || loc == '/login' || loc == '/register';

      if (user == null) {
        return isPublicRoute ? null : '/login';
      }

      final expectedHome = homeRouteForRole(user.role);
      if (isPublicRoute) {
        return expectedHome;
      }

      if (loc.startsWith('/admin') && user.role != UserRole.admin) {
        return expectedHome;
      }
      if (loc.startsWith('/owner') && user.role != UserRole.owner) {
        return expectedHome;
      }
      if (loc.startsWith('/user') && user.role != UserRole.user) {
        return expectedHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/user',
        builder: (context, state) => const UserDashboardScreen(),
      ),
      GoRoute(
        path: '/owner',
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
  );
});
