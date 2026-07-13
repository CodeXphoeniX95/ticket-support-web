import 'role_model.dart';

class UserModel {
  final int id;
  final String nom;
  final String email;
  final bool statut;
  final int organisationId;
  final RoleModel? role;

  UserModel({
    required this.id,
    required this.nom,
    required this.email,
    required this.statut,
    required this.organisationId,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    nom: json['nom'],
    email: json['email'],
    statut: json['statut'],
    organisationId: json['organisation_id'],
    role: json['role'] != null ? RoleModel.fromJson(json['role']) : null,
  );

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