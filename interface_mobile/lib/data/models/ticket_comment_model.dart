class TicketCommentModel {
  final int id;
  final int ticketId;
  final int authorId;
  final String? authorName;  // ← AJOUTE CETTE LIGNE
  final String contenu;
  final bool visibleClient;
  final DateTime createdAt;

  TicketCommentModel({
    required this.id,
    required this.ticketId,
    required this.authorId,
    required this.contenu,
    required this.visibleClient,
    required this.createdAt,
    this.authorName,  // ← AJOUTE
  });

  factory TicketCommentModel.fromJson(Map<String, dynamic> json) =>
      TicketCommentModel(
        id: int.tryParse(json['id'].toString()) ?? 0,
        ticketId: int.tryParse(json['ticket_id'].toString()) ?? 0,
        authorId: int.tryParse(json['author_id']?.toString() ?? json['user_id']?.toString() ?? '0') ?? 0,
        authorName: json['author']?['name']?.toString() ??
            json['user']?['name']?.toString() ??
            json['user']?['nom']?.toString() ??
            json['author_name']?.toString(),
        contenu: json['contenu']?.toString() ??
            json['body']?.toString() ??
            json['content']?.toString() ??
            '',
        visibleClient: json['visible_client'] ?? !(json['is_internal'] ?? false),
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : DateTime.now(),
      );

  factory TicketCommentModel.fromOpenProject(Map<String, dynamic> json) {
    int authorId = 0;
    String? authorName;
    final userHref = json['_links']?['user']?['href']?.toString();
    if (userHref != null) {
      final parts = userHref.split('/');
      if (parts.length > 1) {
        authorId = int.tryParse(parts.last) ?? 0;
      }
      authorName = json['_links']?['user']?['title']?.toString();
    }

    return TicketCommentModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      ticketId: 0,
      authorId: authorId,
      authorName: authorName,  // ← AJOUTE
      contenu: json['comment']?['raw'] ?? '',
      visibleClient: true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'author_id': authorId,
    'contenu': contenu,
    'visible_client': visibleClient,
    'created_at': createdAt.toIso8601String(),
  };
}