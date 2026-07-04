import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../../../../data/models/user_model.dart';
import '../providers/admin_payments_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_confirm_dialog.dart';
import '../../../shared/widgets/custom_tab_bar.dart';
import '../../../shared/widgets/custom_empty_state.dart';

class AdminPaymentDetailScreen extends ConsumerWidget {
  final UserModel user;

  const AdminPaymentDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Detalle: ${user.displayName}'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            const CustomTabBar(tabs: ['Pendientes', 'Historial']),
            Expanded(
              child: TabBarView(
                children: [
                  _PendingTab(user: user),
                  _HistoryTab(user: user),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingTab extends ConsumerWidget {
  final UserModel user;

  const _PendingTab({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(userPendingOrdersProvider(user.uid));
    final selectionState = ref.watch(paymentSelectionProvider(user.uid));

    return pendingAsync.when(
      data: (orders) {
        if (orders.isEmpty) {
          return const CustomEmptyState(
            message: 'No hay deudas pendientes para este usuario.',
            icon: Icons.receipt_long_outlined,
          );
        }

        final selectedOrders = orders
            .where((o) => selectionState.selectedOrderIds.contains(o.id))
            .toList();
        final totalSelectedPrice = selectedOrders.fold(
          0.0,
          (sum, item) => sum + item.totalPrice,
        );

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Deuda: ${AppFormatters.formatCurrency(user.totalDebt.toDouble())}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (selectionState.selectedOrderIds.length ==
                          orders.length) {
                        ref
                            .read(paymentSelectionProvider(user.uid).notifier)
                            .deselectAll();
                      } else {
                        ref
                            .read(paymentSelectionProvider(user.uid).notifier)
                            .selectAll(orders);
                      }
                    },
                    child: Text(
                      selectionState.selectedOrderIds.length == orders.length
                          ? 'Deseleccionar todo'
                          : 'Seleccionar todo',
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(userPendingOrdersProvider(user.uid));
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    final isSelected = selectionState.selectedOrderIds.contains(
                      order.id,
                    );

                    return CustomCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.zero,
                      borderColor: isSelected ? Colors.green : null,
                      child: CheckboxListTile(
                        value: isSelected,
                        activeColor: Colors.green,
                        title: Text(
                          AppFormatters.formatDateTimeRelative(order.date),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          order.selectedMeals.map((m) => m['name']).join(', '),
                        ),
                        secondary: Text(
                          AppFormatters.formatCurrency(
                            order.totalPrice.toDouble(),
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        onChanged: (val) {
                          ref
                              .read(paymentSelectionProvider(user.uid).notifier)
                              .toggleOrder(order.id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            if (selectionState.selectedOrderIds.isNotEmpty)
              Container(
                width: double.infinity,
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
                  child: CustomButton(
                    text:
                        'Registrar Pago (${AppFormatters.formatCurrency(totalSelectedPrice.toDouble())})',
                    color: Colors.green,
                    isLoading: selectionState.isSubmitting,
                    onPressed: selectionState.isSubmitting
                        ? null
                        : () => _handlePaymentConfirmation(
                            context,
                            ref,
                            selectedOrders,
                            user,
                            totalSelectedPrice.toDouble(),
                          ),
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const CustomLoader(text: 'Cargando deudas...'),
      error: (e, st) => CustomErrorWidget(
        errorMessage: 'Error al cargar deudas:\n$e',
        onRetry: () => ref.invalidate(userPendingOrdersProvider(user.uid)),
      ),
    );
  }

  Future<void> _handlePaymentConfirmation(
    BuildContext context,
    WidgetRef ref,
    List<dynamic>
    selectedOrders, //uso dinamico para evitar problemas de importación
    UserModel user,
    double totalSelectedPrice,
  ) async {
    final confirm = await CustomConfirmDialog.show(
      context: context,
      title: 'Confirmar Pago',
      message:
          '¿Registrar el pago por un total de ${AppFormatters.formatCurrency(totalSelectedPrice)}?\n\nEsto marcará las solicitudes seleccionadas como pagadas.',
      confirmText: 'Confirmar Pago',
    );

    if (confirm == true && context.mounted) {
      // cast porque me da error de tipado al pasarlo como parametro
      //lo que pasa es que necesito enviar los datos de los pedidos que esten seleccionados
      await ref
          .read(paymentSelectionProvider(user.uid).notifier)
          .submitPayment(selectedOrders.cast(), user);

      if (context.mounted) {
        CustomSnackbar.showSuccess(context, 'Pagos registrados exitosamente');
      }
    }
  }
}

class _HistoryTab extends ConsumerWidget {
  final UserModel user;

  const _HistoryTab({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(userPaymentHistoryProvider(user.uid));

    return historyAsync.when(
      data: (payments) {
        if (payments.isEmpty) {
          return const CustomEmptyState(
            message: 'No hay pagos registrados recientemente.',
            icon: Icons.history,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(userPaymentHistoryProvider(user.uid));
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];
              return CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    AppFormatters.formatCurrency(payment.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    'Registrado: ${AppFormatters.formatDateTimeRelative(payment.date)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final confirm = await CustomConfirmDialog.show(
                        context: context,
                        title: 'Anular Pago',
                        message:
                            '¿Estás seguro de anular este pago?\n\nLas órdenes volverán a estar pendientes y se restaurará la deuda.',
                        confirmText: 'Anular',
                        isDestructive: true,
                      );
                      if (confirm == true) {
                        await ref
                            .read(paymentCancellationProvider.notifier)
                            .cancelPayment(payment);
                        if (context.mounted) {
                          CustomSnackbar.showSuccess(
                            context,
                            'Pago anulado correctamente',
                          );
                        }
                      }
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const CustomLoader(text: 'Cargando historial...'),
      error: (e, st) => CustomErrorWidget(
        errorMessage: 'Error al cargar historial:\n$e',
        onRetry: () => ref.invalidate(userPaymentHistoryProvider(user.uid)),
      ),
    );
  }
}
