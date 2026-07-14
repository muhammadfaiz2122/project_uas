import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';

class C_ProductController extends GetxController {
  // Observable state variables
  final products = <M_Product>[].obs;
  final searchResults = <M_Product>[].obs;
  final categories = <String>[].obs;
  final selectedProduct = Rxn<M_Product>();
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isSearching = false.obs;
  final searchQuery = ''.obs;
  final selectedCategory = ''.obs;
  final errorMessage = ''.obs;

  // Pagination
  final totalProducts = 0.obs;
  final currentSkip = 0.obs;
  final limit = 20;

  @override
  void onInit() {
    super.onInit();
    Fung_fetchProducts();
    Fung_fetchCategories();
  }

  // Fetch produk dari API dengan pagination
  Future<void> Fung_fetchProducts({bool loadMore = false}) async {
    try {
      if (loadMore) {
        isLoadingMore.value = true;
      } else {
        isLoading.value = true;
        currentSkip.value = 0;
        products.clear();
      }
      errorMessage.value = '';

      final result = await ClsApiService.Fung_getProducts(
        limit: limit,
        skip: currentSkip.value,
      );

      final List<M_Product> fetchedProducts = result['products'];
      totalProducts.value = result['total'];

      // ======= [HYBRID DATABASE] =======
      // Ambil produk buatan user dari SQLite
      final List<M_Product> localProducts = await ClsDatabaseService.Fung_getLocalProducts();

      if (loadMore) {
        products.addAll(fetchedProducts);
      } else {
        // Gabungkan produk lokal (di atas) dengan produk API
        products.value = [...localProducts, ...fetchedProducts];
      }

      currentSkip.value += limit;
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Gagal memuat produk: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  // Load more produk (pagination)
  Future<void> Fung_loadMoreProducts() async {
    if (!isLoadingMore.value && products.length < totalProducts.value) {
      await Fung_fetchProducts(loadMore: true);
    }
  }

  // Fetch detail produk berdasarkan ID
  Future<void> Fung_fetchProductById(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      selectedProduct.value = await ClsApiService.Fung_getProductById(id);
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar(
        'Error',
        'Gagal memuat detail produk',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Search produk
  Future<void> Fung_searchProducts(String query) async {
    try {
      if (query.isEmpty) {
        searchResults.clear();
        isSearching.value = false;
        return;
      }

      isSearching.value = true;
      searchQuery.value = query;
      errorMessage.value = '';

      final results = await ClsApiService.Fung_searchProducts(query);
      searchResults.value = results;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSearching.value = false;
    }
  }

  // Fetch kategori
  Future<void> Fung_fetchCategories() async {
    try {
      categories.value = await ClsApiService.Fung_getCategories();
    } catch (e) {
      // Silently handle category fetch errors
    }
  }

  // Fetch produk berdasarkan kategori
  Future<void> Fung_fetchProductsByCategory(String category) async {
    try {
      isLoading.value = true;
      selectedCategory.value = category;
      errorMessage.value = '';

      if (category.isEmpty) {
        await Fung_fetchProducts();
        return;
      }

      final results = await ClsApiService.Fung_getProductsByCategory(category);
      products.value = results;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // POST - Tambah produk baru via API & SQLite
  Future<bool> Fung_addProduct(Map<String, dynamic> productData) async {
    try {
      isLoading.value = true;
      final newProduct = await ClsApiService.Fung_addProduct(productData);
      
      // ======= [HYBRID DATABASE] =======
      // Simpan produk ke memori internal SQLite agar tidak hilang saat refresh
      await ClsDatabaseService.Fung_insertLocalProduct(newProduct);

      products.insert(0, newProduct);
      Get.snackbar(
        'Berhasil',
        'Produk "${newProduct.title}" berhasil ditambahkan!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green, // Warna hijau agar terlihat jelas
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambah produk: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // PUT - Update produk via API
  Future<bool> Fung_updateProduct(int id, Map<String, dynamic> productData) async {
    try {
      isLoading.value = true;
      final updatedProduct = await ClsApiService.Fung_updateProduct(id, productData);
      final index = products.indexWhere((p) => p.id == id);
      if (index != -1) {
        products[index] = updatedProduct;
      }
      Get.snackbar(
        'Berhasil',
        'Produk berhasil diupdate!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengupdate produk: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // DELETE - Hapus produk via API & SQLite
  Future<bool> Fung_deleteProduct(int id) async {
    try {
      // ======= [HYBRID DATABASE] =======
      // Coba hapus dari API DummyJSON
      try {
        await ClsApiService.Fung_deleteProduct(id);
      } catch (e) {
        // Jika error (misal 404 Not Found), abaikan saja.
        // Karena bisa jadi ini adalah produk lokal buatan user yang 
        // memang tidak terdaftar di server internet DummyJSON.
      }

      // Hapus secara permanen dari database lokal SQLite
      await ClsDatabaseService.Fung_deleteLocalProduct(id);

      // Hapus dari layar aplikasi
      products.removeWhere((p) => p.id == id);
      
      Get.snackbar(
        'Berhasil',
        'Produk berhasil dihapus!',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus produk: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return false;
    }
  }

  // Refresh produk (pull-to-refresh)
  Future<void> Fung_refreshProducts() async {
    selectedCategory.value = '';
    await Fung_fetchProducts();
  }
}
