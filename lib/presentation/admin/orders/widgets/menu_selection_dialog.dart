import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_button.dart';
import '../../../../../data/models/user_model.dart';
import '../../../../../data/models/meal_model.dart';
import 'package:isolcruz/config/theme/colors.dart';
import '../../../../../core/utils/formatters.dart';
import '../providers/admin_bulk_order_provider.dart';

class MenuSelectionDialog extends ConsumerStatefulWidget {
  final UserModel user;
  final List<MealModel> meals;

  const MenuSelectionDialog({
    super.key,
    required this.user,
    required this.meals,
  });

  @override
  ConsumerState<MenuSelectionDialog> createState() =>
      _MenuSelectionDialogState();
}

class _MenuSelectionDialogState extends ConsumerState<MenuSelectionDialog> {
  late List<MealModel> _selected;

  @override
  void initState() {
    super.initState();
    final bulkState = ref.read(bulkOrderProvider);
    _selected = List.from(bulkState.selectedOrders[widget.user.uid] ?? []);
  }

  @override
  Widget build(BuildContext context) {
    final price = ref
        .read(bulkOrderProvider.notifier)
        .calculatePriceForMeals(_selected);

    return AlertDialog(
      title: Text(
        'Menú para ${widget.user.displayName}',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.only(top: 16, bottom: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: widget.meals.length,
          separatorBuilder: (ctx, i) => const Divider(height: 1),
          itemBuilder: (ctx, i) {
            final meal = widget.meals[i];
            final isSelected = _selected.any((m) => m.id == meal.id);
            return CheckboxListTile(
              activeColor: AppColors.primary,
              title: Text(
                meal.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${meal.category} • Base: ${AppFormatters.formatCurrency(meal.basePrice.toDouble())}',
              ),
              value: isSelected,
              onChanged: (val) {
                setState(() {
                  if (val == true) {
                    _selected.add(meal);
                  } else {
                    _selected.removeWhere((m) => m.id == meal.id);
                  }
                });
              },
            );
          },
        ),
      ),
      actionsPadding: const EdgeInsets.all(16),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Total calculado: ${AppFormatters.formatCurrency(price.toDouble())}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Cancelar',
                    variant: ButtonVariant.outlined,
                    isFullWidth: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Asignar',
                    isFullWidth: true,
                    onPressed: () {
                      ref
                          .read(bulkOrderProvider.notifier)
                          .setMealsForUser(widget.user.uid, _selected);
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
