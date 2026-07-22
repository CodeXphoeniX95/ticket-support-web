import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/constants/app_constants.dart';
import '../data/models/ticket_model.dart';
import '../data/models/ticket_comment_model.dart';
import '../data/providers/ticket_provider.dart';
import 'package:flutter/material.dart';

class TicketController extends GetxController {
  final TicketProvider _ticketProvider = TicketProvider();
  final GetStorage _storage = GetStorage();

  // VARIABLES REACTIVES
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
  final int currentUserId = 0;

  // Controller du champ commentaire
  final commentController = TextEditingController();

  // GETTERS

  // Rôle de l'utilisateur connecté
  String get userRole => _storage.read(AppConstants.keyRole) ?? '';

  // Est-ce que l'utilisateur est du service de Exploitation ?
  bool get isServiceExploitation => userRole == 'service_exploitation';

  // Est-ce que l'utilisateur est développeur ?
  bool get isDeveloppeur => userRole == 'developpeur';

  // Tickets filtrés selon le filtre sélectionné
List<TicketModel> get filteredTickets {
  List<TicketModel> result = tickets;

  // Filtre par statut
  if (selectedFilter.value != 'tous') {
    result = result
        .where((t) => t.statut == selectedFilter.value)
        .toList();
  }

  // Filtre mes tickets uniquement
  if (showMyTicketsOnly.value) {
    final userId = _storage.read<Map>('user')?['id'] ?? 0;
    result = result
        .where((t) => t.assigneAId == userId)
        .toList();
  }

  // Filtre par recherche
  if (searchQuery.value.isNotEmpty) {
    result = result
        .where((t) => t.titre
            .toLowerCase()
            .contains(searchQuery.value.toLowerCase()))
        .toList();
  }

  return result;
}

// Méthode pour la recherche
void search(String query) {
  searchQuery.value = query;
}

// Toggle switch mes tickets
void toggleMyTickets() {
  showMyTicketsOnly.value = !showMyTicketsOnly.value;
}

  // INITIALISATION

  @override
  void onInit() {
    super.onInit();
    loadTickets();
  }

  // METHODES

  // Charger tous les tickets
  Future<void> loadTickets() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final List<TicketModel> result = await _ticketProvider.getTickets();
      tickets.assignAll(result);

      // Si développeur, charger aussi ses tickets assignés
      if (isDeveloppeur) {
        final userId = _storage.read<Map>('user')?['id'] ?? 0;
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

  // Sélectionner un ticket pour voir son détail
  Future<void> selectTicket(int ticketId) async {
    isLoading.value = true;

    try {
      final TicketModel? ticket =
          await _ticketProvider.getTicketById(ticketId);
      selectedTicket.value = ticket;

      // Charger aussi les commentaires
      await loadComments(ticketId);
    } catch (e) {
      errorMessage.value = 'Impossible de charger le ticket';
    } finally {
      isLoading.value = false;
    }
  }

  // Assigner un ticket à un utilisateur
  Future<void> assignTicket(int ticketId, int userId) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final bool success =
          await _ticketProvider.assignTicket(ticketId, userId);

      if (success) {
        await loadTickets(); // Recharger la liste
        Get.back(); // Fermer l'écran d'assignation
        Get.snackbar(
          'Succès',
          'Ticket assigné avec succès',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      errorMessage.value = 'Échec de l\'assignation';
    } finally {
      isSubmitting.value = false;
    }
  }

  // Mettre à jour le statut d'un ticket
  Future<void> updateStatus(int ticketId, String newStatus) async {
    isSubmitting.value = true;
    errorMessage.value = '';

    try {
      final bool success =
          await _ticketProvider.updateStatus(ticketId, newStatus);

      if (success) {
        await loadTickets(); // Recharger la liste
        // Mettre à jour le ticket sélectionné si c'est le même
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

  // Charger les commentaires d'un ticket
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

  // Ajouter un commentaire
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
      final int authorId =
          _storage.read<Map>('user')?['id'] ?? 0;

      final bool success = await _ticketProvider.addComment(
        ticketId,
        authorId,
        contenu,
        visibleClient,
      );

      if (success) {
        commentController.clear();
        await loadComments(ticketId); // Recharger les commentaires
      }
    } catch (e) {
      errorMessage.value = 'Échec de l\'ajout du commentaire';
    } finally {
      isSubmitting.value = false;
    }
  }

  // Changer le filtre actif
  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  // Rafraîchir la liste
  Future<void> refresh() async {
    await loadTickets();
  }

  // NETTOYAGE

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }
}