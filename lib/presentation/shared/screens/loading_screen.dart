import 'package:flutter/material.dart';
import '../../../config/theme/colors.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/icono-isolcruz.png',
              width: 170,
              height: 170,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 20),

            // ISOLCRUZ text
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
                children: [
                  TextSpan(
                    text: 'ISOL',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  TextSpan(
                    text: 'CRUZ',
                    style: TextStyle(color: AppColors.secondary),
                  ),
                ],
              ),
            ),

            // AISLANTES TÉRMICOS
            Text(
              'AISLANTES TÉRMICOS',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 4,
                color: isDark ? Colors.white70 : AppColors.textDark,
              ),
            ),

            const SizedBox(height: 60),

            // Stylized Loader
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  color: AppColors.secondary,
                  strokeWidth: 3.5,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Cargando sesión...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white54 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
