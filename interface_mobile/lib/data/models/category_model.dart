class CategoryModel {
  final int id;
  final String libelle;

  CategoryModel({
    required this.id,
    required this.libelle,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,  
    libelle: json['libelle']?.toString() ?? json['name']?.toString() ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'libelle': libelle,
  };
}