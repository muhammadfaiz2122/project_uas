import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../controllers/product_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class ClsProductListScreen extends StatelessWidget {
  const ClsProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<C_ProductController>();

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MakeupKu 💄',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ClsAppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Temukan makeup impianmu',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: ClsAppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  // Refresh Button
                  GestureDetector(
                    onTap: () => productController.Fung_refreshProducts(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ClsAppTheme.secondaryDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ClsAppTheme.dividerColor),
                      ),
                      child: const Icon(
                        Icons.refresh_rounded,
                        color: ClsAppTheme.accentCyan,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Kategori Horizontal
            SizedBox(
              height: 40,
              child: Obx(() {
                // PENTING: Panggil variabel observable di luar builder agar Obx melacaknya
                final selectedCat = productController.selectedCategory.value;
                final categories = ['Semua', ...productController.categories];
                
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = (index == 0 && selectedCat.isEmpty) ||
                        selectedCat == category;

                    return GestureDetector(
                      onTap: () {
                        if (index == 0) {
                          productController.Fung_fetchProductsByCategory('');
                        } else {
                          productController.Fung_fetchProductsByCategory(category);
                        }
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? ClsAppTheme.primaryGradient
                              : null,
                          color: isSelected ? null : ClsAppTheme.secondaryDark,
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? null
                              : Border.all(color: ClsAppTheme.dividerColor),
                        ),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : ClsAppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.normal,
                            fontFamily: GoogleFonts.poppins().fontFamily,
                          ),
                          child: Text(category),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
            const SizedBox(height: 16),

            // M_Product Grid
            Expanded(
              child: Obx(() {
                if (productController.isLoading.value &&
                    productController.products.isEmpty) {
                  return _buildShimmerGrid();
                }

                if (productController.errorMessage.value.isNotEmpty &&
                    productController.products.isEmpty) {
                  return _buildErrorWidget(productController);
                }

                if (productController.products.isEmpty) {
                  return _buildEmptyWidget();
                }

                return RefreshIndicator(
                  onRefresh: productController.Fung_refreshProducts,
                  color: ClsAppTheme.accentCyan,
                  backgroundColor: ClsAppTheme.secondaryDark,
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollEndNotification &&
                          notification.metrics.extentAfter < 200) {
                        productController.Fung_loadMoreProducts();
                      }
                      return false;
                    },
                    child: GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      // ======= PENGATURAN TATA LETAK GRID =======
                      // Di sinilah jumlah kolom (3) dan jarak antar kotak diatur
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: productController.products.length +
                          (productController.isLoadingMore.value ? 2 : 0),
                      itemBuilder: (context, index) {
                        if (index >= productController.products.length) {
                          return _buildShimmerCard();
                        }

                        final product = productController.products[index];
                        return ClsProductCard(
                          product: product,
                          onTap: () =>
                              Get.toNamed('/product-detail', arguments: product),
                        );
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Shimmer loading grid
  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildShimmerCard(),
    );
  }

  Widget _buildShimmerCard() {
    return Shimmer.fromColors(
      baseColor: ClsAppTheme.cardDark,
      highlightColor: ClsAppTheme.secondaryDark,
      child: Container(
        decoration: BoxDecoration(
          color: ClsAppTheme.cardDark,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(C_ProductController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: ClsAppTheme.accentRed,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Gagal memuat data',
              style: TextStyle(
                color: ClsAppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pastikan koneksi internet kamu stabil',
              style: TextStyle(
                color: ClsAppTheme.textMuted,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => controller.Fung_refreshProducts(),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            color: ClsAppTheme.textMuted,
            size: 64,
          ),
          SizedBox(height: 16),
          Text(
            'Tidak ada produk',
            style: TextStyle(
              color: ClsAppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
