import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'widgets/nav_bar_item.dart';

class EmployeeLayout extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const EmployeeLayout({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedIndex = navigationShell.currentIndex;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                NavBarItem(
                  icon: FontAwesomeIcons.house,
                  activeIcon: FontAwesomeIcons.house,
                  label: 'Inicio',
                  isSelected: selectedIndex == 0,
                  onTap: () => _onItemTapped(0),
                ),
                NavBarItem(
                  icon: FontAwesomeIcons.utensils,
                  activeIcon: FontAwesomeIcons.utensils,
                  label: 'Almuerzos',
                  isSelected: selectedIndex == 1,
                  onTap: () => _onItemTapped(1),
                ),
                NavBarItem(
                  icon: FontAwesomeIcons.fileInvoiceDollar,
                  activeIcon: FontAwesomeIcons.fileInvoiceDollar,
                  label: 'Cuentas',
                  isSelected: selectedIndex == 2,
                  onTap: () => _onItemTapped(2),
                ),
                NavBarItem(
                  icon: FontAwesomeIcons.clockRotateLeft,
                  activeIcon: FontAwesomeIcons.clockRotateLeft,
                  label: 'Pagos',
                  isSelected: selectedIndex == 3,
                  onTap: () => _onItemTapped(3),
                ),
                NavBarItem(
                  icon: FontAwesomeIcons.user,
                  activeIcon: FontAwesomeIcons.solidUser,
                  label: 'Perfil',
                  isSelected: selectedIndex == 4,
                  onTap: () => _onItemTapped(4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      // Se utiliza initialLocation si el usuario toca la pestaña en la que ya está.
      // Esto hace que la navegación regrese a la raíz de la pestaña (como en Android).
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
