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
              // ── Infos principales ──
              _buildInfoCard(ticket, controller),
              const SizedBox(height: 16),

              // ── Actions (selon le rôle) ──
              _buildActions(ticket, controller),
              const SizedBox(height: 16),

              // ── Commentaires ──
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
            ? 'Ticket #${controller.selectedTicket.value!.id}'
            : 'Détail ticket',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      )),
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
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre
          Text(
            ticket.titre,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),

          // Statut + Priorité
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

          // Infos détaillées
          _buildInfoRow(Icons.category_outlined, 'Catégorie',
              ticket.category?.libelle ?? 'Non définie'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.person_outline, 'Assigné à',
              ticket.assigneAId != null
                  ? 'Utilisateur #${ticket.assigneAId}'
                  : 'Non assigné'),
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

          // Description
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
  // ACTIONS SELON LE RÔLE
  // ══════════════════════════════════════
  Widget _buildActions(TicketModel ticket, TicketController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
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
            'Actions',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),

          // Service de Exploitation : assigner + changer statut
          if (controller.isServiceExploitation) ...[
            if (ticket.assigneAId == null)
              _buildActionButton(
                label: 'Assigner ce ticket',
                icon: Icons.person_add_outlined,
                color: AppTheme.primary,
                onTap: () => Get.toNamed('/assign-ticket'),
              ),
            const SizedBox(height: 8),
            _buildStatusDropdown(ticket, controller),
          ],

          // Développeur : changer statut si assigné à lui
          if (controller.isDeveloppeur) ...[
            if (ticket.assigneAId != null)
              _buildStatusDropdown(ticket, controller)
            else
              Text(
                'Ce ticket ne vous est pas assigné',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // DROPDOWN STATUT
  // ══════════════════════════════════════
  Widget _buildStatusDropdown(TicketModel ticket, TicketController controller) {
    final List<Map<String, String>> statuts = [
      {'label': 'Nouveau', 'value': 'new'},
      {'label': 'En cours', 'value': 'in_progress'},
      {'label': 'Terminé', 'value': 'done'},
      {'label': 'Suspendu', 'value': 'hold'},
      {'label': 'Rejeté', 'value': 'rejected'},
      {'label': 'Clôturé', 'value': 'closed'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Changer le statut',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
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
              value: ticket.statut,
              isExpanded: true,
              items: statuts.map((s) {
                return DropdownMenuItem(
                  value: s['value'],
                  child: Text(s['label']!),
                );
              }).toList(),
              onChanged: (newStatus) {
                if (newStatus != null && newStatus != ticket.statut) {
                  controller.updateStatus(ticket.id, newStatus);
                }
              },
            ),
          ),
        ),
      ],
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
            'Commentaires',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),

          // Liste des commentaires
          Obx(() {
            if (controller.isLoadingComments.value) {
              return Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            if (controller.comments.isEmpty) {
              return Text(
                'Aucun commentaire pour l\'instant',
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

          // Champ nouveau commentaire
          _buildAddComment(controller),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // ITEM COMMENTAIRE
  // ══════════════════════════════════════
  Widget _buildCommentItem(TicketCommentModel comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: comment.visibleClient
            ? Colors.blue.shade50
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: comment.visibleClient
              ? Colors.blue.shade200
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête : auteur + date + badge visible client
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Utilisateur #${comment.authorId}',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  if (comment.visibleClient)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Visible client',
                        style: TextStyle(
                          color: Colors.blue,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(comment.createdAt),
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Contenu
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

  // ══════════════════════════════════════
  // AJOUTER UN COMMENTAIRE
  // ══════════════════════════════════════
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

        // Champ texte
        TextField(
          controller: controller.commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Écrire un commentaire...',
            hintStyle: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 8),

        // Options + Bouton envoyer
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Visible client (service exploitation uniquement)
            if (controller.isServiceExploitation)
              Obx(() => Row(
                children: [
                  Checkbox(
                    value: false,
                    activeColor: AppTheme.primary,
                    onChanged: (val) {},
                  ),
                  Text(
                    'Visible par le client',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              )),

            // Bouton envoyer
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
                    horizontal: 16, vertical: 10),
              ),
            )),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  // WIDGETS UTILITAIRES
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
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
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

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════
  // HELPERS STATUT / PRIORITÉ
  // ══════════════════════════════════════
  String _getStatusLabel(String statut) {
    const map = {
      'new': 'Nouveau',
      'in_progress': 'En cours',
      'done': 'Terminé',
      'closed': 'Clôturé',
      'rejected': 'Rejeté',
      'hold': 'Suspendu',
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
    };
    return map[statut] ?? Colors.grey;
  }

  String _getPriorityLabel(String priorite) {
    const map = {
      'urgent': '🔴 Urgent',
      'high': '🟠 Haute',
      'normal': '🟡 Normale',
      'low': '🟢 Basse',
    };
    return map[priorite] ?? priorite;
  }

  Color _getPriorityColor(String priorite) {
    const map = {
      'urgent': Colors.red,
      'high': Colors.orange,
      'normal': Colors.amber,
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