import 'role_model.dart';

class UserModel {
  final int id;
  final String nom;
  final String email;
  final bool statut;
  final int organisationId;
  final int? openProjectId;
  final RoleModel? role;

  UserModel({
    required this.id,
    required this.nom,
    required this.email,
    required this.statut,
    required this.organisationId,
    this.openProjectId,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
    nom: json['name']?.toString() ?? json['nom']?.toString() ?? '',
    email: json['email']?.toString() ?? '',
    statut: json['statut'] ?? json['is_active'] ?? true,
    organisationId: int.tryParse(json['organisation_id']?.toString() ?? '1') ?? 1,
    openProjectId: json['openproject_user_id'] != null
        ? int.tryParse(json['openproject_user_id']?.toString() ?? '')
        : (json['openproject_id'] != null
            ? int.tryParse(json['openproject_id']?.toString() ?? '')
            : null),
    role: _parseRole(json),
  );

  static RoleModel? _parseRole(Map<String, dynamic> json) {
    // Cas 1 : role est un objet avec { id, libelle, name }
    if (json['role'] != null && json['role'] is Map) {
      return RoleModel.fromJson(json['role']);
    }
    
    // Cas 2 : roles est une liste (Laravel retourne roles: ["exploitation"])
    if (json['roles'] != null && json['roles'] is List) {
      final List roles = json['roles'];
      if (roles.isNotEmpty) {
        return RoleModel(
          id: 0,
          libelle: roles.first.toString(),
        );
      }
    }
    
    // Cas 3 : role est directement une string
    if (json['role'] != null && json['role'] is String) {
      return RoleModel(
        id: 0,
        libelle: json['role'],
      );
    }
    
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'email': email,
    'statut': statut,
    'organisation_id': organisationId,
    'role': role?.toJson(),
  };

  String get fullName => nom;
}