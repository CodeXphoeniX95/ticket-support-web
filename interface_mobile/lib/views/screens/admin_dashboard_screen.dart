import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/ticket_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/user_model.dart';
import 'profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final TicketController controller = Get.find<TicketController>();
  final AuthController authController = Get.find<AuthController>();

  final TextEditingController searchCtrl = TextEditingController();
  String userFilter = 'tous';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    controller.loadUsers();
    controller.loadOpenProjectProjects();
    controller.loadOpenProjectUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateUserDialog(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          'Créer un utilisateur',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildHeaderStats(),
          _buildSearchAndFilters(),
          Expanded(
            child: _buildUserList(),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // APP BAR ADMIN
  // ══════════════════════════════════════
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.primary,
      elevation: 0,
      toolbarHeight: 52,
      title: const Text(
        'Administration Plateforme',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_add, color: Colors.white, size: 22),
          onPressed: () => _showCreateUserDialog(context),
          tooltip: 'Créer un Utilisateur',
        ),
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
          onPressed: () {
            controller.loadUsers();
            controller.loadOpenProjectProjects();
            controller.loadOpenProjectUsers();
          },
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

  // ══════════════════════════════════════
  // HEADER STATISTIQUES UTILISATEURS
  // ══════════════════════════════════════
  Widget _buildHeaderStats() {
    return Container(
      width: double.infinity,
      color: AppTheme.primary,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Obx(() {
        final users = controller.users;
        final total = users.length;
        final devs = users.where((u) {
          final r = u.role?.libelle.toLowerCase() ?? '';
          return r == 'developpeur' || r == 'developer';
        }).length;
        final gest = users.where((u) {
          final r = u.role?.libelle.toLowerCase() ?? '';
          return r == 'exploitation' || r == 'service_exploitation' || r == 'gestionnaire';
        }).length;
        final sfd = users.where((u) {
          final r = u.role?.libelle.toLowerCase() ?? '';
          return r == 'client' || r == 'sfd';
        }).length;

        return Row(
          children: [
            Expanded(child: _buildStatCard('Total', '$total', Colors.white, Colors.white.withValues(alpha: 0.15))),
            const SizedBox(width: 8),
            Expanded(child: _buildStatCard('Devs', '$devs', Colors.amber.shade100, Colors.amber.shade900.withValues(alpha: 0.3))),
            const SizedBox(width: 8),
            Expanded(child: _buildStatCard('Gestion', '$gest', Colors.blue.shade100, Colors.blue.shade900.withValues(alpha: 0.3))),
            const SizedBox(width: 8),
            Expanded(child: _buildStatCard('Clients', '$sfd', Colors.green.shade100, Colors.green.shade900.withValues(alpha: 0.3))),
          ],
        );
      }),
    );
  }

  Widget _buildStatCard(String title, String value, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.9),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // BARRE DE RECHERCHE ET FILTRES RÔLES
  // ══════════════════════════════════════
  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: searchCtrl,
            onChanged: (val) {
              setState(() {
                searchQuery = val.trim().toLowerCase();
              });
            },
            decoration: InputDecoration(
              hintText: 'Rechercher un utilisateur (nom ou email)...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        searchCtrl.clear();
                        setState(() {
                          searchQuery = '';
                        });
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildRoleFilterChip('Tous', 'tous'),
                const SizedBox(width: 6),
                _buildRoleFilterChip('Développeurs', 'developpeur'),
                const SizedBox(width: 6),
                _buildRoleFilterChip('Gestionnaires', 'exploitation'),
                const SizedBox(width: 6),
                _buildRoleFilterChip('Clients SFD', 'client'),
                const SizedBox(width: 6),
                _buildRoleFilterChip('Admins', 'admin'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleFilterChip(String label, String value) {
    final bool isSelected = userFilter == value;

    return FilterChip(
      selected: isSelected,
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
      selectedColor: AppTheme.primary,
      backgroundColor: Colors.grey.shade100,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      onSelected: (selected) {
        setState(() {
          userFilter = value;
        });
      },
    );
  }

  // ══════════════════════════════════════
  // LISTE DES UTILISATEURS
  // ══════════════════════════════════════
  Widget _buildUserList() {
    return Obx(() {
      if (controller.isLoadingUsers.value) {
        return Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        );
      }

      List<UserModel> users = controller.users;

      if (userFilter != 'tous') {
        users = users.where((u) {
          final r = u.role?.libelle.toLowerCase() ?? '';
          if (userFilter == 'developpeur') return r == 'developpeur' || r == 'developer';
          if (userFilter == 'exploitation') return r == 'exploitation' || r == 'service_exploitation' || r == 'gestionnaire';
          if (userFilter == 'client') return r == 'client' || r == 'sfd';
          if (userFilter == 'admin') return r == 'admin';
          return r == userFilter;
        }).toList();
      }

      if (searchQuery.isNotEmpty) {
        users = users.where((u) {
          final name = u.nom.toLowerCase();
          final email = u.email.toLowerCase();
          final id = '#${u.id}';
          return name.contains(searchQuery) || email.contains(searchQuery) || id.contains(searchQuery);
        }).toList();
      }

      if (users.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off_outlined, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                'Aucun utilisateur trouvé',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return _buildUserCard(user);
        },
      );
    });
  }

  Widget _buildUserCard(UserModel user) {
    final String roleStr = user.role?.libelle ?? 'Utilisateur';
    final Color roleColor = _getRoleColor(roleStr);
    final String initial = user.nom.isNotEmpty ? user.nom.substring(0, 1).toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: roleColor.withValues(alpha: 0.15),
            child: Text(
              initial,
              style: TextStyle(
                color: roleColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nom,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: roleColor.withValues(alpha: 0.4), width: 0.8),
            ),
            child: Text(
              _formatRoleLabel(roleStr),
              style: TextStyle(
                color: roleColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: Icon(Icons.edit, color: Colors.blue.shade700, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _showEditUserDialog(context, user),
            tooltip: 'Modifier',
          ),
          const SizedBox(width: 6),
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red.shade700, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => _showDeleteUserDialog(context, user),
            tooltip: 'Supprimer',
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
      case 'administrator':
        return Colors.purple;
      case 'exploitation':
      case 'service_exploitation':
      case 'gestionnaire':
        return Colors.blue;
      case 'developpeur':
      case 'developer':
      case 'dev':
        return Colors.amber.shade900;
      case 'client':
      case 'sfd':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatRoleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Admin';
      case 'exploitation':
      case 'service_exploitation':
      case 'gestionnaire':
        return 'Gestionnaire';
      case 'developpeur':
      case 'developer':
        return 'Développeur';
      case 'client':
      case 'sfd':
        return 'Client SFD';
      default:
        return role;
    }
  }

  // ══════════════════════════════════════
  // DIALOGUE ÉDITION UTILISATEUR
  // ══════════════════════════════════════
  void _showEditUserDialog(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController(text: user.nom);
    final emailCtrl = TextEditingController(text: user.email);
    String selectedRole = user.role?.libelle.toLowerCase() ?? 'developpeur';
    int? selectedOpenProjectUserId = user.openProjectId;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Modifier ${user.nom}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nom complet :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              const Text('Email :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              const Text('Rôle :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: selectedRole,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'developpeur', child: Text('Développeur')),
                  DropdownMenuItem(value: 'exploitation', child: Text('Gestionnaire / Exploitation')),
                  DropdownMenuItem(value: 'client', child: Text('Client SFD')),
                  DropdownMenuItem(value: 'admin', child: Text('Administrateur')),
                ],
                onChanged: (val) {
                  if (val != null) selectedRole = val;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              final email = emailCtrl.text.trim();
              if (name.isEmpty || email.isEmpty) return;

              Navigator.pop(dialogContext);

              await controller.updateUser(
                userId: user.id,
                name: name,
                email: email,
                role: selectedRole,
                openProjectId: selectedOpenProjectUserId,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('Enregistrer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // DIALOGUE SUPPRESSION UTILISATEUR
  // ══════════════════════════════════════
  void _showDeleteUserDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer l\'utilisateur'),
        content: Text('Voulez-vous vraiment supprimer ou désactiver le compte de ${user.nom} (${user.email}) ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await controller.deleteUser(user.id, user.nom);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════
  // DIALOGUE CRÉATION UTILISATEUR (Exclut les comptes OpenProject déjà reliés)
  // ══════════════════════════════════════
  void _showCreateUserDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    final opUserSearchCtrl = TextEditingController();
    final sfdProjectSearchCtrl = TextEditingController();

    int? selectedOpenProjectUserId;
    String selectedRole = 'developpeur';
    final Set<int> selectedSubscribedProjectIds = {};

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) {
          final bool isClient = selectedRole == 'client';

          // IDs OpenProject déjà reliés à un utilisateur local dans notre application
          final Set<int> linkedOpUserIds = controller.users
              .map((u) => u.openProjectId)
              .whereType<int>()
              .toSet();

          return AlertDialog(
            title: const Text('Créer un Utilisateur'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Nom complet :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Ex: Jean Dupont'),
                    ),
                    const SizedBox(height: 10),

                    const Text('Adresse Email :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'jean@entreprise.tg'),
                    ),
                    const SizedBox(height: 10),

                    const Text('Mot de passe :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '••••••••'),
                    ),
                    const SizedBox(height: 10),

                    const Text('Rôle de l\'utilisateur :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: selectedRole,
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'developpeur', child: Text('Développeur (Intervenant)')),
                        DropdownMenuItem(value: 'exploitation', child: Text('Gestionnaire / Service Exploitation')),
                        DropdownMenuItem(value: 'client', child: Text('Client (SFD)')),
                        DropdownMenuItem(value: 'admin', child: Text('Administrateur')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedRole = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // ── SECTION PERSONNEL : SELECTION ID COMPTE OPENPROJECT (Exclut déjà reliés) ──
                    if (!isClient) ...[
                      const Text('Compte OpenProject à relier (Optionnel) :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        'Les comptes OpenProject déjà reliés à un utilisateur n\'apparaissent plus dans la liste.',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 6),

                      // Barre de recherche pour compte OpenProject
                      TextField(
                        controller: opUserSearchCtrl,
                        onChanged: (val) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Rechercher un compte (nom ou ID)...',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 6),

                      Obx(() {
                        final rawUsers = controller.openProjectUsers;
                        // Exclure les comptes déjà associés à un compte utilisateur dans notre app
                        final unlinkedUsers = rawUsers.where((u) {
                          final uId = u['id'] is int ? u['id'] as int : int.tryParse(u['id']?.toString() ?? '');
                          return uId != null && !linkedOpUserIds.contains(uId);
                        }).toList();

                        final String query = opUserSearchCtrl.text.trim().toLowerCase();

                        List<Map<String, dynamic>> filtered = unlinkedUsers;
                        if (query.isNotEmpty) {
                          filtered = unlinkedUsers.where((u) {
                            final uName = u['name']?.toString().toLowerCase() ?? '';
                            final uEmail = u['email']?.toString().toLowerCase() ?? '';
                            final uId = u['id']?.toString() ?? '';
                            return uName.contains(query) || uEmail.contains(query) || uId == query || '#$uId' == query;
                          }).toList();
                        }

                        return Container(
                          constraints: const BoxConstraints(maxHeight: 160),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  dense: true,
                                  title: const Text('Aucun compte OpenProject (Ne pas relier)', style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic)),
                                  trailing: selectedOpenProjectUserId == null ? const Icon(Icons.check_circle, color: Colors.grey, size: 18) : null,
                                  onTap: () {
                                    setState(() {
                                      selectedOpenProjectUserId = null;
                                    });
                                  },
                                ),
                                const Divider(height: 1),
                                if (filtered.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text('Aucun compte OpenProject libre disponible.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  )
                                else
                                  ...filtered.map((u) {
                                    final uId = u['id'] is int ? u['id'] as int : int.tryParse(u['id']?.toString() ?? '');
                                    if (uId == null) return const SizedBox.shrink();

                                    final bool isSelected = selectedOpenProjectUserId == uId;
                                    final String uName = u['name']?.toString() ?? 'Utilisateur $uId';

                                    return ListTile(
                                      dense: true,
                                      title: Text('$uName (ID: $uId)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                      subtitle: u['email'] != null && u['email'].toString().isNotEmpty ? Text(u['email'].toString(), style: const TextStyle(fontSize: 11)) : null,
                                      trailing: isSelected ? Icon(Icons.check_circle, color: AppTheme.primary, size: 20) : null,
                                      selected: isSelected,
                                      onTap: () {
                                        setState(() {
                                          selectedOpenProjectUserId = uId;
                                        });
                                      },
                                    );
                                  }),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],

                    // ── SECTION CLIENT SFD : SELECTION DES PROJETS AVEC BARRE DE RECHERCHE & CHECKBOXES ──
                    if (isClient) ...[
                      const Text('Projets Abonnés SFD (Cochez un ou plusieurs) :', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(
                        'Recherchez et cochez les projets auxquels ce client est abonné.',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 6),

                      // Barre de recherche pour les projets SFD
                      TextField(
                        controller: sfdProjectSearchCtrl,
                        onChanged: (val) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Rechercher un projet (nom ou ID)...',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 6),

                      Obx(() {
                        final rawProjects = controller.openProjectProjects;
                        final String query = sfdProjectSearchCtrl.text.trim().toLowerCase();

                        List<Map<String, dynamic>> filtered = rawProjects;
                        if (query.isNotEmpty) {
                          filtered = rawProjects.where((p) {
                            final pName = p['name']?.toString().toLowerCase() ?? '';
                            final pId = p['id']?.toString() ?? '';
                            return pName.contains(query) || pId == query || '#$pId' == query;
                          }).toList();
                        }

                        if (filtered.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text('Aucun projet correspondant trouvé.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                          );
                        }

                        return Container(
                          constraints: const BoxConstraints(maxHeight: 180),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: filtered.map((p) {
                                final pId = p['id'] is int ? p['id'] as int : int.tryParse(p['id']?.toString() ?? '');
                                if (pId == null) return const SizedBox.shrink();

                                final bool isChecked = selectedSubscribedProjectIds.contains(pId);
                                final String pName = p['name']?.toString() ?? 'Projet $pId';

                                return CheckboxListTile(
                                  title: Text(pName, style: const TextStyle(fontSize: 13)),
                                  value: isChecked,
                                  dense: true,
                                  activeColor: AppTheme.primary,
                                  onChanged: (bool? checked) {
                                    setState(() {
                                      if (checked == true) {
                                        selectedSubscribedProjectIds.add(pId);
                                      } else {
                                        selectedSubscribedProjectIds.remove(pId);
                                      }
                                    });
                                  },
                                );
                              }).toList(),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  final email = emailCtrl.text.trim();
                  final pass = passCtrl.text.trim();

                  if (name.isEmpty || email.isEmpty || pass.isEmpty) {
                    Get.snackbar('Erreur', 'Veuillez remplir le nom, l\'email et le mot de passe', snackPosition: SnackPosition.BOTTOM);
                    return;
                  }

                  final List<int>? subProjects = isClient && selectedSubscribedProjectIds.isNotEmpty
                      ? selectedSubscribedProjectIds.toList()
                      : null;

                  Navigator.pop(dialogContext);

                  await controller.createUser(
                    name: name,
                    email: email,
                    password: pass,
                    role: selectedRole,
                    openProjectId: isClient ? null : selectedOpenProjectUserId,
                    subscribedProjectIds: subProjects,
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
                child: const Text('Créer l\'utilisateur', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
}
