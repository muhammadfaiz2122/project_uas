import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/cart_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_item_widget.dart';

class ClsCartScreen extends StatelessWidget {
  const ClsCartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.find<C_CartController>();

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
                  Text(
                    'Keranjang 🛒',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: ClsAppTheme.textPrimary,
                    ),
                  ),
                  Obx(() {
                    if (cartController.cartItems.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return GestureDetector(
                      onTap: () => _showClearCartDialog(cartController),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ClsAppTheme.accentRed.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_sweep_outlined,
                          color: ClsAppTheme.accentRed,
                          size: 22,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cart Items ListView
            Expanded(
              child: Obx(() {
                if (cartController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ClsAppTheme.accentCyan,
                    ),
                  );
                }

                if (cartController.cartItems.isEmpty) {
                  return _buildEmptyCart();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cartController.cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartController.cartItems[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClsCartItemWidget(
                        item: item,
                        onIncrement: () =>
                            cartController.incrementQuantity(item.id!),
                        onDecrement: () =>
                            cartController.decrementQuantity(item.id!),
                        onDelete: () =>
                            cartController.Fung_removeFromCart(item.id!),
                      ),
                    );
                  },
                );
              }),
            ),

            // Bottom Summary
            Obx(() {
              if (cartController.cartItems.isEmpty) {
                return const SizedBox.shrink();
              }
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ClsAppTheme.secondaryDark,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Detail Harga
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Item',
                            style: GoogleFonts.poppins(
                              color: ClsAppTheme.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${cartController.itemCount.value} item',
                            style: GoogleFonts.poppins(
                              color: ClsAppTheme.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Harga',
                            style: GoogleFonts.poppins(
                              color: ClsAppTheme.textMuted,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '\$${cartController.totalPrice.value.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(
                              color: ClsAppTheme.accentCyan,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Tombol Checkout
                      SizedBox(
                        width: double.infinity,
                        child: GestureDetector(
                          onTap: () {
                            Get.snackbar(
                              'Checkout Berhasil! 🎉',
                              'Terima kasih telah berbelanja di MakeupKu',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: ClsAppTheme.accentGreen.withValues(alpha: 0.2),
                              colorText: ClsAppTheme.accentGreen,
                            );
                            cartController.Fung_clearCart();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              gradient: ClsAppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: ClsAppTheme.accentCyan.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.payment_rounded,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Checkout',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            color: ClsAppTheme.textMuted.withValues(alpha: 0.5),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'Keranjang Kosong',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yuk mulai belanja makeup impianmu!',
            style: GoogleFonts.poppins(
              color: ClsAppTheme.textMuted,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(C_CartController controller) {
    Get.dialog(
      AlertDialog(
        backgroundColor: ClsAppTheme.secondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Kosongkan Keranjang?',
          style: TextStyle(color: ClsAppTheme.textPrimary),
        ),
        content: const Text(
          'Semua item di keranjang akan dihapus.',
          style: TextStyle(color: ClsAppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Batal',
              style: TextStyle(color: ClsAppTheme.textMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.Fung_clearCart();
            },
            child: const Text(
              'Kosongkan',
              style: TextStyle(color: ClsAppTheme.accentRed),
            ),
          ),
        ],
      ),
    );
  }
}
