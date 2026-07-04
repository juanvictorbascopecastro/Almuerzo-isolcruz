import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/meal_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_dropdown.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class AdminMealForm extends ConsumerStatefulWidget {
  final MealModel? meal;

  const AdminMealForm({super.key, this.meal});

  @override
  ConsumerState<AdminMealForm> createState() => _AdminMealFormState();
}

class _AdminMealFormState extends ConsumerState<AdminMealForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _basePriceController;
  late TextEditingController _sopaExtraPriceController;
  late TextEditingController _refrescoExtraPriceController;
  String _selectedCategory = 'Segundo';
  bool _isLoading = false;

  final List<String> _categories = ['Segundo', 'Sopa', 'Postre', 'Refresco'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.meal?.name ?? '');
    _descController = TextEditingController(
      text: widget.meal?.description ?? '',
    );
    _basePriceController = TextEditingController(
      text: widget.meal?.basePrice.toString() ?? '14.0',
    );
    _sopaExtraPriceController = TextEditingController(
      text: widget.meal?.sopaExtraPrice.toString() ?? '0.0',
    );
    _refrescoExtraPriceController = TextEditingController(
      text: widget.meal?.refrescoExtraPrice.toString() ?? '0.0',
    );
    if (widget.meal != null && _categories.contains(widget.meal!.category)) {
      _selectedCategory = widget.meal!.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _basePriceController.dispose();
    _sopaExtraPriceController.dispose();
    _refrescoExtraPriceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final mealRepo = ref.read(mealRepositoryProvider);
      final newMeal = MealModel(
        id: widget.meal?.id ?? '',
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
        basePrice: double.tryParse(_basePriceController.text) ?? 14.0,
        sopaExtraPrice: _selectedCategory == 'Segundo' ? (double.tryParse(_sopaExtraPriceController.text) ?? 0.0) : 0.0,
        refrescoExtraPrice: _selectedCategory == 'Segundo' ? (double.tryParse(_refrescoExtraPriceController.text) ?? 0.0) : 0.0,
        isActive: widget.meal?.isActive ?? true,
        createdAt: widget.meal?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.meal == null) {
        await mealRepo.createMeal(newMeal);
      } else {
        await mealRepo.updateMeal(newMeal);
      }

      if (mounted) {
        Navigator.pop(context);
        CustomSnackbar.showSuccess(context, 'Plato guardado correctamente');
      }
    } catch (e) {
      if (mounted) {
        CustomSnackbar.showError(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.meal == null ? 'Nuevo Plato' : 'Editar Plato',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Nombre del Plato',
                  controller: _nameController,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Campo requerido' : null,
                ),
                CustomDropdown<String>(
                  label: 'Categoría',
                  value: _selectedCategory,
                  items: _categories
                      .map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCategory = val);
                  },
                ),
                if (_selectedCategory == 'Segundo') ...[
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Precio Solo Segundo (Bs)',
                          controller: _basePriceController,
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          label: 'Costo Extra Sopa (Bs)',
                          controller: _sopaExtraPriceController,
                          keyboardType: TextInputType.number,
                          validator: (val) =>
                              val == null || val.isEmpty ? 'Requerido' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Costo Extra Refresco (Bs)',
                    controller: _refrescoExtraPriceController,
                    keyboardType: TextInputType.number,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Requerido' : null,
                  ),
                ] else ...[
                  CustomTextField(
                    label: 'Precio Unitario (Bs)',
                    controller: _basePriceController,
                    keyboardType: TextInputType.number,
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Requerido' : null,
                  ),
                ],
                CustomTextField(
                  label: 'Descripción (Opcional)',
                  controller: _descController,
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                CustomButton(
                  text: 'Guardar',
                  isLoading: _isLoading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
