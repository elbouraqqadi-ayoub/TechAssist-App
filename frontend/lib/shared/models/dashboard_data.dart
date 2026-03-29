class DashboardData {
  final int totalDemandes;
  final int demandesEnCours;
  final int demandesCloses;
  final int totalClients;
  final int totalTechniciens;
  final double chiffreAffaires;
  final double tauxSatisfaction;

  DashboardData({
    required this.totalDemandes,
    required this.demandesEnCours,
    required this.demandesCloses,
    required this.totalClients,
    required this.totalTechniciens,
    required this.chiffreAffaires,
    required this.tauxSatisfaction,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        totalDemandes: json['totalDemandes'] ?? 0,
        demandesEnCours: json['demandesEnCours'] ?? 0,
        demandesCloses: json['demandesCloses'] ?? 0,
        totalClients: json['totalClients'] ?? 0,
        totalTechniciens: json['totalTechniciens'] ?? 0,
        chiffreAffaires: (json['chiffreAffaires'] ?? 0).toDouble(),
        tauxSatisfaction: (json['tauxSatisfaction'] ?? 0).toDouble(),
      );
}
