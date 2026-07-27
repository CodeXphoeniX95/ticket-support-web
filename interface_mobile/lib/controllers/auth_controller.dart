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

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> login() async {
    final String username = usernameController.text.trim();
    final String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'Veuillez remplir tous les champs';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _authProvider.login(username, password);

      final data = result['user'];
      final credentials = result['credentials'];

      // Construit le UserModel depuis la réponse OpenProject
      final user = UserModel(
        id: int.tryParse(data['id'].toString()) ?? 0, // ← correction
        nom: '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim(),
        email: data['email'] ?? username,
        statut: true,
        organisationId: 1,
      );

      // Sauvegarde dans le storage
      _storage.write(AppConstants.keyUser, user.toJson());
      _storage.write(AppConstants.keyCredentials, credentials);

      // Détermine le rôle depuis les groupes OpenProject
      final groups = data['_links']?['groups'] ?? [];
      String role = 'developpeur'; // rôle par défaut

      // Si l'user est dans un groupe "exploitation" → service_exploitation
      for (final group in groups) {
        final groupTitle = group['title']?.toString().toLowerCase() ?? '';
        if (groupTitle.contains('exploitation')) {
          role = 'service_exploitation';
          break;
        }
      }

      _storage.write(AppConstants.keyRole, role);

      // Redirection selon le rôle
      if (role == 'service_exploitation') {
        Get.offAllNamed(AppConstants.routeDashboardExploitation);
      } else {
        Get.offAllNamed(AppConstants.routeDashboardDeveloppeur);
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    _storage.erase();
    usernameController.clear();
    passwordController.clear();
    Get.offAllNamed(AppConstants.routeLogin);
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}