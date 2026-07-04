import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_error_widget.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/custom_phone_field.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class AdminProfileScreen extends ConsumerStatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  ConsumerState<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends ConsumerState<AdminProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _phone = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final user = await ref.read(currentUserProvider.future);
    if (user != null) {
      _nameController.text = user.displayName;
      _phone = user.phoneNumber ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _getProviderName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.providerData.isNotEmpty) {
      final providerId = user.providerData.first.providerId;
      if (providerId.contains('google')) return 'Google';
      if (providerId.contains('apple')) return 'Apple';
    }
    return 'Correo/Contraseña';
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (_phone.isEmpty) {
      CustomSnackbar.showError(context, 'El número de celular es requerido');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final userModel = await ref.read(currentUserProvider.future);
      if (userModel != null) {
        await ref
            .read(userRepositoryProvider)
            .updateUserProfile(
              userModel.uid,
              _nameController.text.trim(),
              _phone,
            );
        if (mounted) {
          CustomSnackbar.showSuccess(context, 'Datos guardados correctamente');
          ref.invalidate(currentUserProvider);
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackbar.showError(context, 'Error guardando datos: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userModelAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: const AdminAppBar(customTitle: 'Editar Perfil'),
      body: userModelAsync.when(
        data: (userModel) {
          if (userModel == null) {
            return const CustomEmptyState(
              icon: Icons.person_off,
              message: 'Error cargando usuario',
            );
          }

          final providerName = _getProviderName();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Información Personal',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Campo de correo deshabilitado
                  TextFormField(
                    initialValue: userModel.email,
                    enabled: false,
                    style: const TextStyle(color: Colors.grey),
                    decoration: InputDecoration(
                      labelText: 'Correo Electrónico',
                      filled: true,
                      fillColor: Colors.grey.withAlpha(20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Registrado mediante: $providerName',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 24),

                  CustomTextField(
                    label: 'Nombre Completo',
                    controller: _nameController,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'El nombre es obligatorio'
                        : null,
                  ),
                  const SizedBox(height: 16),

                  CustomPhoneField(
                    label: 'Número de Celular',
                    initialValue: userModel.phoneNumber,
                    onChanged: (phone) {
                      _phone = phone.phoneNumber ?? '';
                    },
                  ),

                  const SizedBox(height: 32),
                  CustomButton(
                    text: 'Guardar Cambios',
                    isLoading: _isLoading,
                    onPressed: _saveChanges,
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => CustomErrorWidget(
          errorMessage: 'Error: $e',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
      ),
    );
  }
}
