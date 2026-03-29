import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../shared/models/models.dart';

class DemandeRepository {
  final ApiClient _apiClient;
  DemandeRepository(this._apiClient);

  Future<List<Demande>> listerDemandesClient() async {
    final response = await _apiClient.get(ApiEndpoints.demandes);
    return (response.data as List).map((e) => Demande.fromJson(e)).toList();
  }

  Future<Demande> creerDemande({
    required String categorie,
    required String description,
    required String adresseIntervention,
    double? latitude,
    double? longitude,
    bool urgence = false,
    double? montant,
  }) async {
    final response = await _apiClient.post(ApiEndpoints.demandes, {
      'categorie': categorie,
      'description': description,
      'adresseIntervention': adresseIntervention,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'urgence': urgence,
      if (montant != null) 'montant': montant,
    });
    return Demande.fromJson(response.data);
  }

  Future<Demande> detailDemande(String id) async {
    final response = await _apiClient.get(ApiEndpoints.demandeById(id));
    return Demande.fromJson(response.data);
  }

  Future<Demande> accepterDemande(String id) async {
    final response = await _apiClient.patch(ApiEndpoints.accepterDemande(id));
    return Demande.fromJson(response.data);
  }

  Future<Demande> demarrerDemande(String id) async {
    final response = await _apiClient.patch(ApiEndpoints.demarrerDemande(id));
    return Demande.fromJson(response.data);
  }

  Future<Demande> terminerDemande(String id) async {
    final response = await _apiClient.patch(ApiEndpoints.terminerDemande(id));
    return Demande.fromJson(response.data);
  }

  Future<Demande> confirmerDemande(String id) async {
    final response = await _apiClient.patch(ApiEndpoints.confirmerDemande(id));
    return Demande.fromJson(response.data);
  }

  Future<void> evaluerDemande(String id, int note, String? commentaire) async {
    await _apiClient.post(ApiEndpoints.evaluerDemande(id), {
      'note': note,
      if (commentaire != null) 'commentaire': commentaire,
    });
  }
}
