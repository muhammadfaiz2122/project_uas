import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class ClsSplashScreen extends StatelessWidget {
  const ClsSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Navigasi otomatis ke Fung_login setelah 3 detik
    Future.delayed(const Duration(seconds: 3), () {
      Get.offAllNamed('/Fung_login');
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: ClsAppTheme.splashGradient,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Icon dengan efek glow
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ClsAppTheme.primaryGradient,
                boxShadow: [
                  BoxShadow(
                    color: ClsAppTheme.accentCyan.withValues(alpha: 0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.face_retouching_natural_rounded,
                      size: 56,
                      color: Colors.white,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Nama Toko
            ShaderMask(
              shaderCallback: (bounds) =>
                  ClsAppTheme.primaryGradient.createShader(bounds),
              child: Text(
                'MakeupKu',
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Toko Makeup Terpercaya',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: ClsAppTheme.textSecondary,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 50),
            // Loading indicator
            SizedBox(
              width: 36,
              height: 36,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  ClsAppTheme.accentCyan.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
