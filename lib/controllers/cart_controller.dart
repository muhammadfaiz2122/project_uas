import 'package:get/get.dart';
import '../models/cart_item_model.dart';
import '../services/database_service.dart';

class C_CartController extends GetxController {
  // Observable state variables
  final cartItems = <M_CartItem>[].obs;
  final isLoading = false.obs;
  final totalPrice = 0.0.obs;
  final itemCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadCartItems();
  }

  // READ - Memuat semua item keranjang dari SQLite
  Future<void> loadCartItems() async {
    try {
      isLoading.value = true;
      cartItems.value = await ClsDatabaseService.Fung_getCartItems();
      _calculateTotals();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memuat keranjang: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // CREATE - Menambahkan item ke keranjang
  Future<void> Fung_addToCart({
    required int productId,
    required String title,
    required double price,
    required String thumbnail,
    int quantity = 1,
  }) async {
    try {
      final cartItem = M_CartItem(
        productId: productId,
        title: title,
        price: price,
        quantity: quantity,
        thumbnail: thumbnail,
        createdAt: DateTime.now().toIso8601String(),
      );

      await ClsDatabaseService.Fung_insertCartItem(cartItem);
      await loadCartItems();

      Get.snackbar(
        'Berhasil! 🛒',
        '$title ditambahkan ke keranjang',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambahkan ke keranjang: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // UPDATE - Mengupdate quantity item
  Future<void> Fung_updateQuantity(int id, int newQuantity) async {
    try {
      if (newQuantity <= 0) {
        await Fung_removeFromCart(id);
        return;
      }

      await ClsDatabaseService.Fung_updateCartItem(id, newQuantity);
      await loadCartItems();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengupdate quantity: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // UPDATE - Increment quantity
  Future<void> incrementQuantity(int id) async {
    final item = cartItems.firstWhereOrNull((item) => item.id == id);
    if (item != null) {
      await Fung_updateQuantity(id, item.quantity + 1);
    }
  }

  // UPDATE - Decrement quantity
  Future<void> decrementQuantity(int id) async {
    final item = cartItems.firstWhereOrNull((item) => item.id == id);
    if (item != null) {
      if (item.quantity <= 1) {
        await Fung_removeFromCart(id);
      } else {
        await Fung_updateQuantity(id, item.quantity - 1);
      }
    }
  }

  // DELETE - Menghapus item dari keranjang
  Future<void> Fung_removeFromCart(int id) async {
    try {
      await ClsDatabaseService.Fung_deleteCartItem(id);
      await loadCartItems();

      Get.snackbar(
        'Dihapus',
        'Item dihapus dari keranjang',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus item: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // DELETE ALL - Mengosongkan keranjang
  Future<void> Fung_clearCart() async {
    try {
      await ClsDatabaseService.Fung_clearCart();
      await loadCartItems();

      Get.snackbar(
        'Berhasil',
        'Keranjang berhasil dikosongkan',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengosongkan keranjang: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Cek apakah produk sudah ada di keranjang
  bool isInCart(int productId) {
    return cartItems.any((item) => item.productId == productId);
  }

  // Hitung total harga dan jumlah item
  void _calculateTotals() {
    double total = 0.0;
    int count = 0;
    for (var item in cartItems) {
      total += item.totalPrice;
      count += item.quantity;
    }
    totalPrice.value = total;
    itemCount.value = count;
  }
}
