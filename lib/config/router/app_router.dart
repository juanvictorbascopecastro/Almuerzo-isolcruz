import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../presentation/shared/providers/auth_provider.dart';

// Import screens
// Shared
import '../../presentation/shared/screens/login_screen.dart';
import '../../presentation/shared/screens/loading_screen.dart';
import '../../presentation/shared/screens/pending_approval_screen.dart';
import '../../presentation/shared/screens/inactive_screen.dart';

// Admin
import '../../presentation/admin/layout/admin_layout.dart';
import '../../presentation/admin/dashboard/screens/dashboard_screen.dart';
import '../../presentation/admin/meals/screens/admin_meals_screen.dart';
import '../../presentation/admin/menu/screens/admin_menu_screen.dart';
import '../../presentation/admin/orders/screens/admin_orders_screen.dart';
import '../../presentation/admin/orders/screens/admin_bulk_order_screen.dart';
import '../../presentation/admin/personnel/screens/admin_personnel_screen.dart';
import '../../presentation/admin/payments/screens/admin_payments_screen.dart';
import '../../presentation/admin/settings/screens/admin_settings_screen.dart';
import '../../presentation/admin/profile/screens/admin_profile_screen.dart';

// Employee
import '../../presentation/employee/layout/employee_layout.dart';
import '../../presentation/employee/home/screens/employee_home_screen.dart';
import '../../presentation/employee/history/screens/employee_history_screen.dart';
import '../../presentation/employee/debts/screens/employee_debts_screen.dart';
import '../../presentation/employee/payments/screens/employee_payments_screen.dart';
import '../../presentation/employee/profile/screens/employee_profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _adminNavigatorKey = GlobalKey<NavigatorState>();
// final _employeeNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      if (authState.isLoading) return '/loading';

      final userModel = authState.value;
      final user = FirebaseAuth.instance.currentUser;
      final isLoggingIn = state.uri.path == '/login';

      if (user == null || userModel == null) {
        return isLoggingIn ? null : '/login';
      }

      if (!userModel.isActive) {
        if (state.uri.path == '/inactive') return null;
        return '/inactive';
      }

      final idTokenResult = await user.getIdTokenResult();
      final claims = idTokenResult.claims ?? {};

      final hasAccess = claims['isolcruz.almuerzo'] == true;
      final isAdmin = claims['role'] == 'admin';

      final hasPhone =
          userModel.phoneNumber != null &&
          userModel.phoneNumber!.trim().isNotEmpty;
      final hasName = userModel.displayName.trim().isNotEmpty;

      if ((!hasAccess && !isAdmin) || !hasPhone || !hasName) {
        if (state.uri.path == '/pending-approval') return null;
        return '/pending-approval';
      }

      if (isAdmin) {
        if (state.uri.path.startsWith('/admin')) return null;
        return '/admin/dashboard';
      } else {
        if (state.uri.path.startsWith('/employee')) return null;
        return '/employee/home';
      }
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LoadingScreen()),
      GoRoute(
        path: '/loading',
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/inactive',
        builder: (context, state) => const InactiveScreen(),
      ),
      GoRoute(
        path: '/pending-approval',
        builder: (context, state) => const PendingApprovalScreen(),
      ),
      // --- Admin Routes (ShellRoute) ---
      ShellRoute(
        navigatorKey: _adminNavigatorKey,
        builder: (context, state, child) {
          return AdminLayout(child: child);
        },
        routes: [
          GoRoute(
            path: '/admin/dashboard',
            builder: (context, state) => const AdminDashboardScreen(),
          ),
          GoRoute(
            path: '/admin/meals',
            builder: (context, state) => const AdminMealsScreen(),
          ),
          GoRoute(
            path: '/admin/menu',
            builder: (context, state) => const AdminMenuScreen(),
          ),
          GoRoute(
            path: '/admin/orders',
            builder: (context, state) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: '/admin/bulk-order',
            builder: (context, state) => const AdminBulkOrderScreen(),
          ),
          GoRoute(
            path: '/admin/personnel',
            builder: (context, state) => const AdminPersonnelScreen(),
          ),
          GoRoute(
            path: '/admin/payments',
            builder: (context, state) => const AdminPaymentsScreen(),
          ),
          GoRoute(
            path: '/admin/settings',
            builder: (context, state) => const AdminSettingsScreen(),
          ),
          GoRoute(
            path: '/admin/profile',
            builder: (context, state) => const AdminProfileScreen(),
          ),
        ],
      ),
      // --- Employee Routes (StatefulShellRoute) ---
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return EmployeeLayout(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employee/home',
                builder: (context, state) => const EmployeeHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employee/history',
                builder: (context, state) => const EmployeeHistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employee/debts',
                builder: (context, state) => const EmployeeDebtsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employee/payments',
                builder: (context, state) => const EmployeePaymentsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/employee/profile',
                builder: (context, state) => const EmployeeProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
