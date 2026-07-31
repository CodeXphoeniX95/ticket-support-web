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

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['token'] != null) {
          _storage.write(AppConstants.keyToken, data['token']);
        }
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Email ou mot de passe incorrect');
      } else if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        final errors = data['errors'] ?? {};
        final messages = errors.values.map((e) => e.join(', ')).join(', ');
        throw Exception('Données invalides: $messages');
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Exception: $e');
      throw Exception('Erreur de connexion: $e');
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