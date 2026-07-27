import 'dart:convert';
import 'package:get/get.dart';
import '../constants/app_constants.dart';

class ApiClient extends GetConnect {
  @override
  void onInit() {
    // URL de base OpenProject
    httpClient.baseUrl = AppConstants.openProjectBaseUrl;

    // Header d'authentification Basic Auth
    final credentials = base64Encode(
      utf8.encode('apikey:${AppConstants.openProjectApiKey}'),
    );

    httpClient.defaultDecoder = (map) => map;
    httpClient.timeout = const Duration(seconds: 30);

    // Injecte le header Authorization dans chaque requête
    httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Authorization'] = 'Basic $credentials';
      request.headers['Content-Type'] = 'application/json';
      return request;
    });

    super.onInit();
  }
}