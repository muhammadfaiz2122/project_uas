import 'package:get/get.dart';

class C_AuthController extends GetxController {
  final userEmail = 'johndoe@gmail.com'.obs;

  String get userName {
    if (userEmail.value.isEmpty) return 'Guest';
    if (!userEmail.value.contains('@')) return userEmail.value;
    return userEmail.value.split('@')[0];
  }

  void Fung_login(String email) {
    userEmail.value = email;
  }
}
