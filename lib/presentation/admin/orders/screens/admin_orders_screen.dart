import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import '../providers/admin_orders_provider.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_tab_bar.dart';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(orderFilterProvider); //
    final ordersAsync = ref.watch(adminOrdersProvider);
    final usersAsync = ref.watch(userMapProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 3,
      initialIndex: filter.index,
      child: Scaffold(
        appBar: const AdminAppBar(),
        body: Column(
          children: [
            CustomTabBar(
              tabs: const ['Hoy', 'Semana', 'Mes'],
              onTap: (index) {
                final newFilter = OrderFilter.values[index];
                ref.read(orderFilterProvider.notifier).state = newFilter;
              },
            ),
            Divider(
              color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
            ),
            Expanded(
              child: ordersAsync.when(
                data: (orders) {
                  if (orders.isEmpty) {
                    return const CustomEmptyState(
                      icon: Icons.list_alt,
                      message: 'No hay solicitudes en este periodo.',
                    );
                  }

                  // Cargar usuarios para mostrar nombres
                  return usersAsync.when(
                    data: (usersMap) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          ref.invalidate(adminOrdersProvider);
                          ref.invalidate(userMapProvider);
                        },
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: orders.length,
                          itemBuilder: (context, index) {
                            final order = orders[index];
                            final user = usersMap[order.userId];
                            final userName =
                                user?.displayName ?? 'Usuario desconocido';
                            final isPaid =
                                order.idPayment != null ||
                                order.status == 'paid';

                            return CustomCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                // leading: CircleAvatar(
                                //   backgroundColor: AppColors.primaryLight,
                                //   child: Text(
                                //     userName.substring(0, 1).toUpperCase(),
                                //     style: const TextStyle(color: Colors.white),
                                //   ),
                                // ),
                                title: Text(
                                  userName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Para: ${AppFormatters.formatDate(order.date)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Solicitado: ${AppFormatters.formatDateTimeRelative(order.createdAt)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ...order.selectedMeals.map(
                                      (m) => Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '• ${m['name']}',
                                            style: const TextStyle(
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            AppFormatters.formatCurrency(
                                              (m['price_applied'] as num)
                                                  .toDouble(),
                                            ),
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.formatCurrency(
                                        order.totalPrice.toDouble(),
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      isPaid ? 'PAGADO' : 'DEUDA',
                                      style: TextStyle(
                                        color: isPaid
                                            ? Colors.green
                                            : Colors.red,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                    loading: () =>
                        const CustomLoader(text: 'Cargando usuarios...'),
                    error: (e, st) => CustomErrorWidget(
                      errorMessage: 'Error cargando usuarios:\n$e',
                      onRetry: () => ref.invalidate(userMapProvider),
                    ),
                  );
                },
                loading: () =>
                    const CustomLoader(text: 'Cargando solicitudes...'),
                error: (e, st) => CustomErrorWidget(
                  errorMessage: 'Error cargando solicitudes:\n$e',
                  onRetry: () => ref.invalidate(adminOrdersProvider),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            context.push('/admin/bulk-order');
          },
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.group_add, color: Colors.white),
          label: const Text(
            'Solicitud Masiva',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
