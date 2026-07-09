class OrganisationModel {
  final int id;
  final String name;
  final String contactName;

  OrganisationModel({
    required this.id,
    required this.name,
    required this.contactName,
  });

  factory OrganisationModel.fromJson(Map<String, dynamic> json) => OrganisationModel(
    id: json['id'],
    name: json['name'],
    contactName: json['contact_name'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'contact_name': contactName,
  };
}