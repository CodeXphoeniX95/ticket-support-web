import 'category_model.dart';

class TicketModel {
  final int id;
  final String titre;
  final String description;
  final String statut;
  final String priorite;
  final int categoryId;
  final int clientId;
  final int? assigneAId;
  final int? openProjectId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? closedAt;
  final CategoryModel? category;

  TicketModel({
    required this.id,
    required this.titre,
    required this.description,
    required this.statut,
    required this.priorite,
    required this.categoryId,
    required this.clientId,
    this.assigneAId,
    this.openProjectId,
    required this.createdAt,
    required this.updatedAt,
    this.closedAt,
    this.category,
  });

  // ── Depuis notre API Laravel (mock) ──
  factory TicketModel.fromJson(Map<String, dynamic> json) => TicketModel(
    id: json['id'],
    titre: json['titre'],
    description: json['description'],
    statut: json['statut'],
    priorite: json['priorite'],
    categoryId: json['category_id'],
    clientId: json['client_id'],
    assigneAId: json['assigne_a_id'],
    openProjectId: json['open_project_id'],
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    closedAt: json['closed_at'] != null
        ? DateTime.parse(json['closed_at'])
        : null,
    category: json['category'] != null
        ? CategoryModel.fromJson(json['category'])
        : null,
  );

  // ── Depuis l'API OpenProject ──
  factory TicketModel.fromOpenProject(Map<String, dynamic> json) {
    int? assigneId;
    final assigneeHref = json['_links']?['assignee']?['href']?.toString();
    if (assigneeHref != null && assigneeHref != '/api/v3/users/me') {
      assigneId = int.tryParse(assigneeHref.split('/').last);
    }

    final statut = json['_links']?['status']?['title']
            ?.toString()
            .toLowerCase()
            .replaceAll(' ', '_') ??
        'new';

    final priorite = json['_links']?['priority']?['title']
            ?.toString()
            .toLowerCase() ??
        'normal';

    return TicketModel(
      id: int.tryParse(json['id'].toString()) ?? 0, // ← correction ici
      titre: json['subject'] ?? '',
      description: json['description']?['raw'] ?? '',
      statut: statut,
      priorite: priorite,
      categoryId: 0,
      clientId: 0,
      assigneAId: assigneId,
      openProjectId: int.tryParse(json['id'].toString()) ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'])
          : null,
      category: json['_links']?['category'] != null
          ? CategoryModel(
              id: 0,
              libelle: json['_links']['category']['title'] ?? '',
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    'description': description,
    'statut': statut,
    'priorite': priorite,
    'category_id': categoryId,
    'client_id': clientId,
    'assigne_a_id': assigneAId,
    'open_project_id': openProjectId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'closed_at': closedAt?.toIso8601String(),
  };
}