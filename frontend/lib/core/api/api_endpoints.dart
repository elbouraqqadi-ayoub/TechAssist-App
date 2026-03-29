class ApiEndpoints {
  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Demandes
  static const String demandes = '/demandes';
  static String demandeById(String id) => '/demandes/$id';
  static String accepterDemande(String id) => '/demandes/$id/accepter';
  static String demarrerDemande(String id) => '/demandes/$id/demarrer';
  static String terminerDemande(String id) => '/demandes/$id/terminer';
  static String confirmerDemande(String id) => '/demandes/$id/confirmer';
  static String evaluerDemande(String id) => '/demandes/$id/evaluation';

  // Paiements
  static const String paiementIntent = '/paiements/intent';

  // Admin
  static const String adminTechniciens = '/admin/techniciens';
  static String adminTechnicienById(String id) => '/admin/techniciens/$id';
  static const String adminClients = '/admin/clients';
  static const String adminDashboard = '/admin/dashboard';
}
