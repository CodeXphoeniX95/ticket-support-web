import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/ticket_model.dart';
import '../models/ticket_comment_model.dart';
import '../../core/constants/app_constants.dart';

class TicketProvider extends GetConnect {
  final GetStorage _storage = GetStorage();

  // Récupère les credentials du user connecté
  String get _credentials =>
      _storage.read<String>(AppConstants.keyCredentials) ?? '';

  Map<String, String> get _headers => {
    'Authorization': 'Basic $_credentials',
    'Content-Type': 'application/json',
  };

  @override
  void onInit() {
    httpClient.baseUrl = AppConstants.openProjectBaseUrl;
    httpClient.timeout = const Duration(seconds: 30);
    super.onInit();
  }

  // ── Récupérer tous les tickets ──
  Future<List<TicketModel>> getTickets() async {
    final response = await httpClient.get(
      '/api/v3/projects/${AppConstants.projectId}/work_packages',
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List elements = response.body['_embedded']['elements'];
      return elements
          .map((json) => TicketModel.fromOpenProject(json))
          .toList();
    }
    throw Exception('Impossible de charger les tickets');
  }

  // ── Récupérer un ticket par ID ──
  Future<TicketModel?> getTicketById(int id) async {
    final response = await httpClient.get(
      '/api/v3/work_packages/$id',
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return TicketModel.fromOpenProject(response.body);
    }
    return null;
  }

  // ── Tickets assignés à un user ──
  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    final response = await httpClient.get(
      '/api/v3/projects/${AppConstants.projectId}/work_packages?filters=[{"assignee":{"operator":"=","values":["$userId"]}}]',
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List elements = response.body['_embedded']['elements'];
      return elements
          .map((json) => TicketModel.fromOpenProject(json))
          .toList();
    }
    throw Exception('Impossible de charger les tickets');
  }

  // ── Mettre à jour le statut ──
  Future<bool> updateStatus(int ticketId, String newStatusHref) async {
    final response = await httpClient.patch(
      '/api/v3/work_packages/$ticketId',
      body: {
        '_links': {
          'status': {'href': newStatusHref}
        }
      },
      headers: _headers,
    );
    return response.statusCode == 200;
  }

  // ── Récupérer les commentaires ──
  Future<List<TicketCommentModel>> getComments(int ticketId) async {
    final response = await httpClient.get(
      '/api/v3/work_packages/$ticketId/activities',
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List elements = response.body['_embedded']['elements'];
      return elements
          .where((e) => e['comment']?['raw'] != null &&
              e['comment']['raw'].toString().isNotEmpty)
          .map((json) => TicketCommentModel.fromOpenProject(json))
          .toList();
    }
    throw Exception('Impossible de charger les commentaires');
  }

  // ── Ajouter un commentaire ──
  Future<bool> addComment(
      int ticketId, int authorId, String contenu, bool visibleClient) async {
    final response = await httpClient.post(
      '/api/v3/work_packages/$ticketId/activities',
      body: {'comment': {'raw': contenu}},
      headers: _headers,
    );
    return response.statusCode == 201;
  }

  // ── Assigner un ticket ──
  Future<bool> assignTicket(int ticketId, int userId) async {
    final response = await httpClient.patch(
      '/api/v3/work_packages/$ticketId',
      body: {
        '_links': {
          'assignee': {'href': '/api/v3/users/$userId'}
        }
      },
      headers: _headers,
    );
    return response.statusCode == 200;
  }
}