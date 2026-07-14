import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/login_controller.dart';
import '../theme/app_theme.dart';

class ClsLoginScreen extends StatelessWidget {
  const ClsLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Inisialisasi controller secara lokal untuk halaman ini
    final controller = Get.put(C_LoginController());

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ======= BINGKAI BULAT LOGO APLIKASI =======
                // Logo diatur bentuk bulat (circle) dan dipotong menggunakan ClipOval
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: ClsAppTheme.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: ClsAppTheme.accentCyan.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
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
                          size: 48,
                          color: Colors.white,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Welcome Text
                Text(
                  'Selamat Datang!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: ClsAppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan Fung_login untuk mulai berbelanja di MakeupKu.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: ClsAppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 48),

                // ======= KOTAK INPUT EMAIL =======
                // Desain garis tepinya mengambil dari app_theme.dart
                TextField(
                  controller: controller.emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: ClsAppTheme.textPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Masukkan Email',
                    prefixIcon: Icon(Icons.email_outlined, color: ClsAppTheme.textMuted),
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                  ),
                ),
                const SizedBox(height: 16),

                // Password Input
                Obx(() => TextField(
                      controller: controller.passwordController,
                      obscureText: controller.isObscure.value,
                      style: const TextStyle(color: ClsAppTheme.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Masukkan Password',
                        prefixIcon: const Icon(Icons.lock_outline, color: ClsAppTheme.textMuted),
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.isObscure.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: ClsAppTheme.textMuted,
                          ),
                          onPressed: controller.Fung_togglePasswordVisibility,
                        ),
                      ),
                    )),
                const SizedBox(height: 32),

                // Login Button
                Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : controller.Fung_login,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: controller.isLoading.value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Login'),
                    )),
                const SizedBox(height: 24),
                
                // Forgot Password (Dummy)
                TextButton(
                  onPressed: () {
                    Get.snackbar(
                      'Info',
                      'Fitur lupa password coming soon!',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  child: Text(
                    'Lupa Password?',
                    style: GoogleFonts.poppins(
                      color: ClsAppTheme.accentCyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
