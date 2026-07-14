import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class C_AppCameraController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  // Observable state
  final profileImagePath = ''.obs;
  final reviewImagePath = ''.obs;
  final isLoading = false.obs;

  // Ambil foto dari kamera
  Future<String?> pickFromCamera() async {
    try {
      isLoading.value = true;
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (photo != null) {
        return photo.path;
      }
      return null;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengakses kamera: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Ambil foto dari galeri
  Future<String?> pickFromGallery() async {
    try {
      isLoading.value = true;
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        return image.path;
      }
      return null;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengakses galeri: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  // Set foto profil dari kamera
  Future<void> setProfileFromCamera() async {
    final path = await pickFromCamera();
    if (path != null) {
      profileImagePath.value = path;
    }
  }

  // Set foto profil dari galeri
  Future<void> setProfileFromGallery() async {
    final path = await pickFromGallery();
    if (path != null) {
      profileImagePath.value = path;
    }
  }

  // Set foto review dari kamera
  Future<void> setReviewFromCamera() async {
    final path = await pickFromCamera();
    if (path != null) {
      reviewImagePath.value = path;
    }
  }

  // Set foto review dari galeri
  Future<void> setReviewFromGallery() async {
    final path = await pickFromGallery();
    if (path != null) {
      reviewImagePath.value = path;
    }
  }

  // Cek apakah ada foto profil
  bool get hasProfileImage => profileImagePath.value.isNotEmpty;

  // Cek apakah file foto masih ada
  bool get isProfileImageValid {
    if (profileImagePath.value.isEmpty) return false;
    return File(profileImagePath.value).existsSync();
  }
}

