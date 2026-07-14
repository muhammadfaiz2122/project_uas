import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_theme.dart';
import 'auth_controller.dart';

class C_LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  
  final isObscure = true.obs;
  final isLoading = false.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void Fung_togglePasswordVisibility() {
    isObscure.value = !isObscure.value;
  }

  void Fung_login() {
    final email = emailController.text.trim();
    final password = passwordController.text;

    // Validasi kosong
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Login Gagal',
        'Email dan password tidak boleh kosong!',
        backgroundColor: ClsAppTheme.accentRed,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    // ======= LOGIKA VALIDASI (REGEX) =======
    // Kita menggunakan ekspresi reguler (Regex) standar untuk memastikan 
    // pola penulisan emailnya benar (contoh: nama@domain.com)
    final bool isEmailValid = 
        RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);

    if (!isEmailValid) {
      Get.snackbar(
        'Format Email Salah',
        'Mohon masukkan alamat email yang valid!',
        backgroundColor: ClsAppTheme.accentOrange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    // Simulasi proses loading
    isLoading.value = true;
    
    Future.delayed(const Duration(seconds: 1), () {
      isLoading.value = false;
      // Simpan email ke C_AuthController
      Get.find<C_AuthController>().Fung_login(email);
      // Jika berhasil, pergi ke halaman Home
      Get.offAllNamed('/home');
      
      Get.snackbar(
        'Berhasil',
        'Selamat datang di MakeupKu!',
        backgroundColor: ClsAppTheme.accentGreen,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
      );
    });
  }
}
