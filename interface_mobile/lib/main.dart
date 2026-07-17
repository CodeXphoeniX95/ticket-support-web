import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/ticket_controller.dart';
import 'views/screens/login_screen.dart';
import 'views/screens/dashboard_exploitation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Gestion Tickets',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppConstants.routeLogin,
      getPages: [
        // ── Login ──
        GetPage(
          name: AppConstants.routeLogin,
          page: () => const LoginScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AuthController());
          }),
        ),

        // ── Dashboard Exploitation ──
        GetPage(
          name: AppConstants.routeDashboardExploitation,
          page: () => const DashboardExploitationScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
            Get.lazyPut(() => AuthController());
          }),
        ),

        // ── Dashboard Développeur (placeholder pour l'instant) ──
        GetPage(
          name: AppConstants.routeDashboardDeveloppeur,
          page: () => const Scaffold(
            body: Center(
              child: Text('Dashboard Développeur — à venir'),
            ),
          ),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
            Get.lazyPut(() => AuthController());
          }),
        ),

        // ── Détail ticket (à venir) ──
        GetPage(
          name: AppConstants.routeTicketDetail,
          page: () => const Scaffold(
            body: Center(
              child: Text('Détail ticket — à venir'),
            ),
          ),
        ),
      ],
    );
  }
}