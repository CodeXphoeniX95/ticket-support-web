import '../models/ticket_model.dart';
import '../models/ticket_comment_model.dart';

class TicketProvider {

   //tickets simulés
 
  final List<Map<String, dynamic>> _mockTickets = [
    {
      'id': 1,
      'titre': 'Problème de connexion au module de paie',
      'description': 'Les utilisateurs ne peuvent plus se connecter au module de paie depuis ce matin.',
      'statut': 'new',
      'priorite': 'high',
      'category_id': 1,
      'client_id': 3,
      'assigne_a_id': null,
      'open_project_id': 101,
      'created_at': '2025-07-01T08:30:00.000Z',
      'updated_at': '2025-07-01T08:30:00.000Z',
      'closed_at': null,
      'category': {'id': 1, 'libelle': 'Réclamation'},
    },
    {
      'id': 2,
      'titre': 'Demande d\'ajout d\'un rapport mensuel',
      'description': 'Nous souhaitons avoir un rapport mensuel automatique sur les transactions.',
      'statut': 'in_progress',
      'priorite': 'normal',
      'category_id': 2,
      'client_id': 4,
      'assigne_a_id': 2,
      'open_project_id': 102,
      'created_at': '2025-07-02T10:00:00.000Z',
      'updated_at': '2025-07-02T14:00:00.000Z',
      'closed_at': null,
      'category': {'id': 2, 'libelle': 'Doléance'},
    },
    {
      'id': 3,
      'titre': 'Erreur lors du calcul des intérêts',
      'description': 'Le calcul des intérêts sur les prêts affiche des valeurs incorrectes.',
      'statut': 'done',
      'priorite': 'urgent',
      'category_id': 1,
      'client_id': 5,
      'assigne_a_id': 2,
      'open_project_id': 103,
      'created_at': '2025-06-28T09:00:00.000Z',
      'updated_at': '2025-07-03T16:00:00.000Z',
      'closed_at': null,
      'category': {'id': 1, 'libelle': 'Réclamation'},
    },
    {
      'id': 4,
      'titre': 'Mise à jour de l\'interface de caisse',
      'description': 'Suggestion d\'amélioration de l\'interface pour faciliter la saisie des opérations.',
      'statut': 'new',
      'priorite': 'low',
      'category_id': 3,
      'client_id': 6,
      'assigne_a_id': null,
      'open_project_id': null,
      'created_at': '2025-07-04T11:00:00.000Z',
      'updated_at': '2025-07-04T11:00:00.000Z',
      'closed_at': null,
      'category': {'id': 3, 'libelle': 'Incident'},
    },
    {
      'id': 5,
      'titre': 'Rapport de tontine incorrect',
      'description': 'Le rapport de tontine du mois de juin affiche des données erronées.',
      'statut': 'closed',
      'priorite': 'normal',
      'category_id': 1,
      'client_id': 3,
      'assigne_a_id': 2,
      'open_project_id': 104,
      'created_at': '2025-06-20T08:00:00.000Z',
      'updated_at': '2025-07-01T12:00:00.000Z',
      'closed_at': '2025-07-01T12:00:00.000Z',
      'category': {'id': 1, 'libelle': 'Réclamation'},
    },
  ];

  final List<Map<String, dynamic>> _mockComments = [
    {
      'id': 1,
      'ticket_id': 2,
      'author_id': 2,
      'contenu': 'Nous avons commencé l\'analyse de votre demande.',
      'visible_client': true,
      'created_at': '2025-07-02T15:00:00.000Z',
    },
    {
      'id': 2,
      'ticket_id': 2,
      'author_id': 2,
      'contenu': 'Note interne : vérifier la compatibilité avec la version actuelle.',
      'visible_client': false,
      'created_at': '2025-07-02T16:00:00.000Z',
    },
    {
      'id': 3,
      'ticket_id': 3,
      'author_id': 2,
      'contenu': 'Le correctif a été appliqué. Veuillez tester de votre côté.',
      'visible_client': true,
      'created_at': '2025-07-03T14:00:00.000Z',
    },
  ];

   // METHODES
 
  // Récupérer tous les tickets
  Future<List<TicketModel>> getTickets() async {
    await Future.delayed(const Duration(seconds: 1));
    return _mockTickets
        .map((json) => TicketModel.fromJson(json))
        .toList();
  }

  // Récupérer les tickets assignés à un utilisateur
  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockTickets
        .where((t) => t['assigne_a_id'] == userId)
        .map((json) => TicketModel.fromJson(json))
        .toList();
  }

  // Récupérer un ticket par son ID
  Future<TicketModel?> getTicketById(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final json = _mockTickets.firstWhere(
      (t) => t['id'] == id,
      orElse: () => {},
    );
    if (json.isEmpty) return null;
    return TicketModel.fromJson(json);
  }

  // Assigner un ticket à un utilisateur
  Future<bool> assignTicket(int ticketId, int userId) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _mockTickets.indexWhere((t) => t['id'] == ticketId);
    if (index != -1) {
      _mockTickets[index]['assigne_a_id'] = userId;
      _mockTickets[index]['statut'] = 'in_progress';
      return true;
    }
    return false;
  }

  // Mettre à jour le statut d'un ticket
  Future<bool> updateStatus(int ticketId, String newStatus) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final index = _mockTickets.indexWhere((t) => t['id'] == ticketId);
    if (index != -1) {
      _mockTickets[index]['statut'] = newStatus;
      _mockTickets[index]['updated_at'] = DateTime.now().toIso8601String();
      if (newStatus == 'closed') {
        _mockTickets[index]['closed_at'] = DateTime.now().toIso8601String();
      }
      return true;
    }
    return false;
  }

  // Récupérer les commentaires d'un ticket
  Future<List<TicketCommentModel>> getComments(int ticketId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockComments
        .where((c) => c['ticket_id'] == ticketId)
        .map((json) => TicketCommentModel.fromJson(json))
        .toList();
  }

  // Ajouter un commentaire
  Future<bool> addComment(int ticketId, int authorId, String contenu, bool visibleClient) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _mockComments.add({
      'id': _mockComments.length + 1,
      'ticket_id': ticketId,
      'author_id': authorId,
      'contenu': contenu,
      'visible_client': visibleClient,
      'created_at': DateTime.now().toIso8601String(),
    });
    return true;
  }
}