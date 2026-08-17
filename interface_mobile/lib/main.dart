import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/ticket_controller.dart';
import 'controllers/profile_controller.dart';
import 'views/screens/login_screen.dart';
import 'views/screens/home_screen.dart';
import 'views/screens/dashboard_exploitation_screen.dart';
import 'views/screens/ticket_detail_screen.dart';
import 'views/screens/ticket_create_screen.dart';
import 'views/screens/assign_ticket_screen.dart';
import 'views/screens/admin_dashboard_screen.dart';
import 'views/screens/openproject_projects_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(MyApp());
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
        GetPage(
          name: AppConstants.routeLogin,
          page: () => const LoginScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => AuthController());
          }),
        ),
        GetPage(
          name: AppConstants.routeAdminDashboard,
          page: () => const AdminDashboardScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
            Get.lazyPut(() => AuthController());
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: AppConstants.routeDashboardExploitation,
          page: () => DashboardExploitationScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
            Get.lazyPut(() => AuthController());
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: AppConstants.routeDashboardDeveloppeur,
          page: () => HomeScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
            Get.lazyPut(() => AuthController());
            Get.lazyPut(() => ProfileController());
          }),
        ),
        GetPage(
          name: AppConstants.routeTicketDetail,
          page: () => const TicketDetailScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
          }),
        ),
        GetPage(
          name: '/ticket-create',
          page: () => const TicketCreateScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
          }),
        ),
        GetPage(
          name: '/assign-ticket',
          page: () => const AssignTicketScreen(),
          binding: BindingsBuilder(() {
            Get.lazyPut(() => TicketController());
          }),
        ),
        GetPage(
          name: '/openproject-projects',
          page: () => const OpenProjectProjectsScreen(),
        ),
      ],
    );
  }
}