import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageController extends GetxController {
  final box = GetStorage();

  Future<void> saveLogin(String token, String email, String password) async {
    await box.write("token", token);
    await box.write("email", email);
    await box.write("password", password);
  }

  Future<void> saveBiometric() async {
    await box.write("biometric", true);
  }

  bool? getBiometric() {
    return box.read("biometric");
  }

  String? getToken() {
    return box.read("token");
  }

  String? getEmail() {
    return box.read("email");
  }

  String? getPassword() {
    return box.read("password");
  }

  Future<void> deleteToken() async {
    await box.remove("token");
    await box.remove("email");
    await box.remove("password");
  }

  Future<void> deleteBiometric() async {
    await box.remove("biometric");
  }
}
