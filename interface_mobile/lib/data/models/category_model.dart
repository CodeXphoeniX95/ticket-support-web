import 'category_model.dart';

class CategoryModel {
  final int id;
  final String libelle;

  CategoryModel({
    required this.id,
    required this.libelle,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    libelle: json['libelle'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'libelle': libelle,
  };
}