import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_error_widget.dart';
import '../../shared/providers/repository_providers.dart';
import '../../shared/providers/auth_provider.dart';
import '../../shared/providers/theme_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_phone_field.dart';
import '../widgets/custom_snackbar.dart';
import '../widgets/custom_alert_message.dart';

class PendingApprovalScreen extends ConsumerStatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  ConsumerState<PendingApprovalScreen> createState() =>
      _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends ConsumerState<PendingApprovalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _phone = '';
  bool _isLoading = false;
  bool _isAdminOrApproved = false;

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

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      final idTokenResult = await firebaseUser.getIdTokenResult(true);
      final claims = idTokenResult.claims ?? {};
      final hasAccess = claims['isolcruz.almuerzo'] == true;
      final isAdmin = claims['role'] == 'admin';
      setState(() {
        _isAdminOrApproved = hasAccess || isAdmin;
      });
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

  String _getDynamicMessage(bool hasPhone, bool hasName) {
    if (!hasPhone && !hasName) {
      return 'Para continuar, necesitas completar tu nombre y número de celular.';
    } else if (!hasPhone) {
      return 'Para continuar, es obligatorio registrar tu número de celular.';
    } else if (!hasName) {
      return 'Para continuar, necesitas registrar tu nombre.';
    } else if (!_isAdminOrApproved) {
      return 'Tus datos están completos. Tu cuenta está a la espera de ser aprobada por un administrador.';
    }
    return 'Tus datos están completos.';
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

        // Verificar el estado de aprobación actualizando el token
        bool isApproved = _isAdminOrApproved;
        final firebaseUser = FirebaseAuth.instance.currentUser;
        if (firebaseUser != null) {
          final idTokenResult = await firebaseUser.getIdTokenResult(true);
          final claims = idTokenResult.claims ?? {};
          final hasAccess = claims['isolcruz.almuerzo'] == true;
          final isAdmin = claims['role'] == 'admin';
          isApproved = hasAccess || isAdmin;
        }

        if (mounted) {
          CustomSnackbar.showSuccess(context, 'Datos guardados correctamente');

          if (isApproved) {
            // Si está aprobado, refrescamos el authState para que el router evalúe la navegación
            ref.invalidate(currentUserProvider);
            ref.invalidate(authStateProvider);
          } else {
            // Si no está aprobado, solo actualizamos los datos en UI pero evitamos
            // invalidar authStateProvider para no disparar un salto de navegación innecesario.
            ref.invalidate(currentUserProvider);
            setState(() {
              _isAdminOrApproved = false;
            });
          }
        }
      }
    } catch (e) {
      print(e);
      if (mounted) {
        CustomSnackbar.showError(context, 'Error guardando datos: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _checkApprovalStatus() async {
    setState(() => _isLoading = true);
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        // Forzamos la recarga del token para obtener los custom claims actualizados
        final idTokenResult = await firebaseUser.getIdTokenResult(true);
        final claims = idTokenResult.claims ?? {};
        final hasAccess = claims['isolcruz.almuerzo'] == true;
        final isAdmin = claims['role'] == 'admin';
        final isApproved = hasAccess || isAdmin;

        ref.invalidate(currentUserProvider);

        if (mounted) {
          setState(() {
            _isAdminOrApproved = isApproved;
          });
          if (isApproved) {
            CustomSnackbar.showSuccess(context, '¡Permisos actualizados!');
            ref.invalidate(authStateProvider);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Aún no se ha aprobado tu cuenta.')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackbar.showError(context, 'Error al verificar estado: $e');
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
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Completar Perfil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: userModelAsync.when(
        data: (userModel) {
          if (userModel == null) {
            return CustomErrorWidget(
              errorMessage: 'Error cargando usuario',
              onRetry: () => ref.invalidate(currentUserProvider),
            );
          }

          final hasPhone =
              userModel.phoneNumber != null &&
              userModel.phoneNumber!.trim().isNotEmpty;
          final hasName = userModel.displayName.trim().isNotEmpty;

          final dynamicMessage = _getDynamicMessage(hasPhone, hasName);
          final providerName = _getProviderName();

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomAlertMessage(
                      type: (!hasPhone || !hasName)
                          ? AlertType.warning
                          : AlertType.pending,
                      title: (!hasPhone || !hasName)
                          ? 'Datos Incompletos'
                          : 'Solicitud Pendiente',
                      message: dynamicMessage,
                    ),
                    const SizedBox(height: 32),

                    // Email Disabled Field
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
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'El nombre es obligatorio'
                          : null,
                    ),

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
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Verificar Estado',
                      variant: ButtonVariant.outlined,
                      isLoading: _isLoading,
                      onPressed: _checkApprovalStatus,
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Cerrar Sesión',
                      variant: ButtonVariant.outlined,
                      color: Colors.red,
                      icon: const Icon(Icons.logout, color: Colors.red),
                      onPressed: () async {
                        await ref.read(authRepositoryProvider).signOut();
                      },
                    ),
                  ],
                ),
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
