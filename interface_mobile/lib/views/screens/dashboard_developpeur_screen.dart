import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/ticket_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ticket_model.dart';
import 'profile_screen.dart';

class DashboardDeveloppeurScreen extends StatelessWidget {
  const DashboardDeveloppeurScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TicketController controller = Get.find<TicketController>();
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(authController, controller),
      body: Column(
        children: [
          _buildCompactHeader(controller),
          _buildFilters(controller),
          Expanded(
            child: _buildTicketList(controller),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // APP BAR COMPACTE
  // ============================================================
  PreferredSizeWidget _buildAppBar(AuthController authController, TicketController controller) {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 0,
      toolbarHeight: 46,
      automaticallyImplyLeading: false,
      title: const Text(
        'Espace Développeur',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person, color: Colors.white, size: 20),
          onPressed: () => Get.to(() => const ProfileScreen()),
          tooltip: 'Mon Profil',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),
        IconButton(
          icon: const Icon(Icons.folder_open, color: Colors.white, size: 20),
          onPressed: () => Get.toNamed('/openproject-projects'),
          tooltip: 'Projets OpenProject',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
          onPressed: () => controller.refresh(),
          tooltip: 'Actualiser',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white, size: 20),
          onPressed: () => authController.logout(),
          tooltip: 'Déconnexion',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ============================================================
  // RECHERCHE + SWITCH + KPI REHAUSSÉS & ULTRA-COMPACTS
  // ============================================================
  Widget _buildCompactHeader(TicketController controller) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Column(
        children: [
          // Champ de recherche compact
          SizedBox(
            height: 36,
            child: TextField(
              onChanged: controller.search,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Rechercher un ticket, client, référence...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
                prefixIcon: const Icon(Icons.search, color: Colors.white, size: 18),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 8),
              ),
            ),
          ),
          const SizedBox(height: 4),

          // Ligne compacte : Switch + KPI Pills en ligne
          Obx(() {
            final userId = controller.currentUserId;
            final myTickets = controller.tickets.where((t) => t.assigneAId == userId).toList();
            final enCours = myTickets.where((t) => t.statut == 'en_cours' || t.statut == 'in_progress').length;
            final termine = myTickets.where((t) => t.statut == 'resolu' || t.statut == 'done').length;
            final total = myTickets.length;

            return Row(
              children: [
                // Switch compact "Mes tickets uniquement"
                Expanded(
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          value: controller.showMyTicketsOnly.value,
                          onChanged: (_) => controller.toggleMyTickets(),
                          activeThumbColor: Colors.white,
                          activeTrackColor: Colors.white.withValues(alpha: 0.5),
                          inactiveThumbColor: Colors.white.withValues(alpha: 0.7),
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Mes tickets',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                // Mini-badges KPI
                _buildKpiPill('En cours', enCours, Colors.amber),
                const SizedBox(width: 4),
                _buildKpiPill('Terminé', termine, Colors.greenAccent),
                const SizedBox(width: 4),
                _buildKpiPill('Mes tickets', total, Colors.lightBlue),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildKpiPill(String title, int count, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$title: ',
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.normal),
          ),
          Text(
            '$count',
            style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTRES DE STATUT COMPACTS
  // ============================================================
  Widget _buildFilters(TicketController controller) {
    final List<Map<String, String>> filters = [
      {'label': 'Tous', 'value': 'tous'},
      {'label': 'Nouveau', 'value': 'soumis'},
      {'label': 'En cours', 'value': 'en_cours'},
      {'label': 'Terminé', 'value': 'resolu'},
      {'label': 'Clôturé', 'value': 'termine'},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Obx(
          () => Row(
            children: filters.map((filter) {
              final bool isSelected = controller.selectedFilter.value == filter['value'];
              return GestureDetector(
                onTap: () => controller.setFilter(filter['value']!),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    filter['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 11,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LISTE DES TICKETS (DENSE & DYNAMIQUE)
  // ============================================================
  Widget _buildTicketList(TicketController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        );
      }

      if (controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: AppTheme.error, size: 36),
              const SizedBox(height: 8),
              Text(
                controller.errorMessage.value,
                style: TextStyle(color: AppTheme.error, fontSize: 13),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.refresh,
                style: ElevatedButton.styleFrom(minimumSize: const Size(120, 36)),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        );
      }

      if (controller.filteredTickets.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                color: AppTheme.textSecondary,
                size: 48,
              ),
              const SizedBox(height: 8),
              Text(
                'Aucune demande disponible',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refresh,
        color: AppTheme.primary,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          itemCount: controller.filteredTickets.length,
          itemBuilder: (context, index) {
            final ticket = controller.filteredTickets[index];
            return _buildTicketCard(ticket, controller);
          },
        ),
      );
    });
  }

  // ============================================================
  // CARTE TICKET DÉVELOPPEUR ULTRA-COMPACTE (~68px - Permet d'en afficher >5)
  // ============================================================
  Widget _buildTicketCard(TicketModel ticket, TicketController controller) {
    final int currentUserId = controller.currentUserId;
    final bool isAssignedToMe = ticket.assigneAId == currentUserId;

    return GestureDetector(
      onTap: () {
        controller.selectTicket(ticket.id);
        Get.toNamed('/ticket-detail');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: isAssignedToMe
              ? Border.all(color: AppTheme.primary, width: 1.5)
              : Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ligne 1 : Réf/ID + Badge Assigné à moi + OpenProject + Priorité
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          ticket.reference.isNotEmpty ? ticket.reference : '${ticket.id}',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (isAssignedToMe) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.4), width: 0.8),
                          ),
                          child: Text(
                            'Assigné à moi',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      if (ticket.openProjectId != null) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.green.shade300, width: 0.8),
                          ),
                          child: Text(
                            'OP ${ticket.openProjectId}',
                            style: TextStyle(
                              color: Colors.green.shade800,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _buildPriorityBadge(ticket.priorite),
              ],
            ),

            const SizedBox(height: 3),

            // Ligne 2 : Titre court (1 ligne max pour préserver la compacité)
            Text(
              ticket.titre,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // Ligne 3 : Statut + Client
            Row(
              children: [
                _buildStatusBadge(ticket.statut),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Client : ${ticket.authorName ?? "Demande client"}',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BADGES STATUT ET PRIORITÉ COMPACTS
  // ============================================================
  Widget _buildStatusBadge(String statut) {
    final Map<String, Map<String, dynamic>> statusConfig = {
      'soumis': {'label': 'Nouveau', 'color': Colors.blue},
      'new': {'label': 'Nouveau', 'color': Colors.blue},
      'en_cours': {'label': 'En cours', 'color': Colors.orange},
      'in_progress': {'label': 'En cours', 'color': Colors.orange},
      'resolu': {'label': 'Terminé', 'color': Colors.green},
      'done': {'label': 'Terminé', 'color': Colors.green},
      'termine': {'label': 'Clôturé', 'color': Colors.purple},
      'closed': {'label': 'Clôturé', 'color': Colors.grey},
      'rejete': {'label': 'Rejeté', 'color': Colors.red},
      'rejected': {'label': 'Rejeté', 'color': Colors.red},
      'reouvert': {'label': 'Réouvert', 'color': Colors.amber},
    };

    final config = statusConfig[statut] ?? {'label': statut, 'color': Colors.grey};

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: (config['color'] as Color).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (config['color'] as Color).withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      child: Text(
        config['label'] as String,
        style: TextStyle(
          color: config['color'] as Color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String priorite) {
    final Map<String, Map<String, dynamic>> priorityConfig = {
      'critique': {'label': 'Critique', 'color': Colors.red},
      'urgent': {'label': 'Urgent', 'color': Colors.red},
      'haute': {'label': 'Haute', 'color': Colors.orange},
      'high': {'label': 'Haute', 'color': Colors.orange},
      'normale': {'label': 'Normale', 'color': Colors.amber},
      'normal': {'label': 'Normale', 'color': Colors.amber},
      'basse': {'label': 'Basse', 'color': Colors.green},
      'low': {'label': 'Basse', 'color': Colors.green},
    };

    final config = priorityConfig[priorite] ?? {'label': priorite, 'color': Colors.grey};

    return Text(
      config['label'] as String,
      style: TextStyle(
        color: config['color'] as Color,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}