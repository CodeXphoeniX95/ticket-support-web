class TicketStatusHistoryModel {
  final int id;
  final int ticketId;
  final String oldStatus;
  final String newStatus;
  final int changedBy;
  final DateTime createdAt;

  TicketStatusHistoryModel({
    required this.id,
    required this.ticketId,
    required this.oldStatus,
    required this.newStatus,
    required this.changedBy,
    required this.createdAt,
  });

  factory TicketStatusHistoryModel.fromJson(Map<String, dynamic> json) =>
      TicketStatusHistoryModel(
        id: json['id'],
        ticketId: json['ticket_id'],
        oldStatus: json['old_status'],
        newStatus: json['new_status'],
        changedBy: json['changed_by'],
        createdAt: DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'old_status': oldStatus,
    'new_status': newStatus,
    'changed_by': changedBy,
    'created_at': createdAt.toIso8601String(),
  };
}