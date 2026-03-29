class UserProfile {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String? adresse;
  final String role;

  UserProfile({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    this.adresse,
    required this.role,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        email: json['email'],
        telephone: json['telephone'],
        adresse: json['adresse'],
        role: json['role'],
      );
}
