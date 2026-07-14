import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/product_controller.dart';
import '../theme/app_theme.dart';

class ClsAddProductScreen extends StatelessWidget {
  const ClsAddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<C_ProductController>();
    final formKey = GlobalKey<FormState>();

    // Form controllers
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final priceController = TextEditingController();
    final brandController = TextEditingController();
    final stockController = TextEditingController();
    final categoryController = TextEditingController();
    final isSubmitting = false.obs;

    return Scaffold(
      backgroundColor: ClsAppTheme.primaryDark,
      appBar: AppBar(
        backgroundColor: ClsAppTheme.primaryDark,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back_rounded, color: ClsAppTheme.textPrimary),
        ),
        title: Text(
          'Tambah Produk',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: ClsAppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ClsAppTheme.accentCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: ClsAppTheme.accentCyan.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: ClsAppTheme.accentCyan,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Produk baru akan ditambahkan melalui REST API (POST)',
                        style: GoogleFonts.poppins(
                          color: ClsAppTheme.accentCyan,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Nama Produk
              _buildLabel('Nama Produk'),
              const SizedBox(height: 8),
              TextFormField(
                controller: titleController,
                style: const TextStyle(color: ClsAppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Contoh: Matte Lipstick',
                  prefixIcon: Icon(Icons.brush, color: ClsAppTheme.textMuted),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama produk wajib diisi';
                  }
                  if (value.length < 3) {
                    return 'Nama produk minimal 3 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Deskripsi
              _buildLabel('Deskripsi'),
              const SizedBox(height: 8),
              TextFormField(
                controller: descriptionController,
                style: const TextStyle(color: ClsAppTheme.textPrimary),
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Deskripsikan produk makeup...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description_outlined,
                        color: ClsAppTheme.textMuted),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi wajib diisi';
                  }
                  if (value.length < 10) {
                    return 'Deskripsi minimal 10 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Harga & Stock (Row)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Harga (\$)'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: priceController,
                          style: const TextStyle(color: ClsAppTheme.textPrimary),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '999.99',
                            prefixIcon: Icon(Icons.attach_money,
                                color: ClsAppTheme.textMuted),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Harga wajib diisi';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Harga tidak valid';
                            }
                            if (double.parse(value) <= 0) {
                              return 'Harga harus > 0';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Stok'),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: stockController,
                          style: const TextStyle(color: ClsAppTheme.textPrimary),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '50',
                            prefixIcon: Icon(Icons.inventory_2_outlined,
                                color: ClsAppTheme.textMuted),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Stok wajib diisi';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Stok tidak valid';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Brand
              _buildLabel('Brand'),
              const SizedBox(height: 8),
              TextFormField(
                controller: brandController,
                style: const TextStyle(color: ClsAppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Contoh: Apple, ASUS, Lenovo',
                  prefixIcon:
                      Icon(Icons.business, color: ClsAppTheme.textMuted),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Brand wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Kategori
              _buildLabel('Kategori'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: categoryController.text.isEmpty ? null : categoryController.text,
                style: const TextStyle(color: ClsAppTheme.textPrimary),
                dropdownColor: ClsAppTheme.secondaryDark,
                decoration: const InputDecoration(
                  hintText: 'Pilih Kategori',
                  prefixIcon: Icon(Icons.category_outlined, color: ClsAppTheme.textMuted),
                ),
                items: productController.categories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    categoryController.text = newValue;
                  }
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Kategori wajib dipilih';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Tombol Submit
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: isSubmitting.value
                          ? null
                          : () async {
                              if (formKey.currentState!.validate()) {
                                isSubmitting.value = true;

                                final productData = {
                                  'title': titleController.text,
                                  'description': descriptionController.text,
                                  'price': double.parse(priceController.text),
                                  'stock': int.parse(stockController.text),
                                  'brand': brandController.text,
                                  'category': categoryController.text,
                                };

                                final success = await productController
                                    .Fung_addProduct(productData);
                                isSubmitting.value = false;

                                if (success) {
                                  // Kembali ke Home Screen dengan bersih
                                  Get.offAllNamed('/home');
                                }
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: isSubmitting.value
                              ? null
                              : ClsAppTheme.primaryGradient,
                          color:
                              isSubmitting.value ? ClsAppTheme.cardDark : null,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: isSubmitting.value
                              ? null
                              : [
                                  BoxShadow(
                                    color: ClsAppTheme.accentCyan
                                        .withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSubmitting.value)
                              const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ClsAppTheme.accentCyan,
                                ),
                              )
                            else ...[
                              const Icon(
                                Icons.add_circle_outline,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Tambah Produk',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: ClsAppTheme.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
