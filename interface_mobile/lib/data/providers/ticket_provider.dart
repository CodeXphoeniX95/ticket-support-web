import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../models/ticket_model.dart';
import '../models/ticket_comment_model.dart';
import '../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class ApiResponse {
  final bool success;
  final String message;
  final int statusCode;

  ApiResponse({required this.success, required this.message, this.statusCode = 0});
}

class TicketProvider {
  final GetStorage _storage = GetStorage();

  String get _token {
    final token = _storage.read<String>(AppConstants.keyToken) ?? '';
    return token;
  }

  int get currentUserId {
    final user = _storage.read<Map>(AppConstants.keyUser);
    if (user != null && user['id'] != null) {
      return int.tryParse(user['id'].toString()) ?? 1;
    }
    return 1;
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

  // ── Récupérer les utilisateurs OpenProject ──
  Future<List<Map<String, dynamic>>> getOpenProjectUsers() async {
    final apiKey = AppConstants.openProjectApiKey;
    final String credentials = 'apikey:$apiKey';
    final String base64Credentials = base64Encode(utf8.encode(credentials));
    final headers = {
      'Authorization': 'Basic $base64Credentials',
      'Accept': 'application/json',
    };

    final rawUrlStandard = '${AppConstants.openProjectBaseUrl}/api/v3/users';

    try {
      final response = await http.get(Uri.parse(rawUrlStandard), headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List elements = data['_embedded']?['elements'] ?? [];
        return elements.map((e) {
          return {
            'id': e['id'] is int ? e['id'] : int.tryParse(e['id'].toString()) ?? 0,
            'name': e['name']?.toString() ?? e['login']?.toString() ?? 'Utilisateur ${e['id']}',
            'email': e['email']?.toString() ?? '',
          };
        }).toList();
      }
    } catch (e) {
      print('⚠️ Chargement utilisateurs OpenProject échec: $e');
    }

    return [];
  }

  // ── Récupérer les tickets/work packages d'un projet OpenProject ──
  Future<List<TicketModel>> getOpenProjectTickets(int projectId) async {
    final apiKey = AppConstants.openProjectApiKey;
    final String credentials = 'apikey:$apiKey';
    final String base64Credentials = base64Encode(utf8.encode(credentials));
    final headers = {
      'Authorization': 'Basic $base64Credentials',
      'Accept': 'application/json',
    };

    final rawUrlStandard = '${AppConstants.openProjectBaseUrl}/api/v3/projects/$projectId/work_packages';

    try {
      final response = await http.get(Uri.parse(rawUrlStandard), headers: headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List elements = data['_embedded']?['elements'] ?? [];
        return elements.map((e) => TicketModel.fromOpenProject(e)).toList();
      }
    } catch (e) {
      print('⚠️ Chargement tickets OpenProject échec: $e');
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
        'client_id': currentUserId,
        'category_id': 1,
        'priority': 'normale',
        'openproject_project_id': projectId,
        'assignee_id': assigneeId,
      }),
    );
    return response.statusCode == 201;
  }

  // ── Récupérer tous les tickets (Support multipages) ──
  Future<List<TicketModel>> getTickets() async {
    final List<TicketModel> allTickets = [];
    int page = 1;
    int lastPage = 1;

    do {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final url = Uri.parse('${AppConstants.baseUrl}/api/tickets?mine=0&page=$page&_t=$ts');
      final response = await http.get(
        url,
        headers: {
          ..._headers,
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List list = data['data'] ?? [];
        allTickets.addAll(list.map((json) => TicketModel.fromJson(json)));

        final meta = data['meta'];
        if (meta != null && meta['last_page'] != null) {
          lastPage = int.tryParse(meta['last_page'].toString()) ?? 1;
        } else {
          lastPage = 1;
        }
        page++;
      } else {
        if (allTickets.isNotEmpty) return allTickets;
        throw Exception('Impossible de charger les tickets');
      }
    } while (page <= lastPage && page <= 20);

    return allTickets;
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
    final ts = DateTime.now().millisecondsSinceEpoch;
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets?mine=1&per_page=200&_t=$ts');
    final response = await http.get(
      url,
      headers: {
        ..._headers,
        'Cache-Control': 'no-cache, no-store, must-revalidate',
        'Pragma': 'no-cache',
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List list = data['data'] ?? [];
      return list.map((json) => TicketModel.fromJson(json)).toList();
    }
    throw Exception('Impossible de charger les tickets');
  }

  // ── Mettre à jour le statut ──
  Future<ApiResponse> updateStatus(int ticketId, String status, {String? note}) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/status');
    try {
      final Map<String, dynamic> body = {'status': status};
      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }

      final response = await http.patch(
        url,
        headers: _headers,
        body: jsonEncode(body),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(success: true, message: 'Succès', statusCode: response.statusCode);
      }
      return ApiResponse(success: false, message: 'HTTP ${response.statusCode}: ${response.body}', statusCode: response.statusCode);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString(), statusCode: 500);
    }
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
  Future<ApiResponse> addComment(
    int ticketId,
    int authorId,
    String contenu,
    bool visibleClient,
  ) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/comments');
    try {
      final response = await http.post(
        url,
        headers: _headers,
        body: jsonEncode({
          'content': contenu,
          'is_internal': !visibleClient,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(success: true, message: 'Succès', statusCode: response.statusCode);
      }
      return ApiResponse(success: false, message: 'HTTP ${response.statusCode}: ${response.body}', statusCode: response.statusCode);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString(), statusCode: 500);
    }
  }

  // ── Créer un ticket ──
  Future<bool> createTicket(String title, String description, {int? projectId}) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets');
    final Map<String, dynamic> body = {
      'title': title,
      'description': description,
      'client_id': currentUserId,
      'category_id': 1,
      'priority': 'normale',
    };
    if (projectId != null) {
      body['openproject_project_id'] = projectId;
    }
    final response = await http.post(
      url,
      headers: _headers,
      body: jsonEncode(body),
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
  Future<ApiResponse> assignTicket(int ticketId, int userId, {String assignedTeam = 'exploitation'}) async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/tickets/$ticketId/assign');
    try {
      final response = await http.patch(
        url,
        headers: _headers,
        body: jsonEncode({
          'assignee_id': userId,
          'assigned_team': assignedTeam,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(success: true, message: 'Succès', statusCode: response.statusCode);
      }
      return ApiResponse(success: false, message: 'HTTP ${response.statusCode}: ${response.body}', statusCode: response.statusCode);
    } catch (e) {
      return ApiResponse(success: false, message: e.toString(), statusCode: 500);
    }
  }

  // ── Créer un Utilisateur (Admin) ──
  Future<ApiResponse> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    int? openProjectId,
    List<int>? subscribedProjectIds,
  }) async {
    final payload = {
      'name': name,
      'nom': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'role': role,
      if (openProjectId != null) 'openproject_user_id': openProjectId,
      if (subscribedProjectIds != null) 'subscribed_project_ids': subscribedProjectIds,
    };

    final candidateUrls = [
      '${AppConstants.baseUrl}/api/users',
      '${AppConstants.baseUrl}/api/register',
      '${AppConstants.baseUrl}/api/admin/users',
      '${AppConstants.baseUrl}/api/users/create',
    ];

    ApiResponse? lastResponse;

    for (final urlStr in candidateUrls) {
      try {
        final response = await http.post(
          Uri.parse(urlStr),
          headers: _headers,
          body: jsonEncode(payload),
        );

        lastResponse = ApiResponse(
          success: response.statusCode >= 200 && response.statusCode < 300,
          message: response.body,
          statusCode: response.statusCode,
        );

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse(
            success: true,
            message: 'Utilisateur créé avec succès',
            statusCode: response.statusCode,
          );
        }

        if (response.statusCode != 405 && response.statusCode != 404) {
          return lastResponse;
        }
      } catch (e) {
        lastResponse = ApiResponse(success: false, message: e.toString(), statusCode: 500);
      }
    }

    return lastResponse ?? ApiResponse(success: false, message: 'HTTP 405: Route de création d\'utilisateur non supportée sur le serveur backend', statusCode: 405);
  }

  // ── Modifier un Utilisateur (Admin) ──
  Future<ApiResponse> updateUser({
    required int userId,
    required String name,
    required String email,
    required String role,
    int? openProjectId,
    List<int>? subscribedProjectIds,
  }) async {
    final payload = {
      'name': name,
      'nom': name,
      'email': email,
      'role': role,
      if (openProjectId != null) 'openproject_user_id': openProjectId,
      if (subscribedProjectIds != null) 'subscribed_project_ids': subscribedProjectIds,
    };

    final candidateUrls = [
      '${AppConstants.baseUrl}/api/users/$userId',
      '${AppConstants.baseUrl}/api/admin/users/$userId',
    ];

    ApiResponse? lastResponse;

    for (final urlStr in candidateUrls) {
      try {
        var response = await http.put(
          Uri.parse(urlStr),
          headers: _headers,
          body: jsonEncode(payload),
        );

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse(success: true, message: 'Utilisateur mis à jour avec succès', statusCode: response.statusCode);
        }

        if (response.statusCode == 405) {
          response = await http.patch(
            Uri.parse(urlStr),
            headers: _headers,
            body: jsonEncode(payload),
          );
          if (response.statusCode >= 200 && response.statusCode < 300) {
            return ApiResponse(success: true, message: 'Utilisateur mis à jour avec succès', statusCode: response.statusCode);
          }
        }

        if (response.statusCode == 405) {
          response = await http.post(
            Uri.parse(urlStr),
            headers: _headers,
            body: jsonEncode({...payload, '_method': 'PUT'}),
          );
          if (response.statusCode >= 200 && response.statusCode < 300) {
            return ApiResponse(success: true, message: 'Utilisateur mis à jour avec succès', statusCode: response.statusCode);
          }
        }

        lastResponse = ApiResponse(
          success: false,
          message: response.body,
          statusCode: response.statusCode,
        );

        if (response.statusCode != 405 && response.statusCode != 404) {
          return lastResponse;
        }
      } catch (e) {
        lastResponse = ApiResponse(success: false, message: e.toString(), statusCode: 500);
      }
    }

    return lastResponse ?? ApiResponse(success: false, message: 'HTTP 405: Route de modification d\'utilisateur non supportée', statusCode: 405);
  }

  // ── Supprimer un Utilisateur (Admin) ──
  Future<ApiResponse> deleteUser(int userId) async {
    final candidateUrls = [
      '${AppConstants.baseUrl}/api/users/$userId',
      '${AppConstants.baseUrl}/api/admin/users/$userId',
    ];

    ApiResponse? lastResponse;

    for (final urlStr in candidateUrls) {
      try {
        var response = await http.delete(Uri.parse(urlStr), headers: _headers);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return ApiResponse(success: true, message: 'Utilisateur supprimé avec succès', statusCode: response.statusCode);
        }

        if (response.statusCode == 405) {
          response = await http.post(
            Uri.parse(urlStr),
            headers: _headers,
            body: jsonEncode({'_method': 'DELETE'}),
          );
          if (response.statusCode >= 200 && response.statusCode < 300) {
            return ApiResponse(success: true, message: 'Utilisateur supprimé avec succès', statusCode: response.statusCode);
          }
        }

        lastResponse = ApiResponse(
          success: false,
          message: response.body,
          statusCode: response.statusCode,
        );

        if (response.statusCode != 405 && response.statusCode != 404) {
          return lastResponse;
        }
      } catch (e) {
        lastResponse = ApiResponse(success: false, message: e.toString(), statusCode: 500);
      }
    }

    return lastResponse ?? ApiResponse(success: false, message: 'HTTP 405: Route de suppression non supportée', statusCode: 405);
  }

  // ── Récupérer le profil connecté (GET /api/me) ──
  Future<UserModel?> getMe() async {
    final url = Uri.parse('${AppConstants.baseUrl}/api/me');
    try {
      final response = await http.get(url, headers: _headers);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return UserModel.fromJson(data);
      }
    } catch (e) {
      // Ignorer l'erreur silencieusement
    }
    return null;
  }
}