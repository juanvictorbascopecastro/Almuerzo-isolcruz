import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:isolcruz/presentation/admin/layout/admin_layout.dart';
import 'package:isolcruz/presentation/shared/providers/repository_providers.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_snackbar.dart';
import 'package:isolcruz/config/theme/colors.dart';

class AdminAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final List<Widget>? actions;
  final String? customTitle;

  const AdminAppBar({super.key, this.actions, this.customTitle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    String title = 'Admin Panel';

    if (location.startsWith('/admin/dashboard')) {
      title = 'Inicio';
    } else if (location.startsWith('/admin/meals')) {
      title = 'Almuerzos (Platos)';
    } else if (location.startsWith('/admin/menu')) {
      title = 'Menú Diario';
    } else if (location.startsWith('/admin/orders')) {
      title = 'Solicitudes';
    } else if (location.startsWith('/admin/personnel')) {
      title = 'Personal';
    } else if (location.startsWith('/admin/payments')) {
      title = 'Cobros';
    } else if (location.startsWith('/admin/settings')) {
      title = 'Configuración';
    }

    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return AppBar(
      backgroundColor: AppColors.primary,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        customTitle ?? title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      actions: [
        ...?actions,
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (value) async {
            if (value == 'profile') {
              context.push('/admin/profile');
            } else if (value == 'logout') {
              await ref.read(authRepositoryProvider).signOut();
            } else if (value == 'delete') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Eliminar Cuenta'),
                  content: const Text(
                    '¿Estás seguro de que deseas eliminar el acceso a tu cuenta? No podrás volver a entrar a la aplicación.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Eliminar'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    // 1. Eliminar documento de usuario en Firestore
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .delete();

                    // 2. Llamar a la Cloud Function para remover el claim
                    final callable = FirebaseFunctions.instance.httpsCallable(
                      'disableUserAccess',
                    );
                    await callable.call({'uid': user.uid});

                    // 3. Cerrar sesión
                    await ref.read(authRepositoryProvider).signOut();
                  }
                } catch (e) {
                  if (context.mounted) {
                    CustomSnackbar.showError(
                      context,
                      'Error al eliminar cuenta: $e',
                    );
                  }
                }
              }
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Editar Perfil'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete_forever, color: Colors.red),
                title: Text(
                  'Eliminar Cuenta',
                  style: TextStyle(color: Colors.red),
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout),
                title: Text('Cerrar Sesión'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
      leading: !isDesktop
          ? IconButton(
              icon: const Icon(Icons.menu, color: Colors.white),
              onPressed: () {
                adminScaffoldKey.currentState?.openDrawer();
              },
            )
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
