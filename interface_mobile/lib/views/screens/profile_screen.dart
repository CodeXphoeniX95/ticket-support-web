import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.find<ProfileController>();
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: const Text(
          'Mon Profil',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header avec avatar ──
            _buildHeader(controller),

            const SizedBox(height: 24),

            // ── Infos du user ──
            _buildInfoSection(controller),

            const SizedBox(height: 24),

            // ── Bouton déconnexion ──
            _buildLogoutButton(authController),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

 
  // HEADER AVEC AVATAR
 
  Widget _buildHeader(ProfileController controller) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.only(
        top: 16,
        bottom: 32,
        left: 24,
        right: 24,
      ),
      child: Column(
        children: [
          // Avatar
          Obx(() => Stack(
            alignment: Alignment.bottomRight,
            children: [
              // Cercle avec initiales
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    controller.userInitials,
                    style: TextStyle(
                      color: controller.avatarColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              // Bouton caméra (placeholder pour l'instant)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primary,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: 16,
                  color: AppTheme.primary,
                ),
              ),
            ],
          )),

          const SizedBox(height: 16),

          // Nom
          Obx(() => Text(
            controller.userName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          )),

          const SizedBox(height: 4),

          // Rôle
          Obx(() => Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              controller.userRole,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          )),
        ],
      ),
    );
  }

 
  // SECTION INFOS
 
  Widget _buildInfoSection(ProfileController controller) {
    return Obx(() => Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations personnelles',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // Nom
          _buildInfoTile(
            icon: Icons.person_outline,
            label: 'Nom',
            value: controller.userName,
          ),
          const Divider(height: 24),

          // Email
          _buildInfoTile(
            icon: Icons.email_outlined,
            label: 'Email',
            value: controller.userEmail,
          ),
          const Divider(height: 24),

          // Rôle
          _buildInfoTile(
            icon: Icons.badge_outlined,
            label: 'Rôle',
            value: controller.userRole,
          ),

          // Organisation (si disponible)
          if (controller.currentUser.value?.organisationId != null) ...[
            const Divider(height: 24),
            _buildInfoTile(
              icon: Icons.business_outlined,
              label: 'Organisation',
              value:
                  'Organisation #${controller.currentUser.value!.organisationId}',
            ),
          ],
        ],
      ),
    ));
  }

 
  // ITEM INFO
 
  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

 
  // BOUTON DECONNEXION
 
  Widget _buildLogoutButton(AuthController authController) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          Get.dialog(
            AlertDialog(
              title: const Text('Déconnexion'),
              content:
                  const Text('Voulez-vous vraiment vous déconnecter ?'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Annuler',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Get.back();
                    authController.logout();
                  },
                  child: Text(
                    'Déconnecter',
                    style: TextStyle(color: AppTheme.error),
                  ),
                ),
              ],
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.error.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.error.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout, color: AppTheme.error, size: 20),
              const SizedBox(width: 8),
              Text(
                'Se déconnecter',
                style: TextStyle(
                  color: AppTheme.error,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}