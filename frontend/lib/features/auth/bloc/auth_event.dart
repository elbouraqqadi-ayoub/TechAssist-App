// ==================== AUTH EVENTS ====================

abstract class AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;
  LoginRequested({required this.email, required this.password});
}

class RegisterRequested extends AuthEvent {
  final String nom;
  final String prenom;
  final String email;
  final String password;
  final String telephone;
  RegisterRequested({
    required this.nom,
    required this.prenom,
    required this.email,
    required this.password,
    required this.telephone,
  });
}

class LogoutRequested extends AuthEvent {}

class CheckAuthStatus extends AuthEvent {}
