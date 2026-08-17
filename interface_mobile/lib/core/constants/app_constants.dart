class AppConstants {
  // ── Laravel API ──
  static const String baseUrl = 'http://172.17.71.87:8000';  
  //static const String baseUrl = 'http://172.17.71.104:8000';  

  // ── OpenProject ──
  static const String openProjectBaseUrl = 'https://forge2.ebindoo.com';
  static const String openProjectApiKey = '1d6ce5cfc7f41dc00f8a4fa00c74137ee507677dcc16d3d6773c8341947a2294';
  static const String projectId = '316';

  // ── Routes ──
  static const String routeLogin = '/login';
  static const String routeAdminDashboard = '/admin-dashboard';
  static const String routeDashboardExploitation = '/dashboard-exploitation';
  static const String routeDashboardDeveloppeur = '/dashboard-developpeur';
  static const String routeTicketDetail = '/ticket-detail';

  // ── Storage Keys ──
  static const String keyToken = 'token';
  static const String keyUser = 'user';
  static const String keyRole = 'role';
  static const String keyCredentials = 'credentials';
  static const String keyApiKey = 'api_key';
}