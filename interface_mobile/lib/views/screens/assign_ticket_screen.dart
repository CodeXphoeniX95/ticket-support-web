import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../controllers/ticket_controller.dart';
import '../../data/models/user_model.dart';

class AssignTicketScreen extends StatelessWidget {
  const AssignTicketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TicketController controller = Get.find<TicketController>();
    final ticket = controller.selectedTicket.value;

    if (ticket == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.primary,
          elevation: 0,
          title: const Text(
            'Assigner un ticket',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
        ),
        body: const Center(child: Text('Ticket introuvable')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: const Text(
          'Assigner un ticket',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoadingUsers.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 64, color: AppTheme.textSecondary),
                const SizedBox(height: 16),
                Text(
                  'Aucun utilisateur disponible',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.loadUsers,
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ticket info
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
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
                    'Ticket à assigner',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ticket.titre,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${ticket.id} - ${ticket.reference}',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),

            // Liste des utilisateurs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Sélectionner un utilisateur',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 8),

            Builder(
              builder: (context) {
                final assignableUsers = controller.users.where((u) {
                  final role = (u.role?.libelle ?? '').toLowerCase();
                  return role != 'client';
                }).toList();

                if (assignableUsers.isEmpty) {
                  return Center(
                    child: Text(
                      'Aucun intervenant (développeur ou exploitation) disponible',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  );
                }

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: assignableUsers.length,
                    itemBuilder: (context, index) {
                      final user = assignableUsers[index];
                      final isSelected = ticket.assigneAId == user.id;

                      return _buildUserCard(context, user, isSelected, controller);
                    },
                  ),
                );
              },
            ),
          ],
        );
      }),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user, bool isSelected, TicketController controller) {
    final roleLibelle = user.role?.libelle ?? 'Intervenant';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primary : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSelected ? AppTheme.primary : Colors.grey.shade200,
          child: Text(
            user.nom.isNotEmpty ? user.nom[0].toUpperCase() : '?',
            style: TextStyle(
              color: isSelected ? Colors.white : AppTheme.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user.nom,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
          ),
        ),
        subtitle: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(
              user.email,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                roleLibelle,
                style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        trailing: isSelected
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Assigné',
                  style: TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : const SizedBox.shrink(),
        onTap: () {
          _showAssignConfirmDialog(context, user, controller);
        },
      ),
    );
  }

  void _showAssignConfirmDialog(BuildContext context, UserModel user, TicketController controller) {
    final ticket = controller.selectedTicket.value;
    if (ticket == null) return;

    int? selectedProjectId;
    if (controller.openProjectProjects.isNotEmpty) {
      selectedProjectId = controller.openProjectProjects.first['id'] as int?;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Confirmer l\'assignation'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Assigner le ticket à :'),
                const SizedBox(height: 4),
                Text(
                  user.nom,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Ticket : ${ticket.titre}',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                if (controller.openProjectProjects.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Projet OpenProject (Optionnel) :',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Builder(
                    builder: (context) {
                      final projects = controller.openProjectProjects;
                      final List<DropdownMenuItem<int?>> dropdownItems = [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Aucun projet (Optionnel)', style: TextStyle(color: Colors.grey)),
                        ),
                      ];

                      for (final p in projects) {
                        final pId = p['id'] is int ? p['id'] as int : int.tryParse(p['id']?.toString() ?? '');
                        if (pId != null && !dropdownItems.any((item) => item.value == pId)) {
                          dropdownItems.add(
                            DropdownMenuItem<int?>(
                              value: pId,
                              child: Text(p['name']?.toString() ?? 'Projet $pId'),
                            ),
                          );
                        }
                      }

                      final bool hasMatchingValue = dropdownItems.any((item) => item.value == selectedProjectId);
                      final int? safeValue = hasMatchingValue ? selectedProjectId : null;

                      return DropdownButton<int?>(
                        isExpanded: true,
                        value: safeValue,
                        hint: const Text('Aucun projet (Optionnel)'),
                        items: dropdownItems,
                        onChanged: (value) {
                          setState(() {
                            selectedProjectId = value;
                          });
                        },
                      );
                    },
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  controller.assignTicket(ticket.id, user.id, projectId: selectedProjectId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                ),
                child: const Text('Assigner'),
              ),
            ],
          );
        },
      ),
    );
  }
}