import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import '../theme/app_theme.dart';
import 'product_list_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'promotion_screen.dart';
import 'search_screen.dart';

class ClsHomeScreen extends StatelessWidget {
  ClsHomeScreen({super.key});

  final _currentIndex = 0.obs;

  final List<Widget> _screens = [
    const ClsProductListScreen(),
    const ClsCartScreen(),
    const ClsPromotionScreen(),
    const ClsProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<C_CartController>();

    return Obx(() => Scaffold(
          body: _screens[_currentIndex.value],
          // ======= MENU NAVIGASI BAWAH (BOTTOM NAV) =======
          // Diatur menggunakan Container dan Row alih-alih BottomNavigationBar bawaan
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: ClsAppTheme.secondaryDark,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: Center(
                        heightFactor: 1.0,
                        child: _buildNavItem(
                          icon: Icons.home_rounded,
                          label: 'Beranda',
                          index: 0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        heightFactor: 1.0,
                        child: _buildNavItem(
                          icon: Icons.shopping_cart_rounded,
                          label: 'Keranjang',
                          index: 1,
                          badgeCount: cartController.itemCount.value,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        heightFactor: 1.0,
                        child: _buildNavItem(
                          icon: Icons.local_offer_rounded,
                          label: 'Promo',
                          index: 2,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        heightFactor: 1.0,
                        child: _buildNavItem(
                          icon: Icons.person_rounded,
                          label: 'Profil',
                          index: 3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          floatingActionButton: _currentIndex.value == 0
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Tombol Search
                    FloatingActionButton(
                      heroTag: 'search',
                      onPressed: () => Get.to(() => const ClsSearchScreen()),
                      mini: true,
                      backgroundColor: ClsAppTheme.accentPurple,
                      child: const Icon(Icons.search, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    // Tombol Tambah Produk
                    FloatingActionButton(
                      heroTag: 'add',
                      onPressed: () => Get.toNamed('/add-product'),
                      backgroundColor: ClsAppTheme.accentCyan,
                      child: const Icon(Icons.add, color: ClsAppTheme.primaryDark),
                    ),
                  ],
                )
              : null,
        ));
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    int badgeCount = 0,
  }) {
    final isSelected = _currentIndex.value == index;

    return GestureDetector(
      onTap: () => _currentIndex.value = index,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? ClsAppTheme.accentCyan.withValues(alpha: 0.15)
              : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              color: isSelected ? ClsAppTheme.accentCyan : ClsAppTheme.textMuted,
              size: 26, // Sedikit diperbesar agar pas
            ),
            if (badgeCount > 0)
              Positioned(
                top: -6,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: ClsAppTheme.accentRed,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
