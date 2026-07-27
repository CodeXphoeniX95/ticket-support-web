import 'dart:convert';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../../core/constants/app_constants.dart';

class AuthProvider extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = AppConstants.openProjectBaseUrl;
    httpClient.timeout = const Duration(seconds: 30);
    super.onInit();
  }

  Future<Map<String, dynamic>> login(String apiKey) async {
    final credentials = base64Encode(
      utf8.encode('apikey:$apiKey'),
    );

    final response = await httpClient.get(
      '/api/v3/users/me',
      headers: {
        'Authorization': 'Basic $credentials',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return {
        'user': response.body,
        'credentials': credentials,
      };
    } else if (response.statusCode == 401) {
      throw Exception('Clé API incorrecte');
    } else {
      throw Exception('Erreur serveur : ${response.statusCode}');
    }
  }
}