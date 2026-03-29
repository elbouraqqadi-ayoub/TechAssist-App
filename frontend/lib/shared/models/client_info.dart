class ClientInfo {
  final String id;
  final String nom;
  final String prenom;
  final String email;

  ClientInfo({required this.id, required this.nom, required this.prenom, required this.email});

  factory ClientInfo.fromJson(Map<String, dynamic> json) => ClientInfo(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        email: json['email'],
      );
}
