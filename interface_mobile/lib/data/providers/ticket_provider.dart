import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../models/ticket_model.dart';
import '../models/ticket_comment_model.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class TicketProvider {
  final GetStorage _storage = GetStorage();

  String get _token {
    final token = _storage.read<String>(AppConstants.keyToken) ?? '';
    return token;
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ── Récupérer les projets OpenProject ──
  Future<List<Map<String, dynamic>>> getOpenProjectProjects() async {
    final apiKey = AppConstants.openProjectApiKey;
    final String credentials = 'apikey:$apiKey';
    final String base64Credentials = base64Encode(utf8.encode(credentials));
    final headers = {
      'Authorization': 'Basic $base64Credentials',
      'Accept': 'application/json',
    };

    final rawUrlStandard = '${AppConstants.openProjectBaseUrl}/api/v3/projects';
    final rawUrlWithKey = '${AppConstants.openProjectBaseUrl}/api/v3/projects?api_key=$apiKey';

    // 1. Essai direct (Mobile natif Android / iOS)
    try {
      final response = await http.get(Uri.parse(rawUrlStandard), headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List elements = data['_embedded']?['elements'] ?? [];
        return elements.map((e) {
          return {
            'id': e['id'] is int ? e['id'] : int.tryParse(e['id'].toString()) ?? 0,
            'name': e['name']?.toString() ?? '',
            'identifier': e['identifier']?.toString() ?? '',
            'description': e['description']?['raw']?.toString() ?? '',
          };
        }).toList();
      }
    } catch (e) {
      print('⚠️ Chargement direct OpenProject échec: $e');
    }

    // 2. Fallback pour Flutter Web (evite le blocage PREFLIGHT/CORS du navigateur)
    if (kIsWeb) {
      final webUrls = [
        'https://api.allorigins.win/raw?url=${Uri.encodeComponent(rawUrlWithKey)}',
        'https://corsproxy.io/?${Uri.encodeComponent(rawUrlWithKey)}',
      ];

      for (final wUrl in webUrls) {
        try {
          final response = await http.get(Uri.parse(wUrl));
          if (response.statusCode == 200) {
            final Map<String, dynamic> data = jsonDecode(response.body);
            final List elements = data['_embedded']?['elements'] ?? [];
            return elements.map((e) {
              return {
                'id': e['id'] is int ? e['id'] : int.tryParse(e['id'].toString()) ?? 0,
                'name': e['name']?.toString() ?? '',
                'identifier': e['identifier']?.toString() ?? '',
                'description': e['description']?['raw']?.toString() ?? '',
              };
            }).toList();
          }
        } catch (e) {
          print('⚠️ Proxy Web $wUrl échoué: $e');
        }
      }
    }

    return [];
  }

  // ── Créer un ticket avec projet OpenProject ──
  Future<bool> createTicketWithProject({
    required String title,
    required String description,
    required int projectId,
    required int assigneeId,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/tickets'),
      headers: _headers,
      body: jsonEncode({
        'title': title,
        'description': description,
        'client_id': 1,
        'category_id': 1,
        'priority': 'normale',
        'openproject_project_id': projectId,
        'assignee_id': assigneeId,
      }),
    );
    return response.statusCode == 201;
  }

  // ── Récupérer tous les tickets ──
  Future<List<TicketModel>> getTickets() async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets');
    final response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((json) => TicketModel.fromJson(json)).toList();
    }
    throw Exception('Impossible de charger les tickets');
  }

  // ── Récupérer un ticket par ID ──
  Future<TicketModel?> getTicketById(int id) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$id');
    final response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final ticketData = data['data'] ?? data;
      return TicketModel.fromJson(ticketData);
    }
    return null;
  }

  // ── Tickets assignés à un utilisateur ──
  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets?assignee_id=$userId');
    final response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((json) => TicketModel.fromJson(json)).toList();
    }
    throw Exception('Impossible de charger les tickets');
  }

  // ── Mettre à jour le statut ──
  Future<bool> updateStatus(int ticketId, String status) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/status');
    final response = await http.patch(
      url,
      headers: _headers,
      body: jsonEncode({'status': status}),
    );
    return response.statusCode == 200;
  }

  // ── Récupérer les commentaires ──
  Future<List<TicketCommentModel>> getComments(int ticketId) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/comments');
    final response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((json) => TicketCommentModel.fromJson(json)).toList();
    }
    throw Exception('Impossible de charger les commentaires');
  }

  // ── Ajouter un commentaire ──
  Future<bool> addComment(
    int ticketId,
    int authorId,
    String contenu,
    bool visibleClient,
  ) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/comments');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'contenu': contenu,
        'visible_client': visibleClient,
      }),
    );
    return response.statusCode == 201;
  }

  // ── Créer un ticket ──
  Future<bool> createTicket(String title, String description) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets');
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode({
        'title': title,
        'description': description,
        'client_id': 1,
        'category_id': 1,
        'priority': 'normale',
      }),
    );
    return response.statusCode == 201;
  }

  // ── Synchroniser un ticket vers OpenProject ──
  Future<bool> syncToOpenProject({
    required int ticketId,
    required int projectId,
    int? typeId,
    int? statusId,
    int? priorityId,
    int? assigneeId,
    int? versionId,
    String? notes,
    String? title,
    String? description,
    String? reference,
  }) async {
    final apiKey = AppConstants.openProjectApiKey;
    final String credentials = 'apikey:$apiKey';
    final String base64Credentials = base64Encode(utf8.encode(credentials));
    final headers = {
      'Authorization': 'Basic $base64Credentials',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    final rawUrlStandard = '${AppConstants.openProjectBaseUrl}/api/v3/projects/$projectId/work_packages';
    final rawUrlWithKey = '${AppConstants.openProjectBaseUrl}/api/v3/projects/$projectId/work_packages?api_key=$apiKey';

    final Map<String, dynamic> links = {};
    if (typeId != null) links['type'] = {'href': '/api/v3/types/$typeId'};
    if (statusId != null) links['status'] = {'href': '/api/v3/statuses/$statusId'};
    if (priorityId != null) links['priority'] = {'href': '/api/v3/priorities/$priorityId'};
    if (assigneeId != null) links['assignee'] = {'href': '/api/v3/users/$assigneeId'};
    if (versionId != null) links['version'] = {'href': '/api/v3/versions/$versionId'};

    final String refStr = (reference != null && reference.isNotEmpty) ? '[$reference] ' : '';
    final String subject = '$refStr${title ?? "Ticket #$ticketId"}';

    String descBody = description ?? '';
    if (notes != null && notes.isNotEmpty) {
      descBody += '\n\n---\n**Notes de synchronisation :**\n$notes';
    }

    final Map<String, dynamic> payload = {
      'subject': subject,
      'description': {
        'format': 'markdown',
        'raw': descBody,
      },
    };

    if (links.isNotEmpty) {
      payload['_links'] = links;
    }

    // 1. Essai direct (Mobile natif Android / iOS)
    try {
      final response = await http.post(
        Uri.parse(rawUrlStandard),
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      }
    } catch (e) {
      print('⚠️ Essai synchro direct échoué ($e), tentative via relais CORS Web...');
    }

    // 2. Fallback pour Flutter Web
    if (kIsWeb) {
      final webUrls = [
        'https://api.allorigins.win/raw?url=${Uri.encodeComponent(rawUrlWithKey)}',
        'https://corsproxy.io/?${Uri.encodeComponent(rawUrlWithKey)}',
      ];

      for (final wUrl in webUrls) {
        try {
          final response = await http.post(
            Uri.parse(wUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(payload),
          );
          if (response.statusCode == 200 || response.statusCode == 201) {
            return true;
          }
        } catch (e) {
          print('⚠️ Proxy Web $wUrl synchro échoué: $e');
        }
      }
    }

    return false;
  }

  Future<List<UserModel>> getUsers() async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/users');
    final response = await http.get(
      url,
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((json) => UserModel.fromJson(json)).toList();
    }
    throw Exception('Impossible de charger les utilisateurs');
  }

  // ── Assigner un ticket ──
  Future<bool> assignTicket(int ticketId, int userId) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/assign');
    final response = await http.patch(
      url,
      headers: _headers,
      body: jsonEncode({'assignee_id': userId}),
    );
    return response.statusCode == 200;
  }
}