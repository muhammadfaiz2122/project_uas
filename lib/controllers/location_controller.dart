import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class C_LocationController extends GetxController {
  // Koordinat statis sebagai fallback (Jakarta)
  final defaultLocation = const LatLng(-6.200000, 106.816666);
  
  final currentLocation = Rxn<LatLng>();
  final isGettingLocation = false.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> Fung_getCurrentLocation() async {
    isGettingLocation.value = true;
    try {
      bool serviceEnabled;
      LocationPermission permission;

      // Cek apakah layanan GPS menyala
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'GPS Mati', 
          'Silakan nyalakan layanan lokasi / GPS di HP Anda.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Cek izin akses
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            'Izin Ditolak', 
            'Aplikasi membutuhkan izin lokasi untuk menampilkan peta.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Izin Ditolak Permanen', 
          'Silakan berikan izin melalui Pengaturan HP Anda.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Tarik data lokasi satelit dengan akurasi tinggi
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      
      currentLocation.value = LatLng(position.latitude, position.longitude);
      
    } catch (e) {
      Get.snackbar(
        'Error', 
        'Gagal mendapatkan lokasi: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isGettingLocation.value = false;
    }
  }
}
