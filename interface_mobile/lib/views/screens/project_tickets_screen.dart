import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/ticket_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ticket_model.dart';
import 'ticket_detail_screen.dart';

class ProjectTicketsScreen extends StatefulWidget {
  final Map<String, dynamic> project;

  const ProjectTicketsScreen({super.key, required this.project});

  @override
  State<ProjectTicketsScreen> createState() => _ProjectTicketsScreenState();
}

class _ProjectTicketsScreenState extends State<ProjectTicketsScreen> {
  final TicketController controller = Get.find<TicketController>();

  @override
  void initState() {
    super.initState();
    final projectId = widget.project['id'] as int;
    controller.getTicketsForProject(projectId);
  }

  @override
  Widget build(BuildContext context) {
    final projectId = widget.project['id'] as int;
    final projectName = widget.project['name']?.toString() ?? 'Projet $projectId';
    final projectDesc = widget.project['description']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          projectName,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
            onPressed: () => controller.getTicketsForProject(projectId),
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header Informations du Projet
          Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ID : $projectId',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (projectDesc.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    projectDesc,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Liste des tickets du projet
          Expanded(
            child: Obx(() {
              if (controller.isLoadingProjectTickets.value) {
                return Center(
                  child: CircularProgressIndicator(color: AppTheme.primary),
                );
              }

              final tickets = controller.projectTickets;

              if (tickets.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.confirmation_number_outlined, size: 48, color: AppTheme.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        'Aucun ticket dans ce projet',
                        style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  return _buildTicketCard(ticket);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(TicketModel ticket) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          await controller.selectTicket(ticket.id, fallbackTicket: ticket);
          Get.to(() => const TicketDetailScreen());
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre et badges
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      ticket.titre,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusChip(ticket.statut),
                ],
              ),
              const SizedBox(height: 6),
              // Référence & Assigné
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ticket.reference.isNotEmpty ? ticket.reference : 'Ticket ${ticket.id}',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    ticket.assigneeName != null
                        ? 'Assigné : ${ticket.assigneeName}'
                        : 'Non assigné',
                    style: TextStyle(
                      color: ticket.assigneeName != null ? AppTheme.textPrimary : Colors.orange.shade800,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'soumis':
      case 'new':
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade700;
        label = 'Nouveau';
        break;
      case 'en_cours':
      case 'in_progress':
        bg = Colors.amber.shade50;
        fg = Colors.amber.shade800;
        label = 'En cours';
        break;
      case 'resolu':
      case 'done':
        bg = Colors.green.shade50;
        fg = Colors.green.shade700;
        label = 'Terminé';
        break;
      case 'termine':
      case 'closed':
        bg = Colors.purple.shade50;
        fg = Colors.purple.shade700;
        label = 'Clôturé';
        break;
      case 'rejete':
        bg = Colors.red.shade50;
        fg = Colors.red.shade700;
        label = 'Rejeté';
        break;
      default:
        bg = Colors.grey.shade100;
        fg = Colors.grey.shade700;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
