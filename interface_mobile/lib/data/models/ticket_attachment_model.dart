class TicketAttachmentModel {
  final int id;
  final int ticketId;
  final String cheminFichier;
  final int uploadBy;

  TicketAttachmentModel({
    required this.id,
    required this.ticketId,
    required this.cheminFichier,
    required this.uploadBy,
  });

  factory TicketAttachmentModel.fromJson(Map<String, dynamic> json) =>
      TicketAttachmentModel(
        id: json['id'],
        ticketId: json['ticket_id'],
        cheminFichier: json['chemin_fichier'],
        uploadBy: json['upload_by'],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'ticket_id': ticketId,
    'chemin_fichier': cheminFichier,
    'upload_by': uploadBy,
  };
}