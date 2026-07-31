import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/ticket_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/ticket_comment_model.dart';

class TicketDetailScreen extends StatelessWidget {
  const TicketDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TicketController controller = Get.find<TicketController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(controller),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        final ticket = controller.selectedTicket.value;
        if (ticket == null) {
          return Center(
            child: Text(
              'Ticket introuvable',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard(ticket, controller),
              const SizedBox(height: 16),
              _buildActionsSection(ticket, controller, context),
              const SizedBox(height: 16),
              _buildCommentsSection(controller),
            ],
          ),
        );
      }),
    );
  }

  // ══════════════════════════════════════
  // APP BAR
  // ══════════════════════════════════════
  PreferredSizeWidget _buildAppBar(TicketController controller) {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: Obx(() => Text(
        controller.selectedTicket.value != null
            ? 'Ticket ${controller.selectedTicket.value!.id}'
            : 'Détail ticket',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      )),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () => controller.refresh(),
          tooltip: 'Actualiser',
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  // CARTE INFOS PRINCIPALES
  // ══════════════════════════════════════
  Widget _buildInfoCard(TicketModel ticket, TicketController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ticket.reference.isNotEmpty ? ticket.reference : '${ticket.id}',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              if (ticket.openProjectId != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Text(
                    'OpenProject ${ticket.openProjectId}',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            ticket.titre,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildBadge(
                label: _getStatusLabel(ticket.statut),
                color: _getStatusColor(ticket.statut),
              ),
              const SizedBox(width: 8),
              _buildBadge(
                label: _getPriorityLabel(ticket.priorite),
                color: _getPriorityColor(ticket.priorite),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.person_outline, 'Client',
              ticket.authorName ?? 'Non précisé'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.category_outlined, 'Catégorie',
              ticket.categoryName ?? ticket.category?.libelle ?? 'Non définie'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.engineering_outlined, 'Assigné à',
              ticket.assigneeName ?? 'Non assigné'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today_outlined, 'Créé le',
              _formatDate(ticket.createdAt)),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.update_outlined, 'Mis à jour le',
              _formatDate(ticket.updatedAt)),
          if (ticket.closedAt != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(Icons.check_circle_outline, 'Clôturé le',
                _formatDate(ticket.closedAt!)),
          ],
          const Divider(height: 24),
          Text(
            'Description',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ticket.description,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // SECTION ACTIONS (Bouton Traiter sans icône de paramètre)
  // ══════════════════════════════════════
  Widget _buildActionsSection(TicketModel ticket, TicketController controller, BuildContext context) {
    final bool isClosed = ticket.statut == 'termine' || ticket.statut == 'closed';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Traitement du ticket',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 14),

          // Exploitation / Triage : Bouton principal "Traiter la demande" (Désactivé si clôturé)
          if (controller.isServiceExploitation) ...[
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: isClosed ? null : () => _showProcessTicketDialog(context, ticket, controller),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isClosed ? Colors.grey.shade300 : AppTheme.primary,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  isClosed ? 'Demande clôturée' : 'Traiter la demande',
                  style: TextStyle(
                    color: isClosed ? Colors.grey.shade600 : Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (!isClosed)
              _buildStatusDropdown(ticket, controller, context)
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.purple.shade800, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ce ticket a été clôturé et archivé en lecture seule.',
                        style: TextStyle(color: Colors.purple.shade900, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
          ],

          // Développeur : Changement de statut uniquement si assigné à lui et non clôturé
          if (controller.isDeveloppeur) ...[
            if (isClosed)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.purple.shade800, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ce ticket est clôturé.',
                        style: TextStyle(color: Colors.purple.shade900, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )
            else if (ticket.assigneAId == controller.currentUserId)
              _buildStatusDropdown(ticket, controller, context)
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Vous consultez ce ticket en lecture seule (seul l\'intervenant assigné peut modifier ce ticket).',
                        style: TextStyle(color: Colors.amber.shade900, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // DIALOGUE "TRAITER LA DEMANDE"
  // ══════════════════════════════════════
  void _showProcessTicketDialog(BuildContext context, TicketModel ticket, TicketController controller) async {
    controller.loadUsers();
    controller.loadOpenProjectProjects();

    int? selectedAssigneeId = ticket.assigneAId;
    String selectedPriority = ticket.priorite;
    int? selectedProjectId = ticket.openProjectId;

    final bool isNouveau = ticket.statut == 'soumis' || ticket.statut == 'new';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Traiter et Assigner le Ticket'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Choix de l'Employé (Dev ou Exploitation seulement - pas de clients)
                    const Text(
                      'Assigner à un intervenant :',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final employees = controller.users.where((user) {
                        final r = (user.role?.libelle ?? '').toLowerCase();
                        return r != 'client' && !r.contains('client');
                      }).toList();

                      return DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: selectedAssigneeId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        hint: const Text('Sélectionner un intervenant'),
                        items: employees.map((user) {
                          return DropdownMenuItem<int>(
                            value: user.id,
                            child: Text('${user.nom} (${user.role?.libelle ?? "Employé"})'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedAssigneeId = val;
                          });
                        },
                      );
                    }),

                    const SizedBox(height: 16),

                    // 2. Choix de la Priorité (Optionnel)
                    const Text(
                      'Priorité (Optionnel) :',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedPriority,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'basse', child: Text('Basse')),
                        DropdownMenuItem(value: 'normale', child: Text('Normale')),
                        DropdownMenuItem(value: 'haute', child: Text('Haute')),
                        DropdownMenuItem(value: 'critique', child: Text('Critique')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedPriority = val;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    // 3. Choix du Projet OpenProject (Obligatoire pour passer En Cours / Traiter)
                    const Text(
                      'Projet OpenProject :',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ticket.openProjectId != null
                          ? 'Projet attribué (modifiable en cas d\'erreur)'
                          : (isNouveau ? 'Obligatoire lors du passage En cours' : 'Obligatoire *'),
                      style: TextStyle(
                        fontSize: 11,
                        color: ticket.openProjectId != null ? AppTheme.textSecondary : Colors.orange.shade800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Obx(() {
                      final projects = controller.openProjectProjects;
                      return DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: selectedProjectId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        hint: const Text('Sélectionner un projet OpenProject'),
                        items: [
                          if (isNouveau && ticket.openProjectId == null)
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text('Aucun (pas encore d\'OpenProject)'),
                            ),
                          ...projects.map((p) {
                            return DropdownMenuItem<int>(
                              value: p['id'] as int,
                              child: Text(p['name'] ?? 'Projet ${p['id']}'),
                            );
                          }),
                        ],
                        onChanged: (val) {
                          setState(() {
                            selectedProjectId = val;
                          });
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (selectedAssigneeId == null) {
                    Get.snackbar(
                      'Intervenant requis',
                      'Veuillez sélectionner un intervenant à qui assigner la demande',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  // Projet obligatoire pour passer le ticket en cours / traiter s'il n'est pas déjà défini
                  if (selectedProjectId == null) {
                    Get.snackbar(
                      'Projet OpenProject requis',
                      'Le choix d\'un projet OpenProject est obligatoire pour traiter ce ticket et le passer En cours.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }

                  Navigator.pop(context);

                  // Exécuter l'assignation, changement de statut et synchro OpenProject
                  await controller.assignTicket(
                    ticket.id,
                    selectedAssigneeId!,
                    projectId: selectedProjectId,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                ),
                child: const Text(
                  'Valider',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ══════════════════════════════════════
  // DROPDOWN CHANGEMENT DE STATUT (Sans Réouvert, Confirmation pour Clôturer)
  // ══════════════════════════════════════
  Widget _buildStatusDropdown(TicketModel ticket, TicketController controller, BuildContext context) {
    final bool isNouveau = ticket.statut == 'soumis' || ticket.statut == 'new';
    final bool canClose = controller.isServiceExploitation;

    final List<Map<String, String>> statuts = [
      {'label': 'Nouveau', 'value': 'soumis'},
      {'label': 'En cours', 'value': 'en_cours'},
      {'label': 'Terminé', 'value': 'resolu'},
      if (canClose) {'label': 'Clôturé', 'value': 'termine'},
      if (isNouveau) {'label': 'Rejeté', 'value': 'rejete'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Changer le statut du ticket :',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: statuts.any((s) => s['value'] == ticket.statut) ? ticket.statut : statuts.first['value'],
              isExpanded: true,
              items: statuts.map((s) {
                return DropdownMenuItem(
                  value: s['value'],
                  child: Text(s['label']!),
                );
              }).toList(),
              onChanged: (newStatus) {
                if (newStatus != null && newStatus != ticket.statut) {
                  if (newStatus == 'rejete') {
                    _promptRejectionReason(context, ticket, controller);
                  } else if (newStatus == 'termine') {
                    _promptCloseConfirmation(context, ticket, controller);
                  } else {
                    controller.updateStatus(ticket.id, newStatus);
                  }
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  void _promptCloseConfirmation(BuildContext context, TicketModel ticket, TicketController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clôturer le ticket'),
        content: const Text('Voulez-vous vraiment clôturer ce ticket ? Il s\'agira d\'un archivage définitif.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              controller.updateStatus(ticket.id, 'termine');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
            ),
            child: const Text(
              'Clôturer',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _promptRejectionReason(BuildContext context, TicketModel ticket, TicketController controller) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Motif du rejet (Obligatoire)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Veuillez saisir obligatoirement le motif expliquant le rejet :',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Saisir le motif du rejet...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                Get.snackbar(
                  'Erreur',
                  'Le motif de rejet me me est obligatoire',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              Navigator.pop(context);
              controller.updateStatus(ticket.id, 'rejete', reason: reason);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Confirmer Rejet',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // SECTION COMMENTAIRES
  // ══════════════════════════════════════
  Widget _buildCommentsSection(TicketController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Commentaires',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),

          Obx(() {
            if (controller.isLoadingComments.value) {
              return Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            if (controller.comments.isEmpty) {
              return Text(
                'Aucun commentaire',
                style: TextStyle(color: AppTheme.textSecondary),
              );
            }

            return Column(
              children: controller.comments
                  .map((comment) => _buildCommentItem(comment))
                  .toList(),
            );
          }),

          const Divider(height: 24),
          _buildAddComment(controller),
        ],
      ),
    );
  }

  Widget _buildCommentItem(TicketCommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                comment.authorName ?? 'Utilisateur ${comment.authorId}',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _formatDate(comment.createdAt),
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            comment.contenu,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddComment(TicketController controller) {
    final ticket = controller.selectedTicket.value;
    if (ticket == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ajouter un commentaire',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller.commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Écrire un commentaire...',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Obx(() => ElevatedButton.icon(
              onPressed: controller.isSubmitting.value
                  ? null
                  : () => controller.addComment(ticket.id),
              icon: controller.isSubmitting.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send, size: 16),
              label: const Text('Envoyer'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            )),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  // HELPERS ET BADGES
  // ══════════════════════════════════════
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label : ',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildBadge({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getStatusLabel(String statut) {
    const map = {
      'new': 'Nouveau',
      'in_progress': 'En cours',
      'done': 'Terminé',
      'closed': 'Clôturé',
      'rejected': 'Rejeté',
      'hold': 'Suspendu',
      'soumis': 'Nouveau',
      'en_cours': 'En cours',
      'resolu': 'Terminé',
      'termine': 'Clôturé',
      'reouvert': 'Réouvert',
      'rejete': 'Rejeté',
    };
    return map[statut] ?? statut;
  }

  Color _getStatusColor(String statut) {
    const map = {
      'new': Colors.blue,
      'in_progress': Colors.orange,
      'done': Colors.green,
      'closed': Colors.grey,
      'rejected': Colors.red,
      'hold': Colors.purple,
      'soumis': Colors.blue,
      'en_cours': Colors.orange,
      'resolu': Colors.green,
      'termine': Colors.purple,
      'reouvert': Colors.orange,
      'rejete': Colors.red,
    };
    return map[statut] ?? Colors.grey;
  }

  String _getPriorityLabel(String priorite) {
    const map = {
      'urgent': 'Urgent',
      'critique': 'Critique',
      'haute': 'Haute',
      'high': 'Haute',
      'normale': 'Normale',
      'normal': 'Normale',
      'basse': 'Basse',
      'low': 'Basse',
    };
    return map[priorite] ?? priorite;
  }

  Color _getPriorityColor(String priorite) {
    const map = {
      'urgent': Colors.red,
      'critique': Colors.red,
      'haute': Colors.orange,
      'high': Colors.orange,
      'normale': Colors.amber,
      'normal': Colors.amber,
      'basse': Colors.green,
      'low': Colors.green,
    };
    return map[priorite] ?? Colors.grey;
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}