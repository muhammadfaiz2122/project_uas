import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class ClsPromotionScreen extends StatelessWidget {
  const ClsPromotionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Daftar aset promosi yang diharapkan ada di folder assets/images
    final List<String> promos = [
      'assets/images/promo1.png',
      'assets/images/promo2.png',
      'assets/images/promo3.png',
    ];

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Promo Spesial'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: promos.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: ClsAppTheme.softShadow,
              color: ClsAppTheme.secondaryDark,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                promos[index],
                width: double.infinity,
                height: 180, // Tinggi banner
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Tampilan cadangan (placeholder) jika file gambar belum ada
                  return Container(
                    height: 180,
                    width: double.infinity,
                    color: ClsAppTheme.dividerColor,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.local_offer_rounded,
                          size: 48,
                          color: ClsAppTheme.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Banner Promo ${index + 1}',
                          style: GoogleFonts.poppins(
                            color: ClsAppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Simpan foto di: ${promos[index]}',
                          style: GoogleFonts.poppins(
                            color: ClsAppTheme.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
