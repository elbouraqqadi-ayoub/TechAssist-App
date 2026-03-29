class TechnicienModel {
  final String id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final List<String> specialites;
  final double noteMoyenne;
  final int nombreAvis;
  final double? tarifHoraire;
  final bool disponible;

  TechnicienModel({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    required this.specialites,
    required this.noteMoyenne,
    required this.nombreAvis,
    this.tarifHoraire,
    required this.disponible,
  });

  factory TechnicienModel.fromJson(Map<String, dynamic> json) => TechnicienModel(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        email: json['email'],
        telephone: json['telephone'],
        specialites: List<String>.from(json['specialites'] ?? []),
        noteMoyenne: (json['noteMoyenne'] ?? 0).toDouble(),
        nombreAvis: json['nombreAvis'] ?? 0,
        tarifHoraire: json['tarifHoraire']?.toDouble(),
        disponible: json['disponible'] ?? true,
      );
}
