import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/ticket_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ticket_model.dart';
import '../../data/models/ticket_comment_model.dart';

class TicketDetailScreen extends StatefulWidget {
  const TicketDetailScreen({super.key});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketController controller = Get.find<TicketController>();

  bool _isDescriptionExpanded = false;
  bool _showAllComments = false;
  final Set<int> _expandedCommentIds = {};

  @override
  Widget build(BuildContext context) {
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

        final bool isRejected = ticket.statut == 'rejete' || ticket.statut == 'rejected';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isRejected && controller.isClient) ...[
                _buildRejectionBanner(ticket, controller, context),
                const SizedBox(height: 16),
              ],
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
  // BANNIÈRE DE REJET & BOUTON D'ÉDITION POUR LE CLIENT
  // ══════════════════════════════════════
  Widget _buildRejectionBanner(TicketModel ticket, TicketController controller, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade300, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cancel, color: Colors.red.shade700, size: 22),
              const SizedBox(width: 8),
              Text(
                'Demande Rejetée',
                style: TextStyle(
                  color: Colors.red.shade900,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Ce ticket a été rejeté par l\'équipe support. Vous pouvez consulter les commentaires ci-dessous pour connaître le motif, puis le soumettre à nouveau après correction.',
            style: TextStyle(color: Colors.red.shade900, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _promptResubmitTicket(context, ticket, controller),
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: const Text(
                'Éditer et soumettre à nouveau',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _promptResubmitTicket(BuildContext context, TicketModel ticket, TicketController controller) {
    final titleCtrl = TextEditingController(text: ticket.titre);
    final descCtrl = TextEditingController(text: ticket.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Corriger et Soumettre à Nouveau'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sujet du ticket :', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const Text('Description mise à jour :', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await controller.updateStatus(ticket.id, 'soumis');
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Soumettre à nouveau', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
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
          onPressed: () => controller.refreshTickets(),
          tooltip: 'Actualiser',
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  // CARTE INFOS PRINCIPALES (Avec Description Troncée)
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
          Text(
            ticket.titre,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildBadge(
                label: ticket.statutLabel,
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
          _buildInfoRow(Icons.person_outline, 'Client', ticket.authorName ?? 'Non précisé'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.category_outlined, 'Catégorie', ticket.categoryName ?? ticket.category?.libelle ?? 'Non définie'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.engineering_outlined, 'Assigné à', ticket.assigneeName ?? 'Non assigné'),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today_outlined, 'Créé le', _formatDate(ticket.createdAt)),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.update_outlined, 'Mis à jour le', _formatDate(ticket.updatedAt)),
          if (ticket.closedAt != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(Icons.check_circle_outline, 'Clôturé le', _formatDate(ticket.closedAt!)),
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
          _buildDescriptionWidget(ticket.description),
        ],
      ),
    );
  }

  Widget _buildDescriptionWidget(String description) {
    final bool isLong = description.length > 180;
    final String displayText = (_isDescriptionExpanded || !isLong)
        ? description
        : '${description.substring(0, 180)}...';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayText,
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        if (isLong)
          InkWell(
            onTap: () {
              setState(() {
                _isDescriptionExpanded = !_isDescriptionExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _isDescriptionExpanded ? 'Voir moins ▲' : 'Voir plus ▼',
                style: TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ══════════════════════════════════════
  // SECTION ACTIONS (Tous les statuts visibles dans le dropdown)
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
            if (!isClosed) ...[
              const SizedBox(height: 14),
              _buildStatusDropdown(ticket, controller, context),
            ],
          ],

          if (controller.isDeveloppeur && !isClosed) ...[
            if (ticket.assigneAId == controller.currentUserId)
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

  void _showProcessTicketDialog(BuildContext context, TicketModel ticket, TicketController controller) {
    int? selectedAssigneeId = ticket.assigneAId;
    int? selectedProjectId = ticket.openProjectId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Traiter et Assigner le Ticket'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Intervenant (Obligatoire) :',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  FutureBuilder<List<dynamic>>(
                    future: controller.loadAssignableUsers(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final users = snapshot.data ?? [];
                      return DropdownButtonFormField<int>(
                        isExpanded: true,
                        initialValue: selectedAssigneeId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        hint: const Text('Sélectionner un intervenant'),
                        items: users.map((u) {
                          return DropdownMenuItem<int>(
                            value: u.id,
                            child: Text('${u.nom} (${u.role?.libelle ?? "User"})'),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedAssigneeId = val;
                          });
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Projet OpenProject (Optionnel) :',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Obx(() {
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

                    return DropdownButtonFormField<int?>(
                      isExpanded: true,
                      initialValue: safeValue,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      hint: const Text('Aucun projet (Optionnel)'),
                      items: dropdownItems,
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

                  Navigator.pop(context);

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
                  'Confirmer',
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
  // DROPDOWN CHANGEMENT DE STATUT (Affiche TOUS les statuts)
  // ══════════════════════════════════════
  Widget _buildStatusDropdown(TicketModel ticket, TicketController controller, BuildContext context) {
    final bool isDev = controller.isDeveloppeur;
    final bool isAssignedDev = (isDev || controller.isServiceExploitation) && (ticket.assigneAId == controller.currentUserId);
    final bool isGestionnaireOrAdmin = controller.canValidateResolution;

    final String rawStatut = ticket.statut.toLowerCase();

    final bool isNouveau = rawStatut == 'soumis' || rawStatut == 'new';
    final bool isEnCours = rawStatut == 'en_cours' || rawStatut == 'in_progress';
    final bool isResolu = rawStatut == 'resolu' || rawStatut == 'done' || rawStatut == 'resolved';
    final bool isReouvert = rawStatut == 'reouvert' || rawStatut == 'reopened';
    final bool isClosed = rawStatut == 'termine' || rawStatut == 'closed';
    final bool isRejected = rawStatut == 'rejete' || rawStatut == 'rejected';

    // Construction dynamique des transitions autorisées selon les règles métier
    final List<Map<String, String>> statuts = [];

    // 1. NOUVEAU -> En cours, Rejeté
    if (isNouveau) {
      statuts.add({'label': 'Nouveau', 'value': 'soumis'});
      statuts.add({'label': 'En cours', 'value': 'en_cours'});
      if (isGestionnaireOrAdmin) {
        statuts.add({'label': 'Rejeté', 'value': 'rejete'});
      }
    }

    // 2. EN COURS -> Terminé (Résolu par dev)
    else if (isEnCours) {
      statuts.add({'label': 'En cours', 'value': 'en_cours'});
      if (isAssignedDev || isGestionnaireOrAdmin) {
        statuts.add({'label': 'Terminé', 'value': 'resolu'});
      }
    }

    // 3. TERMINÉ (Résolu) -> Clôturé, En cours (Retour)
    else if (isResolu) {
      statuts.add({'label': 'Terminé', 'value': 'resolu'});
      if (isGestionnaireOrAdmin) {
        statuts.add({'label': 'Clôturé', 'value': 'termine'});
        statuts.add({'label': 'En cours', 'value': 'en_cours'});
      }
    }

    // 4. RÉOUVERT -> En cours, Terminé, Clôturé
    else if (isReouvert) {
      statuts.add({'label': 'Réouvert', 'value': 'reouvert'});
      statuts.add({'label': 'En cours', 'value': 'en_cours'});
      if (isAssignedDev || isGestionnaireOrAdmin) {
        statuts.add({'label': 'Terminé', 'value': 'resolu'});
      }
      if (isGestionnaireOrAdmin) {
        statuts.add({'label': 'Clôturé', 'value': 'termine'});
      }
    }

    // 5. CLÔTURÉ OU REJETÉ (États finaux)
    else if (isClosed || isRejected) {
      if (isClosed) statuts.add({'label': 'Clôturé', 'value': 'termine'});
      if (isRejected) statuts.add({'label': 'Rejeté', 'value': 'rejete'});
    }

    // Fallback par défaut si statut non reconnu
    if (statuts.isEmpty) {
      statuts.add({'label': 'Nouveau', 'value': 'soumis'});
      statuts.add({'label': 'En cours', 'value': 'en_cours'});
    }

    String currentVal = ticket.statut;
    if (!statuts.any((s) => s['value'] == currentVal)) {
      if (currentVal == 'new') {
        currentVal = 'soumis';
      } else if (currentVal == 'in_progress') {
        currentVal = 'en_cours';
      } else if (currentVal == 'done' || currentVal == 'resolved') {
        currentVal = 'resolu';
      } else if (currentVal == 'closed') {
        currentVal = 'termine';
      } else if (currentVal == 'rejected') {
        currentVal = 'rejete';
      } else if (currentVal == 'reopened') {
        currentVal = 'reouvert';
      } else {
        currentVal = statuts.first['value']!;
      }
    }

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
              value: currentVal,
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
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
                  'Le motif de rejet est obligatoire',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              Navigator.pop(context);
              controller.updateStatus(ticket.id, 'rejete', reason: reason);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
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
  // SECTION COMMENTAIRES (Max 5 récents + Expansion)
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Commentaires',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Obx(() {
                final total = controller.comments.length;
                return total > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$total',
                          style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              }),
            ],
          ),
          const SizedBox(height: 12),

          Obx(() {
            if (controller.isLoadingComments.value) {
              return Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              );
            }

            final commentsList = controller.comments;

            if (commentsList.isEmpty) {
              return Text(
                'Aucun commentaire pour le moment.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              );
            }

            final visibleComments = _showAllComments
                ? commentsList
                : commentsList.take(5).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...visibleComments.map((comment) => _buildCommentItem(comment)),
                if (commentsList.length > 5) ...[
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _showAllComments = !_showAllComments;
                        });
                      },
                      icon: Icon(
                        _showAllComments ? Icons.expand_less : Icons.expand_more,
                        color: AppTheme.primary,
                        size: 18,
                      ),
                      label: Text(
                        _showAllComments
                            ? 'Afficher moins'
                            : 'Voir tous les ${commentsList.length} commentaires',
                        style: TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),

          const Divider(height: 24),
          _buildAddComment(controller),
        ],
      ),
    );
  }

  Widget _buildCommentItem(TicketCommentModel comment) {
    final String authorName = (comment.authorName != null && comment.authorName!.isNotEmpty)
        ? comment.authorName!
        : 'Utilisateur ${comment.authorId}';

    final String initial = authorName.substring(0, 1).toUpperCase();
    final bool isLong = comment.contenu.length > 140;
    final bool isExpanded = _expandedCommentIds.contains(comment.id);
    final String commentText = (isExpanded || !isLong)
        ? comment.contenu
        : '${comment.contenu.substring(0, 140)}...';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                    child: Text(
                      initial,
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    authorName,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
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
          const SizedBox(height: 8),
          Text(
            commentText.trim().isNotEmpty ? commentText : '(Message vide)',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (isLong)
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedCommentIds.remove(comment.id);
                    } else {
                      _expandedCommentIds.add(comment.id);
                    }
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    isExpanded ? 'Réduire ▲' : 'Lire la suite ▼',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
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
        Obx(() {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.isSubmitting.value
                  ? null
                  : () {
                      final content = controller.commentController.text.trim();
                      if (content.isNotEmpty) {
                        controller.addComment(ticket.id, content: content);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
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
                      'Envoyer',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBadge({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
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
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'soumis':
      case 'new':
        return Colors.blue;
      case 'en_cours':
      case 'in_progress':
        return Colors.orange;
      case 'resolu':
      case 'done':
      case 'resolved':
        return Colors.purple;
      case 'termine':
      case 'closed':
        return Colors.green;
      case 'rejete':
      case 'rejected':
        return Colors.red;
      case 'reouvert':
      case 'reopened':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }

  String _getPriorityLabel(String priority) {
    switch (priority) {
      case 'basse':
      case 'low':
        return 'Basse';
      case 'normale':
      case 'normal':
        return 'Normale';
      case 'haute':
      case 'high':
        return 'Haute';
      case 'critique':
      case 'urgent':
        return 'Critique';
      default:
        return priority;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'basse':
      case 'low':
        return Colors.green;
      case 'normale':
      case 'normal':
        return Colors.amber;
      case 'haute':
      case 'high':
        return Colors.orange;
      case 'critique':
      case 'urgent':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}