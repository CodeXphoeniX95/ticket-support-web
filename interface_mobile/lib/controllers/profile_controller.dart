import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';
import '../data/models/role_model.dart';
import '../data/providers/ticket_provider.dart';

class ProfileController extends GetxController {
  final GetStorage _storage = GetStorage();

  // ══════════════════════════════════════
  // VARIABLES REACTIVES
  // ══════════════════════════════════════

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final TicketProvider _ticketProvider = TicketProvider();

  // ══════════════════════════════════════
  // INITIALISATION
  // ══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    loadUserFromStorage();
    fetchFreshUserFromApi();
  }

  // ══════════════════════════════════════
  // METHODES
  // ══════════════════════════════════════

  Future<void> fetchFreshUserFromApi() async {
    try {
      final freshUser = await _ticketProvider.getMe();
      if (freshUser != null) {
        currentUser.value = freshUser;
        _storage.write('user_name', freshUser.nom);
        _storage.write('user_email', freshUser.email);
        _storage.write('user_id', freshUser.id);
        if (freshUser.role?.libelle != null) {
          _storage.write(AppConstants.keyRole, freshUser.role!.libelle.toLowerCase());
        }
      }
    } catch (_) {}
  }

  // Charger l'utilisateur depuis le stockage local
  void loadUserFromStorage() {
    try {
      final Map? userData = _storage.read<Map>(AppConstants.keyUser);
      if (userData != null) {
        currentUser.value = UserModel.fromJson(
          Map<String, dynamic>.from(userData),
        );
      } else {
        final String storedName = _storage.read<String>('user_name') ?? _storage.read<String>('name') ?? '';
        final String storedEmail = _storage.read<String>('user_email') ?? _storage.read<String>('email') ?? '';
        final String storedRole = _storage.read<String>(AppConstants.keyRole) ?? '';
        final int storedId = _storage.read<int>('user_id') ?? 0;

        if (storedName.isNotEmpty || storedEmail.isNotEmpty) {
          currentUser.value = UserModel(
            id: storedId,
            nom: storedName.isNotEmpty ? storedName : 'Utilisateur',
            email: storedEmail,
            statut: true,
            organisationId: 1,
            role: RoleModel(id: 0, libelle: storedRole),
          );
        }
      }
    } catch (e) {
      errorMessage.value = 'Impossible de charger le profil';
    }
  }

  // Getters pratiques
  String get userName {
    final name = currentUser.value?.nom;
    if (name != null && name.trim().isNotEmpty) return name;
    final fallback = _storage.read<String>('user_name') ?? _storage.read<String>('name');
    return (fallback != null && fallback.trim().isNotEmpty) ? fallback : 'Utilisateur';
  }

  String get userEmail {
    final email = currentUser.value?.email;
    if (email != null && email.trim().isNotEmpty) return email;
    return _storage.read<String>('user_email') ?? _storage.read<String>('email') ?? '';
  }

  String get userRole {
    final role = currentUser.value?.role?.libelle ?? _storage.read<String>(AppConstants.keyRole) ?? '';
    final lowerRole = role.toLowerCase();
    switch (lowerRole) {
      case 'admin':
      case 'administrator':
        return 'Administrateur (Gestion Globale & Utilisateurs)';
      case 'service_exploitation':
      case 'exploitation':
      case 'gestionnaire':
      case 'gestionnaire_ticket':
        return 'Gestionnaire de Tickets (Exploitation)';
      case 'developpeur':
      case 'developer':
      case 'dev':
        return 'Développeur (Intervenant)';
      case 'client':
      case 'sfd':
      case 'client_sfd':
        return 'Client SFD';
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