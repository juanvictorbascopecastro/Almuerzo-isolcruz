import 'package:go_router/go_router.dart';
import 'package:isolcruz/presentation/employee/home/providers/employee_home_provider.dart';

import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/models/meal_model.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../providers/admin_bulk_order_provider.dart';
import '../providers/admin_orders_provider.dart'; // For userMapProvider
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_search_field.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_card.dart';
import '../widgets/menu_selection_dialog.dart';

class AdminBulkOrderScreen extends ConsumerStatefulWidget {
  const AdminBulkOrderScreen({super.key});

  @override
  ConsumerState<AdminBulkOrderScreen> createState() =>
      _AdminBulkOrderScreenState();
}

class _AdminBulkOrderScreenState extends ConsumerState<AdminBulkOrderScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(userMapProvider);
    final todayMenuAsync = ref.watch(adminTodayMenuProvider);
    final bulkState = ref.watch(bulkOrderProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Solicitud Masiva',
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: usersAsync.when(
        data: (usersMap) {
          var users = usersMap.values.toList();
          if (_searchQuery.isNotEmpty) {
            users = users
                .where(
                  (u) => u.displayName.toLowerCase().contains(
                    _searchQuery.toLowerCase(),
                  ),
                )
                .toList();
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                color: AppColors.primaryLight.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Registrando para:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      AppFormatters.formatDate(
                        ref.watch(bulkOrderDateProvider),
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: CustomSearchField(
                  hintText: 'Buscar personal...',
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final userMeals = bulkState.selectedOrders[user.uid] ?? [];
                    final existingOrder = bulkState.existingOrders[user.uid];
                    final price = ref
                        .read(bulkOrderProvider.notifier)
                        .calculatePriceForMeals(userMeals);

                    String subtitleText = 'Sin almuerzo asignado';
                    if (userMeals.isNotEmpty) {
                      subtitleText =
                          '${userMeals.map((m) => m.name).join(', ')}\nTotal: ${AppFormatters.formatCurrency(price.toDouble())}';
                      if (existingOrder != null) {
                        final time = TimeOfDay.fromDateTime(
                          existingOrder.updatedAt,
                        );
                        subtitleText +=
                            '\nRegistrado a las ${time.format(context)}';
                      }
                    }

                    return CustomCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.zero,
                      borderColor: userMeals.isNotEmpty
                          ? AppColors.primary
                          : Colors.transparent,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: userMeals.isNotEmpty
                              ? AppColors.primaryLight
                              : Colors.grey.shade300,
                          child: Text(
                            user.displayName.isNotEmpty
                                ? user.displayName.substring(0, 1).toUpperCase()
                                : 'U',
                            style: TextStyle(
                              color: userMeals.isNotEmpty
                                  ? Colors.white
                                  : Colors.grey.shade700,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          user.displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: userMeals.isEmpty
                              ? Text(
                                  subtitleText,
                                  style: const TextStyle(color: Colors.grey),
                                )
                              : Text(
                                  subtitleText,
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                        trailing: Container(
                          decoration: BoxDecoration(
                            color: userMeals.isEmpty
                                ? Colors.grey.shade100
                                : AppColors.primaryLight.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: Icon(
                              userMeals.isEmpty ? Icons.add : Icons.edit,
                            ),
                            color: userMeals.isEmpty
                                ? Colors.grey
                                : AppColors.secondary,
                            onPressed: () {
                              _showMenuDialog(
                                context,
                                ref,
                                user,
                                todayMenuAsync,
                              );
                            },
                          ),
                        ),
                        onTap: () {
                          _showMenuDialog(context, ref, user, todayMenuAsync);
                        },
                      ),
                    );
                  },
                ),
              ),
              if (bulkState.selectedOrders.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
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
                      text: 'Confirmar y Registrar Pedidos',
                      isLoading: bulkState.isSubmitting,
                      onPressed: bulkState.isSubmitting
                          ? null
                          : () async {
                              await ref
                                  .read(bulkOrderProvider.notifier)
                                  .submitBulkOrders(users);
                              if (context.mounted) {
                                CustomSnackbar.showSuccess(
                                  context,
                                  'Pedidos masivos registrados con éxito',
                                );
                                Navigator.pop(context);
                              }
                            },
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const CustomLoader(text: 'Cargando usuarios...'),
        error: (e, st) => CustomErrorWidget(
          errorMessage: 'Error cargando usuarios:\n$e',
          onRetry: () => ref.invalidate(userMapProvider),
        ),
      ),
    );
  }

  void _showMenuDialog(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
    AsyncValue<List<MealModel>> todayMenuAsync,
  ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return todayMenuAsync.when(
          data: (meals) {
            if (meals.isEmpty) {
              return const AlertDialog(
                content: Text('No hay menú publicado para hoy.'),
              );
            }

            // Local state for the dialog
            return MenuSelectionDialog(user: user, meals: meals);
          },
          loading: () => const SizedBox(
            height: 100,
            child: CustomLoader(text: 'Cargando menú...'),
          ),
          error: (e, st) => Dialog(
            child: CustomErrorWidget(
              errorMessage: 'Error al cargar menú: $e',
              onRetry: () => ref.invalidate(todayMenuProvider),
            ),
          ),
        );
      },
    );
  }
}
