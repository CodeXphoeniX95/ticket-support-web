import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/ticket_model.dart';
import '../data/models/ticket_comment_model.dart';
import '../data/providers/ticket_provider.dart';
import 'package:flutter/material.dart';
import '../data/models/user_model.dart';

class TicketController extends GetxController {
  final TicketProvider _ticketProvider = TicketProvider();
  final GetStorage _storage = GetStorage();

  // ── Controllers pour la création ──
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  // ── Variables réactives ──
  final RxList<TicketModel> tickets = <TicketModel>[].obs;
  final RxList<TicketModel> myTickets = <TicketModel>[].obs;
  final RxList<TicketCommentModel> comments = <TicketCommentModel>[].obs;
  final Rxn<TicketModel> selectedTicket = Rxn<TicketModel>();

  final RxBool isLoading = false.obs;
  final RxBool isLoadingComments = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString selectedFilter = 'tous'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool showMyTicketsOnly = false.obs;
  final RxnInt selectedProjectIdForCreate = RxnInt();

  final commentController = TextEditingController();

  // ── Méthode pour créer un ticket ──
  Future<void> createTicket() async {
    final String title = titleController.text.trim();
    final String description = descriptionController.text.trim();
    final int? projectId = selectedProjectIdForCreate.value;

    if (title.isEmpty || description.isEmpty) {
      errorMessage.value = 'Veuillez remplir tous les champs';
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final success = await _ticketProvider.createTicket(title, description, projectId: projectId);
      if (success) {
        titleController.clear();
        descriptionController.clear();
        selectedProjectIdForCreate.value = null;
        Get.back();
        await loadTickets();
        Get.snackbar(
          'Succès',
          'Demande créée avec succès',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSubmitting.value = false;
    }
  }

  // ── GETTERS ──
  int get currentUserId {
    final user = _storage.read<Map>(AppConstants.keyUser);
    return int.tryParse(user?['id'].toString() ?? '0') ?? 0;
  }

  String get userRole => _storage.read(AppConstants.keyRole) ?? '';

  bool get isServiceExploitation =>
      userRole == 'exploitation' || userRole == 'gestionnaire' || userRole == 'admin';

  bool get isDeveloppeur =>
      userRole == 'developpeur';

  bool get isAdmin =>
      userRole == 'admin';

  bool get isGestionnaire =>
      userRole == 'gestionnaire';

  // Seuls les rôles admin et gestionnaire possèdent la permission tickets.assign
  // leur permettant de valider/clôturer un ticket (validateResolution) ou de le rejeter (reject).
  bool get canValidateResolution =>
      isAdmin || isGestionnaire;

  bool get isClient =>
      userRole == 'client';

  List<TicketModel> get filteredTickets {
    List<TicketModel> result = tickets;

    if (selectedFilter.value != 'tous') {
      final f = selectedFilter.value;
      result = result.where((t) {
        final s = t.statut.toLowerCase();
        if (f == 'soumis') return s == 'soumis' || s == 'new';
        if (f == 'en_cours') return s == 'en_cours' || s == 'in_progress';
        if (f == 'resolu') return s == 'resolu' || s == 'done' || s == 'resolved';
        if (f == 'termine') return s == 'termine' || s == 'closed';
        if (f == 'rejete') return s == 'rejete' || s == 'rejected';
        if (f == 'reouvert') return s == 'reouvert' || s == 'reopened';
        return s == f;
      }).toList();
    }

    if (showMyTicketsOnly.value) {
      final userId = currentUserId;
      if (isClient) {
        result = result
            .where((t) => t.clientId == userId)
            .toList();
      } else {
        result = result
            .where((t) => t.assigneAId == userId)
            .toList();
      }
    }

    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      result = result.where((t) {
        final titleMatch = t.titre.toLowerCase().contains(q);
        final refMatch = t.reference.toLowerCase().contains(q);
        final authorMatch = t.authorName?.toLowerCase().contains(q) ?? false;
        final assigneeMatch = t.assigneeName?.toLowerCase().contains(q) ?? false;
        final idMatch = '#${t.id}'.contains(q) || t.id.toString() == q;
        return titleMatch || refMatch || authorMatch || assigneeMatch || idMatch;
      }).toList();
    }

    return result;
  }

  void search(String query) {
    searchQuery.value = query;
  }

  void toggleMyTickets() {
    showMyTicketsOnly.value = !showMyTicketsOnly.value;
  }

  @override
  void onInit() {
    super.onInit();
    loadTickets();
    loadOpenProjectProjects();
    loadOpenProjectUsers();
  }

  Future<void> loadTickets() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final List<TicketModel> result = await _ticketProvider.getTickets();
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      tickets.assignAll(result);

      if (isDeveloppeur) {
        final userId = currentUserId;
        final List<TicketModel> myResult =
            await _ticketProvider.getTicketsByUser(userId);
        myResult.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        myTickets.assignAll(myResult);
      }
    } catch (e) {
      errorMessage.value = 'Impossible de charger les tickets';
    } finally {
      isLoading.value = false;
    }
  }

  // Variables
final RxList<Map<String, dynamic>> openProjectProjects = <Map<String, dynamic>>[].obs;
final RxBool isLoadingProjects = false.obs;

// Méthode pour charger les projets
  Future<void> loadOpenProjectProjects() async {
    isLoadingProjects.value = true;
    try {
      final projects = await _ticketProvider.getOpenProjectProjects();
      openProjectProjects.assignAll(projects);
    } catch (e) {
      print('❌ Erreur chargement projets: $e');
    } finally {
      isLoadingProjects.value = false;
    }
  }

  final RxList<Map<String, dynamic>> openProjectUsers = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingOpenProjectUsers = false.obs;

  Future<void> loadOpenProjectUsers() async {
    isLoadingOpenProjectUsers.value = true;
    try {
      final users = await _ticketProvider.getOpenProjectUsers();
      openProjectUsers.assignAll(users);
    } catch (e) {
      print('❌ Erreur chargement utilisateurs OpenProject: $e');
    } finally {
      isLoadingOpenProjectUsers.value = false;
    }
  }

  final RxList<TicketModel> projectTickets = <TicketModel>[].obs;
  final RxBool isLoadingProjectTickets = false.obs;

  Future<List<TicketModel>> getTicketsForProject(int projectId) async {
    isLoadingProjectTickets.value = true;
    try {
      final localProjectTickets = tickets.where((t) => t.openProjectId == projectId).toList();
      final openProjectTicketsList = await _ticketProvider.getOpenProjectTickets(projectId);

      final Map<int, TicketModel> combinedMap = {};
      for (final t in localProjectTickets) {
        combinedMap[t.id] = t;
      }
      for (final t in openProjectTicketsList) {
        if (!combinedMap.containsKey(t.id)) {
          combinedMap[t.id] = t;
        }
      }

      final result = combinedMap.values.toList();
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      projectTickets.assignAll(result);
      return result;
    } catch (e) {
      return [];
    } finally {
      isLoadingProjectTickets.value = false;
    }
  }

  Future<void> selectTicket(int ticketId, {TicketModel? fallbackTicket}) async {
    isLoading.value = true;

    try {
      TicketModel? ticket;
      try {
        ticket = await _ticketProvider.getTicketById(ticketId);
      } catch (_) {
        ticket = null;
      }

      ticket ??= fallbackTicket;
      if (ticket == null) {
        ticket = tickets.firstWhereOrNull((t) => t.id == ticketId) ??
            projectTickets.firstWhereOrNull((t) => t.id == ticketId);
      }

      selectedTicket.value = ticket;
      if (ticket != null) {
        await loadComments(ticket.id);
      }
    } catch (e) {
      selectedTicket.value = fallbackTicket;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> assignTicket(int ticketId, int userId, {int? projectId}) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final selectedUser = users.firstWhereOrNull((u) => u.id == userId);
      final roleLib = (selectedUser?.role?.libelle ?? '').toLowerCase();
      final assignedTeam = (roleLib.contains('dev') || roleLib.contains('developpeur'))
          ? 'developpement'
          : 'exploitation';

      final res = await _ticketProvider.assignTicket(
        ticketId,
        userId,
        assignedTeam: assignedTeam,
      );

      if (res.success) {
        final ticketObj = selectedTicket.value;

        if (projectId != null) {
          await _ticketProvider.syncToOpenProject(
            ticketId: ticketId,
            projectId: projectId,
            title: ticketObj?.titre,
            description: ticketObj?.description,
            reference: ticketObj?.reference,
          );
        }

        await loadTickets();
        await selectTicket(ticketId);

        Get.snackbar(
          'Succès',
          projectId != null
              ? 'Ticket passé En cours, assigné et synchronisé vers OpenProject'
              : 'Ticket passé En cours et assigné avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Erreur serveur',
          res.message.isNotEmpty ? res.message : 'Impossible d\'assigner ce ticket.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec du traitement: $e';
      Get.snackbar(
        'Erreur',
        formatServerError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  String formatServerError(dynamic error, {String fallback = 'Une erreur est survenue sur le serveur.'}) {
    final errStr = error.toString().toLowerCase();

    if (errStr.contains('403') || errStr.contains('unauthorized') || errStr.contains('accessdenied') || errStr.contains('non autorisé')) {
      return 'Action non autorisée (HTTP 403) : Vous n\'avez pas les permissions nécessaires ou cette transition n\'est pas autorisée pour l\'état actuel du ticket.';
    }
    if (errStr.contains('405') || errStr.contains('methodnotallowed')) {
      return 'Méthode non autorisée (HTTP 405) : La requête n\'est pas supportée pour cette route sur le serveur.';
    }
    if (errStr.contains('404') || errStr.contains('notfound')) {
      return 'Introuvable (HTTP 404) : Le ticket ou l\'élément demandé n\'existe pas sur le serveur.';
    }
    if (errStr.contains('401') || errStr.contains('unauthenticated')) {
      return 'Non authentifié (HTTP 401) : Votre session a expiré. Veuillez vous reconnecter.';
    }
    if (errStr.contains('500') || errStr.contains('internal server')) {
      return 'Erreur serveur (HTTP 500) : Problème interne sur le serveur Laravel. Veuillez réessayer ultérieurement.';
    }
    if (errStr.contains('socketexception') || errStr.contains('timeout') || errStr.contains('connection refused') || errStr.contains('network')) {
      return 'Erreur de connexion : Impossible de joindre le serveur. Vérifiez votre connexion internet.';
    }

    final cleaned = error.toString().replaceAll('Exception: ', '').trim();
    return cleaned.isNotEmpty ? cleaned : fallback;
  }

  Future<void> updateStatus(int ticketId, String newStatus, {String? reason}) async {
    if (newStatus == 'rejete' && (reason == null || reason.trim().isEmpty)) {
      Get.snackbar(
        'Erreur',
        'Le motif de rejet est obligatoire',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final currentStatut = selectedTicket.value?.statut ?? 'inconnu';
      print('🔄 Tentative de mise à jour du statut : ticketId=$ticketId, statutActuel=$currentStatut, nouveauStatut=$newStatus, userRole=$userRole');

      var res = await _ticketProvider.updateStatus(ticketId, newStatus);

      // Si l'exploitation/admin clôture directement un ticket qui n'est pas encore au statut "resolu" (Terminé),
      // la machine à états du serveur exige de passer par "resolu" puis "termine".
      if (!res.success && newStatus == 'termine' && (isServiceExploitation || isAdmin)) {
        print('ℹ️ Tentative de passage intermédiaire par resolu...');
        final resResolu = await _ticketProvider.updateStatus(ticketId, 'resolu');
        if (resResolu.success) {
          res = await _ticketProvider.updateStatus(ticketId, 'termine');
        }
      }

      if (res.success) {
        print('✅ Statut mis à jour avec succès : $newStatus');
        if (reason != null && reason.trim().isNotEmpty) {
          await _ticketProvider.addComment(
            ticketId,
            currentUserId,
            'Motif du rejet : ${reason.trim()}',
            false,
          );
        }

        await loadTickets();
        await selectTicket(ticketId);

        Get.snackbar(
          'Succès',
          'Statut mis à jour avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        print('❌ Échec de mise à jour du statut: statusCode=${res.statusCode}, message=${res.message}');
        String msg = formatServerError(res.message);
        if (res.statusCode == 403 || res.message.contains('403') || res.message.contains('unauthorized')) {
          if (newStatus == 'termine') {
            msg = 'Action non autorisée (403) : Seul un Administrateur ou Gestionnaire peut valider et clôturer ce ticket (marquer au statut Clôturé).';
          } else if (newStatus == 'resolu') {
            msg = 'Transition non autorisée (403) : Seul le développeur assigné à ce ticket peut le marquer comme Terminé.';
          } else if (newStatus == 'rejete') {
            msg = 'Transition non autorisée (403) : Le rejet est uniquement autorisé pour un Administrateur/Gestionnaire sur un ticket au statut Nouveau.';
          }
        }
        Get.snackbar(
          'Action non autorisée',
          msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade900,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        formatServerError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> loadComments(int ticketId) async {
    isLoadingComments.value = true;

    try {
      final List<TicketCommentModel> result =
          await _ticketProvider.getComments(ticketId);
      // Trier du plus récent au plus ancien (nouveaux en haut)
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      comments.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Impossible de charger les commentaires';
    } finally {
      isLoadingComments.value = false;
    }
  }

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxBool isLoadingUsers = false.obs;

  Future<List<UserModel>> loadAssignableUsers() async {
    await loadUsers();
    return users.where((u) {
      final r = (u.role?.libelle ?? '').toLowerCase();
      return r == 'developpeur' || r == 'exploitation' || r == 'gestionnaire' || r == 'admin';
    }).toList();
  }

  Future<void> loadUsers() async {
    isLoadingUsers.value = true;
    try {
      final List<UserModel> result = await _ticketProvider.getUsers();
      users.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Impossible de charger les utilisateurs';
    } finally {
      isLoadingUsers.value = false;
    }
  }

  Future<void> syncToOpenProject({
    required int ticketId,
    required int projectId,
    int? typeId,
    int? statusId,
    int? priorityId,
    int? assigneeId,
    int? versionId,
    String? notes,
  }) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final ticketObj = selectedTicket.value;
      final success = await _ticketProvider.syncToOpenProject(
        ticketId: ticketId,
        projectId: projectId,
        typeId: typeId,
        statusId: statusId,
        priorityId: priorityId,
        assigneeId: assigneeId,
        versionId: versionId,
        notes: notes,
        title: ticketObj?.titre,
        description: ticketObj?.description,
        reference: ticketObj?.reference,
      );

      if (success) {
        await loadTickets();
        Get.back();
        Get.snackbar(
          'Succès',
          'Ticket synchronisé vers OpenProject',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de la synchronisation: $e';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> addComment(int ticketId, {String? content, bool visibleClient = false}) async {
    final String contenu = (content ?? commentController.text).trim();

    if (contenu.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Le commentaire ne peut pas être vide',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      final int authorId = currentUserId;

      final res = await _ticketProvider.addComment(
        ticketId,
        authorId,
        contenu,
        visibleClient,
      );

      if (res.success) {
        commentController.clear();
        await loadComments(ticketId);
        Get.snackbar(
          'Succès',
          'Commentaire ajouté avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Erreur serveur',
          res.message.isNotEmpty ? res.message : 'Échec de l\'envoi du commentaire',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de l\'ajout du commentaire';
      Get.snackbar(
        'Erreur',
        'Erreur lors de l\'envoi: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    int? openProjectId,
    List<int>? subscribedProjectIds,
  }) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final res = await _ticketProvider.createUser(
        name: name,
        email: email,
        password: password,
        role: role,
        openProjectId: openProjectId,
        subscribedProjectIds: subscribedProjectIds,
      );

      if (res.success) {
        await loadUsers();
        Get.snackbar(
          'Succès',
          'Utilisateur $name créé avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Erreur',
          formatServerError(res.message),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        formatServerError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> updateUser({
    required int userId,
    required String name,
    required String email,
    required String role,
    int? openProjectId,
    List<int>? subscribedProjectIds,
  }) async {
    isSubmitting.value = true;
    try {
      final res = await _ticketProvider.updateUser(
        userId: userId,
        name: name,
        email: email,
        role: role,
        openProjectId: openProjectId,
        subscribedProjectIds: subscribedProjectIds,
      );

      if (res.success) {
        await loadUsers();
        Get.snackbar(
          'Succès',
          'Utilisateur $name mis à jour',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Erreur',
          formatServerError(res.message),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        formatServerError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteUser(int userId, String name) async {
    isSubmitting.value = true;
    try {
      final res = await _ticketProvider.deleteUser(userId);

      if (res.success) {
        users.removeWhere((u) => u.id == userId);
        Get.snackbar(
          'Succès',
          'Utilisateur $name supprimé avec succès',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Erreur',
          formatServerError(res.message),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Erreur',
        formatServerError(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> refreshTickets() async {
    await loadTickets();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    commentController.dispose();
    super.onClose();
  }
}