import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider {
  final GetStorage _storage = GetStorage();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final url = Uri.parse('${AppConstants.baseUrl}/api/login');
      print('🌐 URL: $url');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          'device_name': 'flutter_app',  // ← AJOUTÉ
        }),
      );

      print('📡 Status: ${response.statusCode}');
      print('📦 Body: ${response.body}');

      Map<String, dynamic> data = {};
      try {
        if (response.body.trim().startsWith('{') || response.body.trim().startsWith('[')) {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            data = decoded;
          }
        }
      } catch (_) {
        // Body was non-JSON HTML/text response
      }

      if (response.statusCode == 200) {
        if (data.isEmpty) {
          throw Exception('Réponse invalide du serveur (Format non JSON)');
        }
        if (data['token'] != null) {
          _storage.write(AppConstants.keyToken, data['token']);
        }
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Email ou mot de passe incorrect');
      } else if (response.statusCode == 422) {
        final errors = data['errors'] ?? {};
        final messages = errors is Map ? errors.values.map((e) => e is List ? e.join(', ') : e.toString()).join(', ') : 'Données invalides';
        throw Exception('Données invalides : $messages');
      } else if (response.statusCode == 403) {
        throw Exception('Action non autorisée (HTTP 403)');
      } else if (response.statusCode == 500) {
        throw Exception('Erreur interne du serveur (HTTP 500)');
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Exception: $e');
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('formatstatement') || errStr.contains('formatexception') || errStr.contains('unexpected character') || errStr.contains('<br')) {
        throw Exception('Le serveur a retourné une réponse invalide. Veuillez vérifier le serveur Laravel.');
      }
      if (errStr.contains('socketexception') || errStr.contains('timeout') || errStr.contains('connection refused')) {
        throw Exception('Impossible de contacter le serveur. Veuillez vérifier votre connexion.');
      }
      rethrow;
    }
  }

  Future<bool> updateProfile(String nom, String email) async {
    try {
      final token = _storage.read<String>(AppConstants.keyToken);
      final url = Uri.parse('${AppConstants.baseUrl}/api/user');

      final response = await http.put(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'name': nom,
          'nom': nom,
          'email': email,
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('⚠️ Exception update profile: $e');
    }
    return false;
  }
}