import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/admin_menu_provider.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../meals/screens/admin_meals_screen.dart'; // To use adminMealsProvider
import 'package:isolcruz/config/theme/colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_search_field.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../shared/widgets/admin_app_bar.dart';

class AdminMenuScreen extends ConsumerStatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  ConsumerState<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends ConsumerState<AdminMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _getIconForCategory(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('sopa')) return Icons.ramen_dining;
    if (cat.contains('postre')) return Icons.cake;
    if (cat.contains('refresco') || cat.contains('bebida')) {
      return Icons.local_drink;
    }
    return Icons.restaurant;
  }

  Color _getColorForCategory(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('sopa')) return Colors.orange;
    if (cat.contains('postre')) return Colors.pink;
    if (cat.contains('refresco') || cat.contains('bebida')) {
      return Colors.lightBlue;
    }
    return AppColors.primaryLight;
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedMenuDateProvider);
    final mealsAsync = ref.watch(adminMealsProvider);
    final currentMenuAsync = ref.watch(menuByDateProvider(selectedDate));
    final selectionState = ref.watch(
      menuSelectionNotifierProvider(selectedDate),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: const AdminAppBar(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'whatsappBtn',
            onPressed: () => _sendWhatsAppReport(context, ref, selectedDate),
            backgroundColor: Colors.green,
            tooltip: 'Enviar menú por WhatsApp',
            child: const Icon(FontAwesomeIcons.whatsapp, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: 'registrarBtn',
            onPressed: () => context.push('/admin/bulk-order'),
            backgroundColor: AppColors.primary,
            tooltip: 'Registrar almuerzo a cada personal',
            child: const Icon(Icons.group_add, color: Colors.white),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomAction(
        context,
        ref,
        selectedDate,
        selectionState,
        currentMenuAsync.value,
      ),
      body: Column(
        children: [
          _buildDateSelector(context, ref, selectedDate),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: CustomSearchField(
              controller: _searchController,
              hintText: 'Buscar platos...',
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
            ),
          ),
          const SizedBox(height: 5),
          Divider(color: isDark ? Colors.grey.shade800 : Colors.grey.shade200),
          Expanded(
            child: mealsAsync.when(
              data: (meals) {
                // Filtrar solo activos y por búsqueda
                var activeMeals = meals.where((m) => m.isActive).toList();
                activeMeals.sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                );

                if (_searchQuery.isNotEmpty) {
                  activeMeals = activeMeals
                      .where((m) => m.name.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                if (activeMeals.isEmpty) {
                  return const CustomEmptyState(
                    icon: Icons.search_off,
                    message: 'No hay platos que coincidan.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminMealsProvider);
                  },
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: activeMeals.length,
                    itemBuilder: (context, index) {
                      final meal = activeMeals[index];
                      final isSelected = selectionState.selectedMealIds
                          .contains(meal.id);

                      return CustomCard(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.zero,
                        borderColor: isSelected ? AppColors.primary : null,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: _getColorForCategory(
                              meal.category,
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
                                ? '${meal.category} • Solo: ${AppFormatters.formatCurrency(meal.basePrice)}'
                                : '${meal.category} • Precio: ${AppFormatters.formatCurrency(meal.basePrice)}',
                          ),
                          // TODO: Solo se puede seleccionar uno de cada categoría
                          trailing: Checkbox(
                            value: isSelected,
                            activeColor: AppColors.primary,
                            onChanged: (val) {
                              ref
                                  .read(
                                    menuSelectionNotifierProvider(
                                      selectedDate,
                                    ).notifier,
                                  )
                                  .toggleMeal(meal.id);
                            },
                          ),
                          onTap: () {
                            ref
                                .read(
                                  menuSelectionNotifierProvider(
                                    selectedDate,
                                  ).notifier,
                                )
                                .toggleMeal(meal.id);
                          },
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const CustomLoader(text: 'Cargando menú...'),
              error: (e, st) => CustomErrorWidget(
                errorMessage: 'Error al cargar platos:\n$e',
                onRetry: () => ref.invalidate(adminMealsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedDate,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Menú para el: ${AppFormatters.formatDate(selectedDate)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          CustomButton(
            icon: const Icon(Icons.calendar_today, size: 18),
            text: 'Cambiar',
            variant: ButtonVariant.text,
            isFullWidth: false,
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) {
                ref.read(selectedMenuDateProvider.notifier).state = picked;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAction(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
    MenuSelectionState state,
    dynamic currentMenu,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: CustomButton(
                text:
                    'Publicar Menú (${state.selectedMealIds.length} opciones)',
                isLoading: state.isLoading,
                onPressed: state.selectedMealIds.isEmpty
                    ? null
                    : () =>
                          _confirmPublishMenu(context, ref, date, currentMenu),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmPublishMenu(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
    dynamic currentMenu,
  ) async {
    TimeOfDay selectedTime = const TimeOfDay(hour: 11, minute: 0);

    if (currentMenu != null && currentMenu.deadline != null) {
      selectedTime = TimeOfDay.fromDateTime(currentMenu.deadline);
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      helpText: 'SELECCIONA LA HORA LÍMITE',
      confirmText: 'GUARDAR',
      cancelText: 'CANCELAR',
    );

    if (pickedTime != null) {
      final deadline = DateTime(
        date.year,
        date.month,
        date.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      await ref
          .read(menuSelectionNotifierProvider(date).notifier)
          .saveMenu(deadline);
      if (context.mounted) {
        CustomSnackbar.showSuccess(
          context,
          'Menú publicado con límite hasta las ${pickedTime.format(context)}',
        );
      }
    }
  }

  Future<void> _sendWhatsAppReport(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
  ) async {
    try {
      final orderRepo = ref.read(orderRepositoryProvider);

      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(
        date.year,
        date.month,
        date.day,
        23,
        59,
        59,
        999,
      );

      final stream = orderRepo.streamOrdersByDate(startOfDay, endOfDay);
      final orders = await stream.first;

      if (orders.isEmpty) {
        if (context.mounted) {
          CustomSnackbar.showError(context, 'No hay pedidos para esta fecha');
        }
        return;
      }

      final StringBuffer sb = StringBuffer();
      sb.writeln('*PEDIDOS DEL DÍA ${AppFormatters.formatDate(date)}*');
      sb.writeln('--------------------------------');

      // We need user names. Right now OrderModel has userId.
      // For simplicity in this step, we will list User ID if we can't get the name easily,
      // but let's fetch names using userRepo.
      final userRepo = ref.read(userRepositoryProvider);

      int count = 1;
      for (var order in orders) {
        final user = await userRepo.getUserById(order.userId);
        final userName = user != null
            ? user.displayName
            : 'Usuario Desconocido';
        sb.writeln('$count. $userName');

        for (var m in order.selectedMeals) {
          sb.writeln('   - ${m['name']} (${m['category']})');
        }
        sb.writeln('');
        count++;
      }

      final String message = Uri.encodeComponent(sb.toString());
      final Uri whatsappUri = Uri.parse("whatsapp://send?text=$message");

      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri);
      } else {
        if (context.mounted) {
          CustomSnackbar.showError(context, 'No se pudo abrir WhatsApp');
        }
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackbar.showError(context, 'Error al generar reporte: $e');
      }
    }
  }
}
