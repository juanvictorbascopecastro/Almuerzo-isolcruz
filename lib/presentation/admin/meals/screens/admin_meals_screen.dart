import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../../../../data/models/meal_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import 'admin_meal_form.dart';
import '../../../shared/widgets/custom_bottom_sheet.dart';
import '../../../shared/widgets/custom_confirm_dialog.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_empty_state.dart';

final adminMealsProvider = StreamProvider<List<MealModel>>((ref) {
  return ref.watch(mealRepositoryProvider).streamAllMeals();
});

class AdminMealsScreen extends ConsumerWidget {
  const AdminMealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(adminMealsProvider);

    return Scaffold(
      appBar: const AdminAppBar(),
      body: mealsAsync.when(
        data: (meals) {
          if (meals.isEmpty) {
            return const CustomEmptyState(
              icon: Icons.restaurant_menu,
              message: 'No hay platos registrados.',
            );
          }
          
          final sortedMeals = List<MealModel>.from(meals)
            ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(adminMealsProvider);
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: sortedMeals.length,
              itemBuilder: (context, index) {
                final meal = sortedMeals[index];
                return CustomCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getColorForCategory(
                        meal.category,
                        meal.isActive,
                      ),
                      child: Icon(
                        _getIconForCategory(meal.category),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      meal.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      meal.category == 'Segundo'
                          ? '${meal.category} • Solo: ${AppFormatters.formatCurrency(meal.basePrice)} | +Sopa: ${AppFormatters.formatCurrency(meal.sopaExtraPrice)} | +Ref: ${AppFormatters.formatCurrency(meal.refrescoExtraPrice)}'
                          : '${meal.category} • Precio: ${AppFormatters.formatCurrency(meal.basePrice)}',
                    ),
                    trailing: Switch(
                      value: meal.isActive,
                      activeThumbColor: AppColors.primary,
                      activeTrackColor: AppColors.primaryLight,
                      onChanged: (val) async {
                        final updated = meal.copyWith(isActive: val);
                        await ref
                            .read(mealRepositoryProvider)
                            .updateMeal(updated);
                      },
                    ),
                    onLongPress: () async {
                      final confirm = await CustomConfirmDialog.show(
                        context: context,
                        title: 'Eliminar Plato',
                        message:
                            '¿Estás seguro que deseas eliminar el plato "${meal.name}"?',
                        isDestructive: true,
                        confirmText: 'Eliminar',
                      );

                      if (confirm == true) {
                        try {
                          await ref
                              .read(mealRepositoryProvider)
                              .deleteMeal(meal.id);
                          if (context.mounted) {
                            CustomSnackbar.showSuccess(
                              context,
                              'Plato eliminado correctamente',
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            CustomSnackbar.showError(
                              context,
                              'Error al eliminar el plato: $e',
                            );
                          }
                        }
                      }
                    },
                    onTap: () {
                      CustomBottomSheet.show(
                        context: context,
                        title: 'Opciones de Plato',
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.edit,
                              color: AppColors.primary,
                            ),
                            title: const Text('Editar Plato'),
                            onTap: () {
                              Navigator.pop(context); // Cierra el bottom sheet
                              showDialog(
                                context: context,
                                builder: (ctx) => AdminMealForm(meal: meal),
                              );
                            },
                          ),
                          ListTile(
                            leading: Icon(
                              meal.isActive
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: meal.isActive
                                  ? Colors.orange
                                  : Colors.green,
                            ),
                            title: Text(
                              meal.isActive
                                  ? 'Inhabilitar Plato'
                                  : 'Habilitar Plato',
                            ),
                            onTap: () async {
                              Navigator.pop(context); // Cierra el bottom sheet
                              final updated = meal.copyWith(
                                isActive: !meal.isActive,
                              );
                              await ref
                                  .read(mealRepositoryProvider)
                                  .updateMeal(updated);
                            },
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            title: const Text(
                              'Eliminar Plato',
                              style: TextStyle(color: Colors.red),
                            ),
                            onTap: () async {
                              Navigator.pop(context); // Cierra el bottom sheet

                              final confirm = await CustomConfirmDialog.show(
                                context: context,
                                title: 'Eliminar Plato',
                                message:
                                    '¿Estás seguro que deseas eliminar el plato "${meal.name}"?',
                                isDestructive: true,
                                confirmText: 'Eliminar',
                              );

                              if (confirm == true) {
                                try {
                                  await ref
                                      .read(mealRepositoryProvider)
                                      .deleteMeal(meal.id);
                                  if (context.mounted) {
                                    CustomSnackbar.showSuccess(
                                      context,
                                      'Plato eliminado correctamente',
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    CustomSnackbar.showError(
                                      context,
                                      'Error al eliminar el plato: $e',
                                    );
                                  }
                                }
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
        loading: () => const CustomLoader(text: 'Cargando platos...'),
        error: (e, st) => CustomErrorWidget(
          errorMessage: 'Error al cargar platos:\n$e',
          onRetry: () => ref.invalidate(adminMealsProvider),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(context: context, builder: (ctx) => const AdminMealForm());
        },
        backgroundColor: AppColors.secondary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Nuevo Plato',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('sopa')) {
      return Icons.ramen_dining;
    }
    if (cat.contains('postre')) {
      return Icons.cake;
    }
    if (cat.contains('refresco') || cat.contains('bebida')) {
      return Icons.local_drink;
    }
    return Icons.restaurant; // Segundo o Plato
  }

  Color _getColorForCategory(String category, bool isActive) {
    if (!isActive) return Colors.grey;
    final cat = category.toLowerCase();
    if (cat.contains('sopa')) {
      return Colors.orange;
    }
    if (cat.contains('postre')) {
      return Colors.pink;
    }
    if (cat.contains('refresco') || cat.contains('bebida')) {
      return Colors.lightBlue;
    }
    return AppColors.primaryLight; // Segundo o Plato
  }
}
