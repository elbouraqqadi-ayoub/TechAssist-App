import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../repository/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repo;

  AuthBloc(this._repo) : super(AuthInitial()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<LogoutRequested>(_onLogout);
    on<CheckAuthStatus>(_onCheckAuth);
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _repo.login(event.email, event.password);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', response.token);
      await prefs.setString('user_role', response.role);
      await prefs.setString('user_nom', response.nom);
      await prefs.setString('user_prenom', response.prenom);
      emit(AuthSuccess(
        token: response.token,
        role: response.role,
        nom: response.nom,
        prenom: response.prenom,
      ));
    } catch (e) {
      emit(AuthFailure(message: 'Email ou mot de passe incorrect'));
    }
  }

  Future<void> _onRegister(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _repo.register(
        nom: event.nom,
        prenom: event.prenom,
        email: event.email,
        motDePasse: event.password,
        telephone: event.telephone,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', response.token);
      await prefs.setString('user_role', response.role);
      await prefs.setString('user_nom', response.nom);
      await prefs.setString('user_prenom', response.prenom);
      emit(AuthSuccess(
        token: response.token,
        role: response.role,
        nom: response.nom,
        prenom: response.prenom,
      ));
    } catch (e) {
      emit(AuthFailure(message: 'Erreur lors de l\'inscription : ${e.toString()}'));
    }
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    emit(AuthInitial());
  }

  Future<void> _onCheckAuth(CheckAuthStatus event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    final role = prefs.getString('user_role');
    final nom = prefs.getString('user_nom') ?? '';
    final prenom = prefs.getString('user_prenom') ?? '';
    if (token != null && role != null) {
      emit(AuthSuccess(token: token, role: role, nom: nom, prenom: prenom));
    } else {
      emit(AuthInitial());
    }
  }
}
