import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../providers/repository_providers.dart';
import '../providers/theme_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_snackbar.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoadingGoogle = false;
  bool _isLoadingApple = false;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.white : Colors.black,
            ),

            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.restaurant_menu,
                  size: 80,
                  color: Colors
                      .blueAccent, // You can change this to your brand color
                ),
                const SizedBox(height: 24),
                const Text(
                  'IsolCruz Almuerzos',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inicia sesión para continuar',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 48),
                CustomButton(
                  text: 'Continuar con Google',
                  variant: ButtonVariant.outlined,
                  icon: SvgPicture.asset(
                    'assets/icons/google.svg',
                    height: 24,
                    width: 24,
                  ),
                  isLoading: _isLoadingGoogle,
                  onPressed: _isLoadingApple
                      ? null
                      : () async {
                          setState(() => _isLoadingGoogle = true);
                          try {
                            final user = await ref
                                .read(authRepositoryProvider)
                                .signInWithGoogle();
                            if (user == null && context.mounted) {
                              print('Google SignIn: Cancelado por el usuario (retornó null).');
                              CustomSnackbar.showError(
                                context,
                                'Inicio de sesión cancelado',
                              );
                            }
                          } catch (e) {
                            print('Google SignIn Error: $e');
                            if (context.mounted) {
                              final errorString = e.toString().toLowerCase();
                              if (errorString.contains('canceled') || errorString.contains('cancelled')) {
                                CustomSnackbar.showError(
                                  context,
                                  'Inicio de sesión cancelado',
                                );
                              } else {
                                CustomSnackbar.showError(
                                  context,
                                  'Ocurrió un problema al iniciar sesión con Google.',
                                );
                              }
                            }
                          } finally {
                            if (mounted)
                              setState(() => _isLoadingGoogle = false);
                          }
                        },
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Continuar con Apple',
                  color: isDark ? Colors.white : Colors.black,
                  textColor: isDark ? Colors.black : Colors.white,
                  icon: SvgPicture.asset(
                    'assets/icons/apple.svg',
                    height: 24,
                    width: 24,
                    colorFilter: ColorFilter.mode(
                      isDark ? Colors.black : Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  isLoading: _isLoadingApple,
                  onPressed: _isLoadingGoogle
                      ? null
                      : () async {
                          setState(() => _isLoadingApple = true);
                          try {
                            final user = await ref
                                .read(authRepositoryProvider)
                                .signInWithApple();
                            if (user == null && context.mounted) {
                              print('Apple SignIn: Cancelado por el usuario (retornó null).');
                              CustomSnackbar.showError(
                                context,
                                'Inicio de sesión cancelado',
                              );
                            }
                          } catch (e) {
                            print('Apple SignIn Error: $e');
                            if (context.mounted) {
                              final errorString = e.toString().toLowerCase();
                              if (errorString.contains('canceled') || errorString.contains('cancelled') || errorString.contains('1001')) {
                                CustomSnackbar.showError(
                                  context,
                                  'Inicio de sesión cancelado',
                                );
                              } else {
                                CustomSnackbar.showError(
                                  context,
                                  'Ocurrió un problema al iniciar sesión con Apple.',
                                );
                              }
                            }
                          } finally {
                            if (mounted)
                              setState(() => _isLoadingApple = false);
                          }
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
