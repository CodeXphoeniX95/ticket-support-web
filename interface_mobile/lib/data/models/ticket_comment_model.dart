class TicketCommentModel {
  final int id;
  final int ticketId;
  final int authorId;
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
  });

  factory TicketCommentModel.fromJson(Map<String, dynamic> json) => TicketCommentModel(
    id: json['id'],
    ticketId: json['ticket_id'],
    authorId: json['author_id'],
    contenu: json['contenu'],
    visibleClient: json['visible_client'],
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'author_id': authorId,
    'contenu': contenu,
    'visible_client': visibleClient,
    'created_at': createdAt.toIso8601String(),
  };
}