class TechnicienInfo {
  final String id;
  final String nom;
  final String prenom;
  final double? noteMoyenne;

  TechnicienInfo({required this.id, required this.nom, required this.prenom, this.noteMoyenne});

  factory TechnicienInfo.fromJson(Map<String, dynamic> json) => TechnicienInfo(
        id: json['id'],
        nom: json['nom'],
        prenom: json['prenom'],
        noteMoyenne: json['noteMoyenne']?.toDouble(),
      );
}
