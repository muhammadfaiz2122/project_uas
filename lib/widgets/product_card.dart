import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../models/product_model.dart';
import '../theme/app_theme.dart';

class ClsProductCard extends StatelessWidget {
  final M_Product product;
  final VoidCallback onTap;

  const ClsProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // ======= DESAIN KOTAK / BINGKAI PRODUK =======
        // Di sini kita mengatur warna background putih, sudut melengkung, dan garis batas
        decoration: BoxDecoration(
          color: ClsAppTheme.secondaryDark, // Background putih
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ClsAppTheme.dividerColor), // Kasih garis batas tipis yang rapi
        ),
        clipBehavior: Clip.hardEdge, // Biar isi dalam kartu tidak keluar dari sudut membulat
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // Memaksa isi melebar ke seluruh kartu
          children: [
            // Bagian Atas: Gambar (Lebih dominan)
            Expanded(
              flex: 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: product.thumbnail,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: Colors.grey[200]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(color: Colors.white),
                    ),
                    errorWidget: (context, url, error) => const Icon(Icons.brush, color: ClsAppTheme.textMuted, size: 40),
                  ),
                  // Badge Diskon Sederhana (Pojok Kiri)
                  if (product.discountPercentage > 0)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: const BoxDecoration(
                          color: ClsAppTheme.accentRed,
                          borderRadius: BorderRadius.only(bottomRight: Radius.circular(12)), // Unik: melengkung di satu sisi
                        ),
                        child: Text(
                          'Diskon ${product.discountPercentage.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Bagian Tengah: Teks (Rata Tengah / Centered)
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Judul Produk dibuat ke tengah
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ClsAppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Harga di bawah judul, rata tengah
                    Text(
                      '\$${product.discountedPrice.toStringAsFixed(2)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: ClsAppTheme.accentCyan,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Bagian Bawah: Tombol Lebar Penuh (Pita Bawah)
            Container(
              color: ClsAppTheme.accentPurple, // Warna tombol di bagian bawah kartu
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'Lihat Detail',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
