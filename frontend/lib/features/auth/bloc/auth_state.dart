abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final String token;
  final String role;
  final String nom;
  final String prenom;
  AuthSuccess({required this.token, required this.role, required this.nom, required this.prenom});
}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure({required this.message});
}
