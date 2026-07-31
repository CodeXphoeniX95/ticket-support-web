import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';
import '../data/providers/auth_provider.dart';

class AuthController extends GetxController {
  final AuthProvider _authProvider = AuthProvider();
  final GetStorage _storage = GetStorage();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isPasswordVisible = false.obs;

  // Controllers (recréés à chaque fois)
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Veuillez remplir tous les champs';
      return;
    }

    if (!GetUtils.isEmail(email)) {
      errorMessage.value = 'Adresse email invalide';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _authProvider.login(email, password);

      // ✅ Sauvegarde du token
      final token = result['token'];
      if (token != null) {
        _storage.write(AppConstants.keyToken, token);
        print('✅ Token sauvegardé : ${token.substring(0, 20)}...');
      }

      final userData = result['user'] ?? result;
      final user = UserModel.fromJson(userData);

      _storage.write(AppConstants.keyUser, user.toJson());
      _storage.write(AppConstants.keyRole, user.role?.libelle ?? 'developpeur');

      print('✅ Rôle détecté : ${user.role?.libelle}');

      // Redirection
      if (user.role?.libelle == 'exploitation') {
        Get.offAllNamed(AppConstants.routeDashboardExploitation);
      } else if (user.role?.libelle == 'developpeur') {
        Get.offAllNamed(AppConstants.routeDashboardDeveloppeur);
      } else {
        errorMessage.value = 'Rôle non reconnu';
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    _storage.erase();
    emailController.clear();
    passwordController.clear();
    Get.offAllNamed(AppConstants.routeLogin);
  }

  // ✅ On ne dispose plus les contrôleurs (GetX s'en charge)
  // @override
  // void onClose() {
  //   emailController.dispose();
  //   passwordController.dispose();
  //   super.onClose();
  // }
}