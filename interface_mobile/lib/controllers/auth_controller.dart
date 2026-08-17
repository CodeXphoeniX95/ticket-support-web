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

      _storage.write(AppConstants.keyUser, userData);
      _storage.write('user_name', user.nom);
      _storage.write('user_email', user.email);
      _storage.write('user_id', user.id);

      final roleName = (user.role?.libelle ?? 'developpeur').toLowerCase();
      _storage.write(AppConstants.keyRole, roleName);

      print('✅ Rôle détecté : $roleName');

      // Redirection selon le rôle exact backend (admin, gestionnaire, exploitation, developpeur, client)
      if (roleName == 'admin') {
        Get.offAllNamed(AppConstants.routeAdminDashboard);
      } else if (roleName == 'exploitation' || roleName == 'gestionnaire') {
        Get.offAllNamed(AppConstants.routeDashboardExploitation);
      } else {
        Get.offAllNamed(AppConstants.routeDashboardDeveloppeur);
      }
    } catch (e) {
      final errStr = e.toString().replaceAll('Exception: ', '').trim();
      if (errStr.contains('<br') || errStr.contains('FormatException') || errStr.contains('Unexpected character')) {
        errorMessage.value = 'Le serveur a rencontré un problème ou a renvoyé une réponse invalide. Veuillez réessayer.';
      } else {
        errorMessage.value = errStr;
      }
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