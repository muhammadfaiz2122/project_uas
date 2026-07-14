import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/camera_controller.dart';
import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';

class ClsProfileScreen extends StatelessWidget {
  const ClsProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cameraController = Get.find<C_AppCameraController>();
    final authController = Get.find<C_AuthController>();

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Header
              Text(
                'Profil Saya',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: ClsAppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 30),

              // Foto Profil
              Obx(() => GestureDetector(
                    onTap: () =>
                        _showImageSourceBottomSheet(context, cameraController),
                    child: Stack(
                      children: [
                        // ======= BINGKAI BULAT FOTO PROFIL =======
                        // Menggunakan Container dengan shape: BoxShape.circle
                        Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: ClsAppTheme.primaryGradient,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    ClsAppTheme.accentCyan.withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: CircleAvatar(
                              radius: 62,
                              backgroundColor: ClsAppTheme.secondaryDark,
                              backgroundImage: cameraController
                                      .profileImagePath.value.isNotEmpty
                                  ? FileImage(File(cameraController
                                      .profileImagePath.value))
                                  : null,
                              child: cameraController
                                      .profileImagePath.value.isEmpty
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 56,
                                      color: ClsAppTheme.textMuted,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        // Edit Icon
                        Positioned(
                          bottom: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: ClsAppTheme.accentCyan,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ClsAppTheme.primaryDark,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: ClsAppTheme.primaryDark,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: 16),
              Text(
                'Tap foto untuk mengubah',
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 30),

              // Info User
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: ClsAppTheme.glassCard,
                child: Column(
                  children: [
                    Obx(() => _buildInfoRow(
                      icon: Icons.person_outline,
                      label: 'Nama',
                      value: authController.userName,
                    )),
                    _buildDivider(),
                    // ======= DATA NAMA & EMAIL DARI LOGIN =======
                    // Diambil dari authController menggunakan state management GetX
                    Obx(() => _buildInfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: authController.userEmail.value,
                    )),
                    _buildDivider(),
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Telepon',
                      value: '+62 895-3512-65299',
                    ),
                    _buildDivider(),
                    _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Alamat',
                      value: 'Jakarta, Indonesia',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Menu Items
              Container(
                width: double.infinity,
                decoration: ClsAppTheme.glassCard,
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Riwayat Pesanan',
                      color: ClsAppTheme.accentCyan,
                      onTap: () {},
                    ),
                    _buildMenuDivider(),
                    _buildMenuItem(
                      icon: Icons.favorite_outline,
                      label: 'Wishlist',
                      color: ClsAppTheme.accentRed,
                      onTap: () {},
                    ),
                    _buildMenuDivider(),
                    _buildMenuItem(
                      icon: Icons.settings_outlined,
                      label: 'Pengaturan',
                      color: ClsAppTheme.accentPurple,
                      onTap: () {},
                    ),
                    _buildMenuDivider(),
                    _buildMenuItem(
                      icon: Icons.help_outline,
                      label: 'Bantuan',
                      color: ClsAppTheme.accentOrange,
                      onTap: () {},
                    ),
                    _buildMenuDivider(),
                    _buildMenuItem(
                      icon: Icons.logout_rounded,
                      label: 'Keluar (Logout)',
                      color: ClsAppTheme.accentRed,
                      onTap: () {
                        Get.defaultDialog(
                          title: 'Logout',
                          middleText: 'Apakah kamu yakin ingin keluar?',
                          textConfirm: 'Ya',
                          textCancel: 'Batal',
                          confirmTextColor: Colors.white,
                          buttonColor: ClsAppTheme.accentRed,
                          cancelTextColor: ClsAppTheme.textPrimary,
                          backgroundColor: ClsAppTheme.secondaryDark,
                          titleStyle: GoogleFonts.poppins(color: ClsAppTheme.textPrimary, fontWeight: FontWeight.bold),
                          middleTextStyle: GoogleFonts.poppins(color: ClsAppTheme.textSecondary),
                          onConfirm: () {
                            Get.offAllNamed('/Fung_login');
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // App Version
              Text(
                'MakeupKu v1.0.0',
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dibuat Oleh Faiz',
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textMuted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showImageSourceBottomSheet(
      BuildContext context, C_AppCameraController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: ClsAppTheme.secondaryDark,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ClsAppTheme.textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pilih Sumber Foto',
              style: GoogleFonts.poppins(
                color: ClsAppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Kamera
                _buildSourceOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Kamera',
                  color: ClsAppTheme.accentCyan,
                  onTap: () {
                    Get.back();
                    controller.setProfileFromCamera();
                  },
                ),
                // Galeri
                _buildSourceOption(
                  icon: Icons.photo_library_rounded,
                  label: 'Galeri',
                  color: ClsAppTheme.accentPurple,
                  onTap: () {
                    Get.back();
                    controller.setProfileFromGallery();
                  },
                ),
                // Hapus foto
                if (controller.profileImagePath.value.isNotEmpty)
                  _buildSourceOption(
                    icon: Icons.delete_rounded,
                    label: 'Hapus',
                    color: ClsAppTheme.accentRed,
                    onTap: () {
                      Get.back();
                      controller.profileImagePath.value = '';
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ClsAppTheme.accentCyan.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: ClsAppTheme.accentCyan, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      color: ClsAppTheme.dividerColor,
      height: 1,
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: ClsAppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(
        color: ClsAppTheme.dividerColor,
        height: 1,
      ),
    );
  }
}
