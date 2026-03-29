import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../shared/models/models.dart';

class AuthRepository {
  final ApiClient _apiClient;
  AuthRepository(this._apiClient);

  Future<AuthResponse> login(String email, String motDePasse) async {
    final response = await _apiClient.post(ApiEndpoints.login, {
      'email': email,
      'motDePasse': motDePasse,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> register({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    required String telephone,
    String? adresse,
  }) async {
    final response = await _apiClient.post(ApiEndpoints.register, {
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'motDePasse': motDePasse,
      'telephone': telephone,
      if (adresse != null) 'adresse': adresse,
    });
    return AuthResponse.fromJson(response.data);
  }

  Future<UserProfile> getProfile() async {
    final response = await _apiClient.get(ApiEndpoints.me);
    return UserProfile.fromJson(response.data);
  }
}
