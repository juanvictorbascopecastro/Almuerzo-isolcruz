import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:isolcruz/config/theme/colors.dart';
import 'package:isolcruz/presentation/shared/providers/repository_providers.dart';

class AdminSidebar extends ConsumerWidget {
  const AdminSidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final user = FirebaseAuth.instance.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          if (user != null)
            UserAccountsDrawerHeader(
              margin: EdgeInsets.zero,
              accountName: Text(user.displayName ?? 'Administrador'),
              accountEmail: Text(user.email ?? ''),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? const Icon(
                        FontAwesomeIcons.solidUser,
                        size: 40,
                        color: AppColors.primary,
                      )
                    : null,
              ),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                border: Border(),
              ),
            )
          else
            const DrawerHeader(
              margin: EdgeInsets.zero,
              decoration: BoxDecoration(
                color: AppColors.primary,
                border: Border(),
              ),
              child: Center(
                child: Text(
                  'IsolCruz Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _AdminNavItem(
                  icon: FontAwesomeIcons.chartPie,
                  label: 'Inicio (Dashboard)',
                  isSelected: location.startsWith('/admin/dashboard'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/dashboard');
                  },
                ),

                _AdminNavItem(
                  icon: FontAwesomeIcons.calendarDay,
                  label: 'Menú Diario',
                  isSelected: location.startsWith('/admin/menu'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/menu');
                  },
                ),

                _AdminNavItem(
                  icon: FontAwesomeIcons.clipboardList,
                  label: 'Solicitudes',
                  isSelected: location.startsWith('/admin/orders'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/orders');
                  },
                ),
                _AdminNavItem(
                  icon: FontAwesomeIcons.users,
                  label: 'Personal',
                  isSelected: location.startsWith('/admin/personnel'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/personnel');
                  },
                ),

                _AdminNavItem(
                  icon: FontAwesomeIcons.utensils,
                  label: 'Almuerzos (Platos)',
                  isSelected: location.startsWith('/admin/meals'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/meals');
                  },
                ),
                _AdminNavItem(
                  icon: FontAwesomeIcons.fileInvoiceDollar,
                  label: 'Cobros',
                  isSelected: location.startsWith('/admin/payments'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/payments');
                  },
                ),
                Divider(
                  color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                ),
                _AdminNavItem(
                  icon: FontAwesomeIcons.gear,
                  label: 'Configuración',
                  isSelected: location.startsWith('/admin/settings'),
                  onTap: () {
                    if (Navigator.canPop(context)) context.pop();
                    context.go('/admin/settings');
                  },
                ),
                _AdminNavItem(
                  icon: FontAwesomeIcons.rightFromBracket,
                  label: 'Cerrar Sesión',
                  isSelected: false,
                  color: Colors.red,
                  onTap: () async {
                    await ref.read(authRepositoryProvider).signOut();
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? color;

  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor =
        color ?? (isDark ? Colors.grey.shade200 : Colors.grey.shade800);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(2),
        ),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          leading: Icon(
            icon,
            color: isSelected ? Colors.white : unselectedColor,
          ),
          title: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.normal,
              color: isSelected ? Colors.white : unselectedColor,
            ),
          ),
          selected: isSelected,
          onTap: onTap,
        ),
      ),
    );
  }
}
