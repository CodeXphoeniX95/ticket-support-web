class FeedbackModel {
  final int id;
  final int ticketId;
  final String commentaire;
  final DateTime date;
  final bool satisfaction;

  FeedbackModel({
    required this.id,
    required this.ticketId,
    required this.commentaire,
    required this.date,
    required this.satisfaction,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) => FeedbackModel(
    id: json['id'],
    ticketId: json['ticket_id'],
    commentaire: json['commentaire'],
    date: DateTime.parse(json['date']),
    satisfaction: json['satisfaction'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'commentaire': commentaire,
    'date': date.toIso8601String(),
    'satisfaction': satisfaction,
  };
}