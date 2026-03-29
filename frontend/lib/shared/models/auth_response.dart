class AuthResponse {
  final String token;
  final String role;
  final String email;
  final String nom;
  final String prenom;

  AuthResponse({
    required this.token,
    required this.role,
    required this.email,
    required this.nom,
    required this.prenom,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        token: json['token'],
        role: json['role'],
        email: json['email'],
        nom: json['nom'],
        prenom: json['prenom'],
      );
}
