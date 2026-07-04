import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../../history/providers/employee_history_provider.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_error_widget.dart';

class EmployeeDebtsScreen extends ConsumerWidget {
  const EmployeeDebtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final ordersAsync = ref.watch(myOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Estado de Cuenta',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) {
            return const CustomEmptyState(
              icon: Icons.person_off,
              message: 'Usuario no encontrado',
            );
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Adeudado',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${AppFormatters.formatCurrency(user.totalDebt.toDouble())}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Detalle de Deudas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Expanded(
                child: ordersAsync.when(
                  data: (orders) {
                    final pendingOrders = orders
                        .where((o) => o.idPayment == null && o.status != 'paid')
                        .toList();

                    if (pendingOrders.isEmpty) {
                      return const Center(
                        child: Text(
                          'No tienes deudas pendientes',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        ref.invalidate(myOrdersProvider);
                      },
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: pendingOrders.length,
                        itemBuilder: (context, index) {
                          final order = pendingOrders[index];
                          final formattedDate =
                              AppFormatters.formatDateTimeRelative(order.date);

                          // Extracting the names of the selected meals
                          final mealNames = order.selectedMeals
                              .map((m) => m['name'])
                              .join(', ');

                          return CustomCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.zero,
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.receipt_long,
                                  color: Colors.red,
                                ),
                              ),
                              title: Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(mealNames),
                              trailing: Text(
                                '${AppFormatters.formatCurrency(order.totalPrice.toDouble())}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const CustomLoader(text: 'Cargando deudas...'),
                  error: (e, st) => CustomErrorWidget(
                    errorMessage: 'Error al cargar deudas:\n$e',
                    onRetry: () => ref.invalidate(myOrdersProvider),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const CustomLoader(text: 'Cargando usuario...'),
        error: (e, st) => CustomErrorWidget(
          errorMessage: 'Error al cargar datos del usuario:\n$e',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
      ),
    );
  }
}
