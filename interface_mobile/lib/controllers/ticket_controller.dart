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

  final commentController = TextEditingController();

  // ── Méthode pour créer un ticket ──
  Future<void> createTicket() async {
    final String title = titleController.text.trim();
    final String description = descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      errorMessage.value = 'Veuillez remplir tous les champs';
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final success = await _ticketProvider.createTicket(title, description);
      if (success) {
        titleController.clear();
        descriptionController.clear();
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
      userRole == 'service_exploitation' || userRole == 'exploitation';

  bool get isDeveloppeur =>
      userRole == 'developpeur' || userRole == 'developer';

  List<TicketModel> get filteredTickets {
    List<TicketModel> result = tickets;

    if (selectedFilter.value != 'tous') {
      final f = selectedFilter.value;
      result = result.where((t) {
        final s = t.statut.toLowerCase();
        if (f == 'soumis') return s == 'soumis' || s == 'new';
        if (f == 'en_cours') return s == 'en_cours' || s == 'in_progress';
        if (f == 'resolu') return s == 'resolu' || s == 'done';
        if (f == 'termine') return s == 'termine' || s == 'closed';
        if (f == 'rejete') return s == 'rejete' || s == 'rejected';
        return s == f;
      }).toList();
    }

    if (showMyTicketsOnly.value) {
      final userId = currentUserId;
      result = result
          .where((t) => t.assigneAId == userId)
          .toList();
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
  }

  Future<void> loadTickets() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final List<TicketModel> result = await _ticketProvider.getTickets();
      tickets.assignAll(result);

      if (isDeveloppeur) {
        final userId = currentUserId;
        final List<TicketModel> myResult =
            await _ticketProvider.getTicketsByUser(userId);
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
    print('✅ ${projects.length} projets OpenProject chargés');
  } catch (e) {
    print('❌ Erreur chargement projets: $e');
  } finally {
    isLoadingProjects.value = false;
  }
}

  Future<void> selectTicket(int ticketId) async {
    isLoading.value = true;

    try {
      final TicketModel? ticket =
          await _ticketProvider.getTicketById(ticketId);
      selectedTicket.value = ticket;
      await loadComments(ticketId);
    } catch (e) {
      errorMessage.value = 'Impossible de charger le ticket';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> assignTicket(int ticketId, int userId, {int? projectId}) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final bool success =
          await _ticketProvider.assignTicket(ticketId, userId);

      if (success) {
        if (projectId != null) {
          final ticketObj = selectedTicket.value;
          await _ticketProvider.syncToOpenProject(
            ticketId: ticketId,
            projectId: projectId,
            title: ticketObj?.titre,
            description: ticketObj?.description,
            reference: ticketObj?.reference,
          );
        }
        await loadTickets();
        if (selectedTicket.value?.id == ticketId) {
          await selectTicket(ticketId);
        }
        Get.back();
        Get.snackbar(
          'Succès',
          projectId != null
              ? 'Ticket assigné et synchronisé vers OpenProject'
              : 'Ticket assigné avec succès',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de l\'assignation';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> updateStatus(int ticketId, String newStatus, {String? reason}) async {
    if (newStatus == 'rejete' && (reason == null || reason.trim().isEmpty)) {
      Get.snackbar(
        'Erreur',
        'Le motif de rejet est obligatoire',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final bool success =
          await _ticketProvider.updateStatus(ticketId, newStatus);

      if (success) {
        if (reason != null && reason.trim().isNotEmpty) {
          await _ticketProvider.addComment(
            ticketId,
            currentUserId,
            'Motif du rejet : ${reason.trim()}',
            false,
          );
        }

        await loadTickets();
        if (selectedTicket.value?.id == ticketId) {
          await selectTicket(ticketId);
        }
        Get.snackbar(
          'Succès',
          'Statut mis à jour',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de la mise à jour';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> loadComments(int ticketId) async {
    isLoadingComments.value = true;

    try {
      final List<TicketCommentModel> result =
          await _ticketProvider.getComments(ticketId);
      comments.assignAll(result);
    } catch (e) {
      errorMessage.value = 'Impossible de charger les commentaires';
    } finally {
      isLoadingComments.value = false;
    }
  }

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxBool isLoadingUsers = false.obs;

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
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de la synchronisation: $e';
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> addComment(int ticketId, {bool visibleClient = false}) async {
    final String contenu = commentController.text.trim();

    if (contenu.isEmpty) {
      Get.snackbar(
        'Erreur',
        'Le commentaire ne peut pas être vide',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      final int authorId = currentUserId;

      final bool success = await _ticketProvider.addComment(
        ticketId,
        authorId,
        contenu,
        visibleClient,
      );

      if (success) {
        commentController.clear();
        await loadComments(ticketId);
      }
    } catch (e) {
      errorMessage.value = 'Échec de l\'ajout du commentaire';
    } finally {
      isSubmitting.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  @override
  Future<void> refresh() async {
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