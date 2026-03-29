import 'client_info.dart';
import 'technicien_info.dart';

class Demande {
  final String id;
  final String statut;
  final String categorie;
  final String description;
  final String adresseIntervention;
  final double? latitude;
  final double? longitude;
  final bool urgence;
  final double? montant;
  final String? dateCreation;
  final String? dateAcceptation;
  final String? dateFin;
  final ClientInfo? client;
  final TechnicienInfo? technicien;

  Demande({
    required this.id,
    required this.statut,
    required this.categorie,
    required this.description,
    required this.adresseIntervention,
    this.latitude,
    this.longitude,
    required this.urgence,
    this.montant,
    this.dateCreation,
    this.dateAcceptation,
    this.dateFin,
    this.client,
    this.technicien,
  });

  factory Demande.fromJson(Map<String, dynamic> json) => Demande(
        id: json['id'],
        statut: json['statut'],
        categorie: json['categorie'],
        description: json['description'],
        adresseIntervention: json['adresseIntervention'],
        latitude: json['latitude']?.toDouble(),
        longitude: json['longitude']?.toDouble(),
        urgence: json['urgence'] ?? false,
        montant: json['montant']?.toDouble(),
        dateCreation: json['dateCreation'],
        dateAcceptation: json['dateAcceptation'],
        dateFin: json['dateFin'],
        client: json['client'] != null ? ClientInfo.fromJson(json['client']) : null,
        technicien: json['technicien'] != null ? TechnicienInfo.fromJson(json['technicien']) : null,
      );
}
