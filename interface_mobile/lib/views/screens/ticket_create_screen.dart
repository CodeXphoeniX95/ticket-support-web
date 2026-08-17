import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../controllers/ticket_controller.dart';

class TicketCreateScreen extends StatelessWidget {
  const TicketCreateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TicketController controller = Get.find<TicketController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: const Text(
          'Nouvelle demande',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Titre de la demande',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.titleController,
              decoration: const InputDecoration(
                hintText: 'Ex: Problème de connexion...',
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Projet de l\'abonnement concerné :',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Obx(() {
              final projects = controller.openProjectProjects;
              final List<DropdownMenuItem<int>> dropdownItems = [];

              for (final p in projects) {
                final pId = p['id'] is int ? p['id'] as int : int.tryParse(p['id']?.toString() ?? '');
                if (pId != null && !dropdownItems.any((item) => item.value == pId)) {
                  dropdownItems.add(
                    DropdownMenuItem<int>(
                      value: pId,
                      child: Text(p['name']?.toString() ?? 'Projet $pId'),
                    ),
                  );
                }
              }

              final safeVal = dropdownItems.any((i) => i.value == controller.selectedProjectIdForCreate.value)
                  ? controller.selectedProjectIdForCreate.value
                  : (dropdownItems.isNotEmpty ? dropdownItems.first.value : null);

              return DropdownButtonFormField<int>(
                isExpanded: true,
                initialValue: safeVal,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  hintText: 'Sélectionner votre projet',
                ),
                items: dropdownItems,
                onChanged: (val) {
                  controller.selectedProjectIdForCreate.value = val;
                },
              );
            }),
            const SizedBox(height: 16),

            Text(
              'Description détaillée',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Décrivez votre demande en détail...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            // Message d'erreur
            Obx(() => controller.errorMessage.value.isNotEmpty
                ? Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.error.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      controller.errorMessage.value,
                      style: TextStyle(color: AppTheme.error),
                    ),
                  )
                : const SizedBox.shrink()),

            const SizedBox(height: 24),

            // Bouton Créer
            Obx(() => SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => controller.createTicket(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Créer la demande',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}