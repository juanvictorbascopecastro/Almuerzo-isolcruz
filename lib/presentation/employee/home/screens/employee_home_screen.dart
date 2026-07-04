import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../providers/employee_home_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_snackbar.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_alert_message.dart';

class EmployeeHomeScreen extends ConsumerWidget {
  const EmployeeHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayMenuAsync = ref.watch(todayMenuProvider);
    final selectionState = ref.watch(orderSelectionProvider);
    final existingOrderAsync = ref.watch(todayUserOrderProvider);
    final dailyMenuAsync = ref.watch(todayDailyMenuProvider);

    // Listen to existing order and populate selection once
    ref.listen(todayUserOrderProvider, (previous, next) {
      if (next.value != null && (previous == null || previous.value == null)) {
        _populateSelection(ref, next.value!);
      }
    });
    ref.listen(todayMenuProvider, (previous, next) {
      if (next.value != null &&
          next.value!.isNotEmpty &&
          (previous == null ||
              previous.value == null ||
              previous.value!.isEmpty)) {
        final order = ref.read(todayUserOrderProvider).value;
        if (order != null) _populateSelection(ref, order);
      }
    });

    final bool hasExistingOrder = existingOrderAsync.value != null;
    final dailyMenu = dailyMenuAsync.value;
    DateTime? deadline = dailyMenu?.deadline;

    if (dailyMenu != null && deadline == null) {
      deadline = DateTime(
        dailyMenu.date.year,
        dailyMenu.date.month,
        dailyMenu.date.day,
        11,
        0,
      );
    }

    final bool isPastDeadline =
        deadline != null && DateTime.now().isAfter(deadline);

    String deadlineText = '';
    if (deadline != null) {
      final time = TimeOfDay.fromDateTime(deadline);
      deadlineText = time.format(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Menú de Hoy',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: todayMenuAsync.when(
        data: (meals) {
          if (meals.isEmpty) {
            return _buildEmptyState(context);
          }
          return RefreshIndicator(
            onRefresh: () async {
              // actualizar el menu del dia
              ref.invalidate(todayDailyMenuProvider);
              // actualizar el menu
              ref.invalidate(todayMenuProvider); //
              // actualizar el pedido del usuario
              ref.invalidate(todayUserOrderProvider);
            },
            child: Column(
              children: [
                if (hasExistingOrder)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: CustomAlertMessage(
                      type: isPastDeadline ? AlertType.warning : AlertType.info,
                      title: isPastDeadline
                          ? 'Tiempo Finalizado'
                          : 'Pedido Registrado',
                      message: isPastDeadline
                          ? 'Ya pediste tu almuerzo y el tiempo de edición finalizó.'
                          : 'Este es tu almuerzo solicitado. Puedes editarlo hasta las $deadlineText.',
                    ),
                  ),
                if (isPastDeadline && !hasExistingOrder)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CustomAlertMessage(
                      type: AlertType.error,
                      title: 'Tiempo Finalizado',
                      message:
                          'El tiempo límite para solicitar almuerzo ha expirado.',
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];
                      final isSelected = selectionState.selectedMeals.any(
                        (m) => m.id == meal.id,
                      );

                      return CustomCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: EdgeInsets.zero,
                        borderColor: isSelected ? AppColors.primary : null,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            meal.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              meal.category == 'Segundo'
                                  ? '${meal.category} • Solo: ${AppFormatters.formatCurrency(meal.basePrice)} | +Sopa: ${AppFormatters.formatCurrency(meal.sopaExtraPrice)} | +Ref: ${AppFormatters.formatCurrency(meal.refrescoExtraPrice)}'
                                  : '${meal.category} • Precio: ${AppFormatters.formatCurrency(meal.basePrice)}',
                            ),
                          ),
                          trailing: Checkbox(
                            value: isSelected,
                            activeColor: AppColors.primary,
                            onChanged: isPastDeadline
                                ? null
                                : (val) {
                                    ref
                                        .read(orderSelectionProvider.notifier)
                                        .toggleMeal(meal);
                                  },
                          ),
                          onTap: isPastDeadline
                              ? null
                              : () {
                                  ref
                                      .read(orderSelectionProvider.notifier)
                                      .toggleMeal(meal);
                                },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const CustomLoader(text: 'Cargando menú de hoy...'),
        error: (err, stack) => CustomErrorWidget(
          errorMessage: 'Error al cargar el menú:\n$err',
          onRetry: () => ref.invalidate(todayMenuProvider),
        ),
      ),
      bottomNavigationBar:
          (selectionState.selectedMeals.isNotEmpty && !isPastDeadline)
          ? Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        Text(
                          AppFormatters.formatCurrency(
                            selectionState.totalPrice.toDouble(),
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    CustomButton(
                      text: hasExistingOrder
                          ? 'Actualizar Pedido'
                          : 'Confirmar Pedido',
                      color: AppColors.secondary,
                      isFullWidth: false,
                      onPressed: () => _confirmOrder(
                        context,
                        ref,
                        selectionState.totalPrice,
                        isUpdate: hasExistingOrder,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const CustomEmptyState(
      icon: Icons.restaurant_menu,
      message: 'Aún no hay menú para hoy',
    );
  }

  void _confirmOrder(
    BuildContext context,
    WidgetRef ref,
    double total, {
    bool isUpdate = false,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isUpdate ? 'Actualizar Solicitud' : 'Confirmar Solicitud'),
        content: Text(
          isUpdate
              ? '¿Estás seguro de actualizar este almuerzo por un total de ${AppFormatters.formatCurrency(total.toDouble())}?'
              : '¿Estás seguro de solicitar este almuerzo por un total de ${AppFormatters.formatCurrency(total.toDouble())}?',
        ),
        actions: [
          CustomButton(
            text: 'Cancelar',
            variant: ButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.pop(ctx),
          ),
          CustomButton(
            text: 'Confirmar',
            isFullWidth: false,
            onPressed: () async {
              Navigator.pop(ctx);
              _submitOrder(context, ref);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder(BuildContext context, WidgetRef ref) async {
    CustomSnackbar.showSuccess(context, 'Procesando solicitud...');

    try {
      final orderState = ref.read(orderSelectionProvider);
      // Wait for the provider family to execute
      await ref.read(submitOrderProvider(orderState).future);

      // ref.read(orderSelectionProvider.notifier).clear(); // No limpiar para que se refleje lo seleccionado

      if (context.mounted) {
        CustomSnackbar.showSuccess(context, 'Almuerzo solicitado con éxito');
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackbar.showError(context, 'Error: $e');
      }
    }
  }

  void _populateSelection(WidgetRef ref, dynamic order) {
    final meals = ref.read(todayMenuProvider).value;
    if (meals == null || meals.isEmpty) return;

    final selectedIds = (order.selectedMeals as List)
        .map((m) => m['id'])
        .toList();
    final preselectedMeals = meals
        .where((m) => selectedIds.contains(m.id))
        .toList();

    Future.microtask(() {
      ref.read(orderSelectionProvider.notifier).setMeals(preselectedMeals);
    });
  }
}
