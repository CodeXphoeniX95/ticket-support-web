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
    final role = _storage.read<String>(AppConstants.keyRole) ?? '';
    switch (role) {
      case 'service_exploitation':
        return 'Service de Exploitation';
      case 'developpeur':
        return 'Développeur';
      default:
        return role;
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
  Color get avatarColor {
    final role = _storage.read<String>(AppConstants.keyRole) ?? '';
    return role == 'service_exploitation'
        ? const Color(0xFF1565C0)   // Bleu pour exploitation
        : const Color(0xFF2E7D32);  // Vert pour développeur
  }
}