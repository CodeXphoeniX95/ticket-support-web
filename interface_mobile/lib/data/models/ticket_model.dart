import 'category_model.dart';

class TicketModel {
  final int id;
  final String reference;
  final String titre;
  final String description;
  final String statut;
  final String statutLabel;
  final String statutColor;
  final String priorite;
  final String prioriteLabel;
  final int categoryId;
  final int clientId;
  final int? assigneAId;
  final String? assigneeName;
  final String? authorName;
  final String? categoryName;
  final String? productName;
  final int? openProjectId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? closedAt;
  final CategoryModel? category;

  TicketModel({
    required this.id,
    required this.reference,
    required this.titre,
    required this.description,
    required this.statut,
    required this.statutLabel,
    required this.statutColor,
    required this.priorite,
    required this.prioriteLabel,
    required this.categoryId,
    required this.clientId,
    this.assigneAId,
    this.assigneeName,
    this.authorName,
    this.categoryName,
    this.productName,
    this.openProjectId,
    required this.createdAt,
    required this.updatedAt,
    this.closedAt,
    this.category,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: (json['id'] as num).toInt(),
      reference: json['reference']?.toString() ?? '',
      titre: json['subject']?.toString() ?? json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      statut: json['status'] is Map
          ? json['status']['value']?.toString() ?? 'soumis'
          : json['status']?.toString() ?? 'soumis',
      statutLabel: _getStatutLabel(
        json['status'] is Map
            ? json['status']['value']?.toString() ?? json['status']['label']?.toString() ?? 'soumis'
            : json['status']?.toString() ?? 'soumis',
      ),
      statutColor: json['status'] is Map
          ? json['status']['color']?.toString() ?? '#3B82F6'
          : '#3B82F6',
      priorite: json['priority'] is Map
          ? json['priority']['value']?.toString() ?? 'normale'
          : json['priority']?.toString() ?? 'normale',
      prioriteLabel: json['priority'] is Map
          ? json['priority']['label']?.toString() ?? 'Normale'
          : json['priority']?.toString() ?? 'Normale',
      categoryId: (json['category'] is Map) 
          ? (json['category']['id'] as num).toInt() 
          : 0,
      clientId: (json['author'] is Map) 
          ? (json['author']['id'] as num).toInt() 
          : 0,
      assigneAId: (json['assignee'] is Map) 
          ? (json['assignee']['id'] as num).toInt() 
          : null,
      assigneeName: json['assignee']?['name']?.toString(),
      authorName: json['author']?['name']?.toString(),
      categoryName: json['category'] is Map
          ? json['category']['name']?.toString()
          : json['category']?.toString(),
      productName: json['product'] is Map
          ? json['product']['name']?.toString()
          : json['product']?.toString(),
      openProjectId: json['openproject_wp_id'] != null
          ? (json['openproject_wp_id'] as num).toInt()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      closedAt: json['closed_at'] != null
          ? DateTime.parse(json['closed_at'])
          : null,
      category: json['category'] is Map
          ? CategoryModel(
              id: (json['category']['id'] as num).toInt(),
              libelle: json['category']['name']?.toString() ?? '',
            )
          : null,
    );
  }

  factory TicketModel.fromOpenProject(Map<String, dynamic> json) {
    final id = json['id'];
    final ticketId = id is int ? id : int.tryParse(id?.toString() ?? '0') ?? 0;

    int? assigneId;
    final assigneeHref = json['_links']?['assignee']?['href']?.toString();
    if (assigneeHref != null && assigneeHref != '/api/v3/users/me') {
      final parts = assigneeHref.split('/');
      if (parts.length > 1) {
        assigneId = int.tryParse(parts.last);
      }
    }

    final statut = json['_links']?['status']?['title']
        ?.toString()
        .toLowerCase()
        .replaceAll(' ', '_') ?? 'new';

    final priorite = json['_links']?['priority']?['title']
        ?.toString()
        .toLowerCase() ?? 'normal';

    return TicketModel(
      id: ticketId,
      reference: '',
      titre: json['subject'] ?? '',
      description: json['description']?['raw'] ?? '',
      statut: statut,
      statutLabel: json['_links']?['status']?['title']?.toString() ?? 'Nouveau',
      statutColor: '#3B82F6',
      priorite: priorite,
      prioriteLabel: json['_links']?['priority']?['title']?.toString() ?? 'Normale',
      categoryId: 0,
      clientId: 0,
      assigneAId: assigneId,
      assigneeName: json['_links']?['assignee']?['title']?.toString(),
      authorName: json['_links']?['author']?['title']?.toString(),
      categoryName: null,
      openProjectId: ticketId,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'])
          : null,
      category: null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'reference': reference,
    'titre': titre,
    'description': description,
    'statut': statut,
    'statut_label': statutLabel,
    'statut_color': statutColor,
    'priorite': priorite,
    'priorite_label': prioriteLabel,
    'category_id': categoryId,
    'client_id': clientId,
    'assigne_a_id': assigneAId,
    'open_project_id': openProjectId,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'closed_at': closedAt?.toIso8601String(),
  };

  static String _getStatutLabel(String raw) {
    final s = raw.toLowerCase().trim();
    if (s == 'soumis' || s == 'new' || s == 'nouveau' || s == 'envoyé') return 'Nouveau';
    if (s == 'en_cours' || s == 'in_progress') return 'En cours';
    if (s == 'resolu' || s == 'done' || s == 'resolved' || s == 'à valider') return 'Terminé';
    if (s == 'termine' || s == 'closed' || s == 'terminé') return 'Clôturé';
    if (s == 'reouvert' || s == 'reopened') return 'Réouvert';
    if (s == 'rejete' || s == 'rejected') return 'Rejeté';
    return raw;
  }
}