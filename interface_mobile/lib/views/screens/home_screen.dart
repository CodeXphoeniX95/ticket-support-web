import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../core/constants/app_constants.dart';
import 'dashboard_exploitation_screen.dart';
import 'dashboard_developpeur_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Détermine le rôle du user connecté
    final String role = GetStorage().read<String>(AppConstants.keyRole) ?? '';
    final bool isExploitation =
        role == 'service_exploitation' || role == 'exploitation';

    return isExploitation
        ? const DashboardExploitationScreen()
        : const DashboardDeveloppeurScreen();
  }
}