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
          _buildHeader(controller),
          _buildFilters(controller),
          Expanded(
            child: _buildTicketList(controller),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // APP BAR ENLARGIE & CONFORTABLE
  // ============================================================
  PreferredSizeWidget _buildAppBar(AuthController authController, TicketController controller) {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 0,
      toolbarHeight: 52,
      automaticallyImplyLeading: false,
      title: const Text(
        'Espace Développeur',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person, color: Colors.white, size: 22),
          onPressed: () => Get.to(() => const ProfileScreen()),
          tooltip: 'Mon Profil',
        ),
        IconButton(
          icon: const Icon(Icons.folder_open, color: Colors.white, size: 22),
          onPressed: () => Get.toNamed('/openproject-projects'),
          tooltip: 'Projets OpenProject',
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white, size: 22),
          onPressed: () => controller.refreshTickets(),
          tooltip: 'Actualiser',
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white, size: 22),
          onPressed: () => authController.logout(),
          tooltip: 'Déconnexion',
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ============================================================
  // HEADER RECHERCHE + KPI REHAUSSÉS & CONFORTABLES
  // ============================================================
  Widget _buildHeader(TicketController controller) {
    return Container(
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: Column(
        children: [
          // Champ de recherche agrandi
          SizedBox(
            height: 42,
            child: TextField(
              onChanged: controller.search,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Rechercher un ticket, client, référence...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Colors.white, size: 20),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Switch + Badges KPI en ligne
          Obx(() {
            final userId = controller.currentUserId;
            final myTickets = controller.tickets.where((t) => t.assigneAId == userId).toList();
            final enCours = myTickets.where((t) => t.statut.toLowerCase() == 'en_cours' || t.statut.toLowerCase() == 'in_progress').length;
            final aValider = myTickets.where((t) => t.statut.toLowerCase() == 'resolu' || t.statut.toLowerCase() == 'done' || t.statut.toLowerCase() == 'resolved').length;
            final termine = myTickets.where((t) => t.statut.toLowerCase() == 'termine' || t.statut.toLowerCase() == 'closed').length;

            return Row(
              children: [
                // Switch compact "Mes tickets assignés"
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.scale(
                      scale: 0.8,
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
                    const Text(
                      'Mes assignés',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                // Mini-badges KPI avec défilement horizontal fluide
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildKpiPill('En cours', enCours, Colors.orangeAccent),
                        const SizedBox(width: 4),
                        _buildKpiPill('Terminé', aValider, Colors.purpleAccent),
                        const SizedBox(width: 4),
                        _buildKpiPill('Clôturé', termine, Colors.greenAccent),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildKpiPill(String title, int count, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.normal),
          ),
          Text(
            '$count',
            style: TextStyle(color: accentColor, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FILTRES DE STATUT CONFORTABLES
  // ============================================================
  Widget _buildFilters(TicketController controller) {
    final List<Map<String, String>> filters = [
      {'label': 'Tous', 'value': 'tous'},
      {'label': 'Nouveau', 'value': 'soumis'},
      {'label': 'En cours', 'value': 'en_cours'},
      {'label': 'Terminé', 'value': 'resolu'},
      {'label': 'Clôturé', 'value': 'termine'},
      {'label': 'Réouvert', 'value': 'reouvert'},
      {'label': 'Rejeté', 'value': 'rejete'},
    ];

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Obx(
          () => Row(
            children: filters.map((filter) {
              final bool isSelected = controller.selectedFilter.value == filter['value'];
              return GestureDetector(
                onTap: () => controller.setFilter(filter['value']!),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    filter['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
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
  // LISTE DES TICKETS
  // ============================================================
  Widget _buildTicketList(TicketController controller) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        );
      }

      if (controller.filteredTickets.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox, size: 56, color: AppTheme.textSecondary),
              const SizedBox(height: 12),
              Text(
                'Aucun ticket trouvé',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.refreshTickets,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: controller.filteredTickets.length,
          itemBuilder: (context, index) {
            final ticket = controller.filteredTickets[index];
            return _buildTicketCard(ticket, controller, context);
          },
        ),
      );
    });
  }

  // ============================================================
  // CARTE TICKET ZOOMÉE ET CONFORTABLE
  // ============================================================
  Widget _buildTicketCard(TicketModel ticket, TicketController controller, BuildContext context) {
    final bool isUnassigned = ticket.assigneAId == null;
    final bool isMyTicket = ticket.assigneAId == controller.currentUserId;

    return GestureDetector(
      onTap: () {
        controller.selectTicket(ticket.id);
        Get.toNamed('/ticket-detail');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isMyTicket
                ? AppTheme.primary
                : (isUnassigned ? Colors.orange.shade400 : Colors.grey.shade200),
            width: isMyTicket ? 1.5 : (isUnassigned ? 1.2 : 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ligne 1 : Réf/ID + Badges OpenProject + Priorité
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ticket.reference.isNotEmpty ? ticket.reference : 'N° ${ticket.id}',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (ticket.openProjectId != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.green.shade300, width: 0.8),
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
                    ],
                  ),
                ),
                _buildPriorityBadge(ticket.priorite),
              ],
            ),

            const SizedBox(height: 6),

            // Ligne 2 : Titre du Ticket (Texte Agrandit 15px)
            Text(
              ticket.titre,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 8),

            // Ligne 3 : Statut + Client (Auteur) + Assigné à (Intervenant)
            Row(
              children: [
                _buildStatusBadge(ticket.statut),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Client: ${ticket.authorName ?? "Non précisé"} • Intervenant: ${isUnassigned ? "Non assigné" : ticket.assigneeName ?? "Assigné"}',
                    style: TextStyle(
                      color: isUnassigned ? Colors.orange.shade800 : AppTheme.textSecondary,
                      fontSize: 12,
                      fontWeight: isUnassigned ? FontWeight.w600 : FontWeight.normal,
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

  Widget _buildStatusBadge(String statut) {
    final Map<String, Map<String, dynamic>> statusConfig = {
      'soumis': {'label': 'Nouveau', 'color': Colors.blue},
      'new': {'label': 'Nouveau', 'color': Colors.blue},
      'en_cours': {'label': 'En cours', 'color': Colors.orange},
      'in_progress': {'label': 'En cours', 'color': Colors.orange},
      'resolu': {'label': 'Terminé', 'color': Colors.purple},
      'done': {'label': 'Terminé', 'color': Colors.purple},
      'resolved': {'label': 'Terminé', 'color': Colors.purple},
      'termine': {'label': 'Clôturé', 'color': Colors.green},
      'closed': {'label': 'Clôturé', 'color': Colors.green},
      'rejete': {'label': 'Rejeté', 'color': Colors.red},
      'rejected': {'label': 'Rejeté', 'color': Colors.red},
      'reouvert': {'label': 'Réouvert', 'color': Colors.deepOrange},
      'reopened': {'label': 'Réouvert', 'color': Colors.deepOrange},
    };

    final config = statusConfig[statut] ?? {'label': statut, 'color': Colors.grey};

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (config['color'] as Color).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (config['color'] as Color).withValues(alpha: 0.5),
          width: 0.9,
        ),
      ),
      child: Text(
        config['label'] as String,
        style: TextStyle(
          color: config['color'] as Color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildPriorityBadge(String priorite) {
    final Map<String, Map<String, dynamic>> priorityConfig = {
      'basse': {'label': 'Basse', 'color': Colors.grey},
      'low': {'label': 'Basse', 'color': Colors.grey},
      'normale': {'label': 'Normale', 'color': Colors.blue},
      'normal': {'label': 'Normale', 'color': Colors.blue},
      'haute': {'label': 'Haute', 'color': Colors.orange},
      'high': {'label': 'Haute', 'color': Colors.orange},
      'urgente': {'label': 'Urgente', 'color': Colors.red},
      'urgent': {'label': 'Urgente', 'color': Colors.red},
      'immediate': {'label': 'Urgente', 'color': Colors.red},
    };

    final config = priorityConfig[priorite.toLowerCase()] ?? {'label': priorite, 'color': Colors.grey};

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (config['color'] as Color).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (config['color'] as Color).withValues(alpha: 0.4),
          width: 0.9,
        ),
      ),
      child: Text(
        config['label'] as String,
        style: TextStyle(
          color: config['color'] as Color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}