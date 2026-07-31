import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';

class ProfileController extends GetxController {
  final GetStorage _storage = GetStorage();

  // ══════════════════════════════════════
  // VARIABLES REACTIVES
  // ══════════════════════════════════════

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // ══════════════════════════════════════
  // INITIALISATION
  // ══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    loadUserFromStorage();
  }

  // ══════════════════════════════════════
  // METHODES
  // ══════════════════════════════════════

  // Charger l'utilisateur depuis le stockage local
  void loadUserFromStorage() {
    try {
      final Map? userData = _storage.read<Map>(AppConstants.keyUser);
      if (userData != null) {
        currentUser.value = UserModel.fromJson(
          Map<String, dynamic>.from(userData),
        );
      }
    } catch (e) {
      errorMessage.value = 'Impossible de charger le profil';
    }
  }

  // Getters pratiques
  String get userName => currentUser.value?.nom ?? 'Utilisateur';
  String get userEmail => currentUser.value?.email ?? '';
  String get userRole {
    final role = currentUser.value?.role?.libelle ?? _storage.read<String>(AppConstants.keyRole) ?? '';
    switch (role.toLowerCase()) {
      case 'service_exploitation':
      case 'exploitation':
        return 'Service d\'Exploitation';
      case 'developpeur':
      case 'developer':
        return 'Développeur';
      default:
        return role.isNotEmpty ? role : 'Utilisateur';
    }
  }

  // Initiales pour l'avatar (si pas de photo)
  String get userInitials {
    final name = userName;
    if (name.isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  // Couleur de l'avatar selon le rôle
  Color get avatarColor => const Color(0xFF1565C0);

  // Mettre à jour le profil utilisateur
  Future<void> updateProfile({required String nom, required String email}) async {
    isLoading.value = true;
    try {
      final Map? userData = _storage.read<Map>(AppConstants.keyUser);
      final Map<String, dynamic> updatedMap = userData != null 
          ? Map<String, dynamic>.from(userData) 
          : {};

      updatedMap['name'] = nom;
      updatedMap['nom'] = nom;
      updatedMap['email'] = email;

      await _storage.write(AppConstants.keyUser, updatedMap);
      currentUser.value = UserModel.fromJson(updatedMap);

      Get.snackbar(
        'Succès',
        'Votre profil a été mis à jour avec succès',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Erreur',
        'Échec de la mise à jour du profil',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}