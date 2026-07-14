import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/cart_controller.dart';
import '../controllers/product_controller.dart';
import '../controllers/location_controller.dart';
import '../models/product_model.dart';
import '../theme/app_theme.dart';

class ClsProductDetailScreen extends StatelessWidget {
  const ClsProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Handle error jika terjadi hard refresh dan data produk hilang
    if (Get.arguments == null || Get.arguments is! M_Product) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed('/home'); // Atau kembalikan ke awal jika routingmu bernama '/home'
      });
      return Scaffold(
        backgroundColor: ClsAppTheme.primaryDark,
        appBar: AppBar(),
        body: const Center(
          child: Text('Data produk hilang karena refresh. Kembali ke awal...'),
        ),
      );
    }
    
    final M_Product product = Get.arguments as M_Product;
    final cartController = Get.find<C_CartController>();
    final locationController = Get.find<C_LocationController>();
    final mapController = MapController();
    final currentImage = 0.obs;

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      body: CustomScrollView(
        slivers: [
          // App Bar dengan gambar
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: ClsAppTheme.secondaryDark,
            leading: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  // Delete product via API
                  Get.dialog(
                    AlertDialog(
                      backgroundColor: ClsAppTheme.secondaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      title: const Text(
                        'Hapus Produk?',
                        style: TextStyle(color: ClsAppTheme.textPrimary),
                      ),
                      content: Text(
                        'Apakah kamu yakin ingin menghapus "${product.title}"?',
                        style: const TextStyle(color: ClsAppTheme.textSecondary),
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
                          onPressed: () async {
                            Get.back();
                            final productController =
                                Get.find<C_ProductController>();
                            final success =
                                await productController.Fung_deleteProduct(product.id);
                            if (success) {
                              // Kembali ke Home Screen dengan bersih
                              Get.offAllNamed('/home');
                            }
                          },
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: ClsAppTheme.accentRed),
                          ),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete_outline, color: ClsAppTheme.accentRed),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  // Image Carousel
                  PageView.builder(
                    itemCount: product.images.isNotEmpty
                        ? product.images.length
                        : 1,
                    onPageChanged: (index) => currentImage.value = index,
                    itemBuilder: (context, index) {
                      final imageUrl = product.images.isNotEmpty
                          ? product.images[index]
                          : product.thumbnail;
                      return CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: ClsAppTheme.cardDark,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: ClsAppTheme.accentCyan,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: ClsAppTheme.cardDark,
                          child: const Icon(
                            Icons.brush,
                            size: 64,
                            color: ClsAppTheme.textMuted,
                          ),
                        ),
                      );
                    },
                  ),
                  // Gradient overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            ClsAppTheme.primaryDark.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Image Indicators
                  if (product.images.length > 1)
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Obx(() => Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              product.images.length,
                              (index) => Container(
                                width: currentImage.value == index ? 24 : 8,
                                height: 8,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                decoration: BoxDecoration(
                                  color: currentImage.value == index
                                      ? ClsAppTheme.accentCyan
                                      : ClsAppTheme.textMuted.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          )),
                    ),
                ],
              ),
            ),
          ),

          // M_Product Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori & Brand
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ClsAppTheme.accentPurple.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.category.toUpperCase(),
                          style: const TextStyle(
                            color: ClsAppTheme.accentPurple,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ClsAppTheme.accentCyan.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.brand,
                          style: const TextStyle(
                            color: ClsAppTheme.accentCyan,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Nama Produk
                  Text(
                    product.title,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ClsAppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Rating & Stock
                  Row(
                    children: [
                      // Rating
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: ClsAppTheme.accentOrange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: ClsAppTheme.accentOrange,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              product.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: ClsAppTheme.accentOrange,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Stock
                      Icon(
                        Icons.inventory_2_outlined,
                        color: product.stock > 0
                            ? ClsAppTheme.accentGreen
                            : ClsAppTheme.accentRed,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.stock > 0
                            ? 'Stok: ${product.stock}'
                            : 'Habis',
                        style: TextStyle(
                          color: product.stock > 0
                              ? ClsAppTheme.accentGreen
                              : ClsAppTheme.accentRed,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Harga
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    // ======= DESAIN BINGKAI HARGA =======
                    // Warna biru gradasi (gradient) diambil dari ClsAppTheme.gradientCard
                    decoration: ClsAppTheme.gradientCard,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.discountPercentage > 0) ...[
                          Row(
                            children: [
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: ClsAppTheme.textMuted,
                                  fontSize: 16,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: ClsAppTheme.textMuted,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: ClsAppTheme.accentRed.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '-${product.discountPercentage.toStringAsFixed(0)}%',
                                  style: const TextStyle(
                                    color: ClsAppTheme.accentRed,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          '\$${product.discountedPrice.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: ClsAppTheme.accentCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Deskripsi
                  Text(
                    'Deskripsi',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ClsAppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: ClsAppTheme.textSecondary,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Lokasi Toko / Pengiriman
                  Text(
                    'Lokasi Pengiriman',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ClsAppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: ClsAppTheme.accentCyan.withValues(alpha: 0.3)),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Stack(
                      children: [
                        Obx(() {
                          final center = locationController.currentLocation.value ??
                              locationController.defaultLocation;

                          return FlutterMap(
                            mapController: mapController,
                            options: MapOptions(
                              initialCenter: center,
                              initialZoom: 14.0,
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                              ),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.uas.project_uas',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: center,
                                    width: 50,
                                    height: 50,
                                    child: Icon(
                                      Icons.location_on,
                                      color: locationController.currentLocation.value != null 
                                        ? ClsAppTheme.accentCyan 
                                        : ClsAppTheme.accentRed,
                                      size: 40,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }),
                        // Tombol Locate Me
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Obx(() => FloatingActionButton(
                            mini: true,
                            backgroundColor: ClsAppTheme.accentCyan,
                            onPressed: locationController.isGettingLocation.value
                                ? null
                                : () async {
                                    await locationController.Fung_getCurrentLocation();
                                    if (locationController.currentLocation.value != null) {
                                      mapController.move(
                                        locationController.currentLocation.value!,
                                        15.0,
                                      );
                                    }
                                  },
                            child: locationController.isGettingLocation.value
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.my_location, color: Colors.white),
                          )),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom Bar - Add to Cart
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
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
          child: Row(
            children: [
              // Harga
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Harga',
                      style: TextStyle(
                        color: ClsAppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: ClsAppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Tambah ke Keranjang
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    cartController.Fung_addToCart(
                      productId: product.id,
                      title: product.title,
                      price: product.discountedPrice,
                      thumbnail: product.thumbnail,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Tambah',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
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
      ),
    );
  }
}
