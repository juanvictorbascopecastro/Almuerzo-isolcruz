import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import 'package:isolcruz/presentation/shared/providers/repository_providers.dart';
import '../../../shared/providers/theme_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_button.dart';

class AdminSettingsScreen extends ConsumerWidget {
  const AdminSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: const AdminAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'APARIENCIA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          CustomCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Modo Oscuro'),
              trailing: Switch(
                value: isDarkMode,
                onChanged: (val) =>
                    ref.read(themeModeProvider.notifier).toggleTheme(),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'CUENTA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          CustomCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Cerrar Sesión',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Cerrar Sesión'),
                    content: const Text('¿Estás seguro de que deseas salir?'),
                    actions: [
                      CustomButton(
                        text: 'Cancelar',
                        variant: ButtonVariant.text,
                        isFullWidth: false,
                        onPressed: () => Navigator.pop(ctx, false),
                      ),
                      CustomButton(
                        text: 'Salir',
                        color: Colors.red,
                        isFullWidth: false,
                        onPressed: () => Navigator.pop(ctx, true),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  await ref.read(authRepositoryProvider).signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
