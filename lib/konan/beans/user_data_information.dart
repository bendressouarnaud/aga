class UserDataInformation {
  final String name;
  final String contact;
  final String crm;
  final String profil;
  final int id;
  final int profilId;

  const UserDataInformation({
    required this.name,
    required this.contact,
    required this.crm,
    required this.profil,
    required this.id,
    required this.profilId,
  });

  factory UserDataInformation.fromJson(Map<String, dynamic> json) {
    return UserDataInformation(
      name: json['name'],
      contact: json['contact'],
      crm: json['crm'],
      profil: json['profil'],
      id: json['id'],
      profilId: json['profil_id']
    );
  }
}