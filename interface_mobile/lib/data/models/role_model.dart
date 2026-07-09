class RoleModel {
  final int id;
  final String libelle;

  RoleModel({
    required this.id,
    required this.libelle,
  });

  factory RoleModel.fromJson(Map<String, dynamic> json) => RoleModel(
    id: json['id'],
    libelle: json['libelle'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'libelle': libelle,
  };
}