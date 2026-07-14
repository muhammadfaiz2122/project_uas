import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../controllers/product_controller.dart';
import '../models/product_model.dart';
import '../theme/app_theme.dart';

class ClsSearchScreen extends StatelessWidget {
  const ClsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<C_ProductController>();
    final searchController = TextEditingController();
    final searchResults = <M_Product>[].obs;
    final isSearching = false.obs;
    final hasSearched = false.obs;

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: ClsAppTheme.primaryDark,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_rounded, color: ClsAppTheme.textPrimary),
        ),
        title: Text(
          'Cari Produk',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: ClsAppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: ClsAppTheme.secondaryDark,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: ClsAppTheme.dividerColor),
                boxShadow: [
                  BoxShadow(
                    color: ClsAppTheme.accentCyan.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                style: GoogleFonts.poppins(
                  color: ClsAppTheme.textPrimary,
                  fontSize: 15,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Cari lipstik, bedak, dll...',
                  hintStyle: GoogleFonts.poppins(
                    color: ClsAppTheme.textMuted,
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: ClsAppTheme.accentCyan,
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      searchController.clear();
                      searchResults.clear();
                      hasSearched.value = false;
                    },
                    child: const Icon(
                      Icons.clear_rounded,
                      color: ClsAppTheme.textMuted,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onSubmitted: (value) async {
                  if (value.isNotEmpty) {
                    isSearching.value = true;
                    hasSearched.value = true;
                    try {
                      await productController.Fung_searchProducts(value);
                      searchResults.value =
                          productController.searchResults.toList();
                    } finally {
                      isSearching.value = false;
                    }
                  }
                },
              ),
            ),
          ),

          // Search Results
          Expanded(
            child: Obx(() {
              if (isSearching.value) {
                return _buildSearchShimmer();
              }

              if (!hasSearched.value) {
                return _buildSearchHint();
              }

              if (searchResults.isEmpty) {
                return _buildNoResults(searchController.text);
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final product = searchResults[index];
                  return GestureDetector(
                    onTap: () => Get.toNamed(
                      '/product-detail',
                      arguments: product,
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: ClsAppTheme.glassCard,
                      child: Row(
                        children: [
                          // Gambar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: product.thumbnail,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                width: 80,
                                height: 80,
                                color: ClsAppTheme.cardDark,
                              ),
                              errorWidget: (context, url, error) => Container(
                                width: 80,
                                height: 80,
                                color: ClsAppTheme.cardDark,
                                child: const Icon(
                                  Icons.brush,
                                  color: ClsAppTheme.textMuted,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.poppins(
                                    color: ClsAppTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  product.brand,
                                  style: GoogleFonts.poppins(
                                    color: ClsAppTheme.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                                      style: GoogleFonts.poppins(
                                        color: ClsAppTheme.accentCyan,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (product.discountPercentage > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ClsAppTheme.accentRed
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '-${product.discountPercentage.toStringAsFixed(0)}%',
                                          style: const TextStyle(
                                            color: ClsAppTheme.accentRed,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          color: ClsAppTheme.accentOrange,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          product.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            color: ClsAppTheme.accentOrange,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: ClsAppTheme.textMuted,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHint() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_rounded,
            color: ClsAppTheme.textMuted.withValues(alpha: 0.4),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'Cari produk favoritmu',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ketik nama produk dan tekan Enter',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: ClsAppTheme.textMuted,
            size: 64,
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ditemukan',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tidak ada produk untuk "$query"',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: ClsAppTheme.cardDark,
          highlightColor: ClsAppTheme.secondaryDark,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 100,
            decoration: BoxDecoration(
              color: ClsAppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}
