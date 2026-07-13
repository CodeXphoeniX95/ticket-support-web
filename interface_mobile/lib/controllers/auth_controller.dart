import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';
import '../data/providers/auth_provider.dart';
import 'package:flutter/material.dart';

class AuthController extends GetxController {
  final AuthProvider _authProvider = AuthProvider();
  final GetStorage _storage = GetStorage();

  // Variables réactives
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isPasswordVisible = false.obs;

  // Controllers des champs
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Toggle visibilité mot de passe
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    final String email = emailController.text.trim();
    final String password = passwordController.text.trim();

    // Validation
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
      final UserModel user = await _authProvider.login(email, password);

      // Sauvegarde locale
      _storage.write(AppConstants.keyUser, user.toJson());
      _storage.write(AppConstants.keyRole, user.role?.libelle);

      // Redirection selon le rôle
      if (user.role?.libelle == 'service_exploitation') {
        Get.offAllNamed(AppConstants.routeDashboardExploitation);
      } else if (user.role?.libelle == 'developpeur') {
        Get.offAllNamed(AppConstants.routeDashboardDeveloppeur);
      } else {
        errorMessage.value = 'Rôle non reconnu';
      }
    } catch (e) {
      errorMessage.value = 'Identifiants incorrects';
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

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}