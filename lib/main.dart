import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'theme/app_theme.dart';
import 'controllers/product_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/camera_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/location_controller.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/product_detail_screen.dart';
import 'screens/add_product_screen.dart';
import 'screens/search_screen.dart';
import 'screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Ubah ke dark untuk mode terang
      ),
    );

    runApp(const ClsMyApp());
  }

  class ClsMyApp extends StatelessWidget {
    const ClsMyApp({super.key});

    @override
    Widget build(BuildContext context) {
      // ======= PUSAT PENGATURAN GETX =======
      // 1. MaterialApp bawaan Flutter WAJIB diganti menjadi GetMaterialApp
      return GetMaterialApp(
        title: 'MakeupKu - Toko Makeup',
        debugShowCheckedModeBanner: false,
        theme: ClsAppTheme.lightTheme, // Ganti pemanggilan theme menjadi lightTheme

      // ======= INJEKSI DEPENDENSI (Mendaftarkan Controller) =======
      // 2. Di sinilah semua brankas data (Controller) didaftarkan saat aplikasi pertama kali menyala
      initialBinding: BindingsBuilder(() {
        Get.put(C_AuthController(), permanent: true);
        Get.put(C_ProductController(), permanent: true);
        Get.put(C_CartController(), permanent: true);
        Get.put(C_AppCameraController(), permanent: true);
        Get.put(C_LocationController(), permanent: true);
      }),

      // Route awal
      initialRoute: '/splash',

      // Definisi Routes (GetX Navigation)
      getPages: [
        GetPage(
          name: '/splash',
          page: () => const ClsSplashScreen(),
        ),
        GetPage(
          name: '/Fung_login',
          page: () => const ClsLoginScreen(),
        ),
        GetPage(
          name: '/home',
          page: () => ClsHomeScreen(),
        ),
        GetPage(
          name: '/product-detail',
          page: () => const ClsProductDetailScreen(),
        ),
        GetPage(
          name: '/add-product',
          page: () => const ClsAddProductScreen(),
        ),
        GetPage(
          name: '/search',
          page: () => const ClsSearchScreen(),
        ),
      ],
    );
  }
}
