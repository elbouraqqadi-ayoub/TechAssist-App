import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_event.dart';
import '../../../shared/models/models.dart';
import '../repository/demande_repository.dart';
import 'create_demande_screen.dart';
import 'demande_detail_screen.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  late final DemandeRepository _repo;
  List<Demande> _demandes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repo = DemandeRepository(ApiClient());
    _chargerDemandes();
  }

  Future<void> _chargerDemandes() async {
    setState(() { _loading = true; _error = null; });
    try {
      final demandes = await _repo.listerDemandesClient();
      setState(() { _demandes = demandes; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Demandes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerDemandes,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _chargerDemandes,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text('Erreur de connexion', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      ElevatedButton(onPressed: _chargerDemandes, child: const Text('Réessayer')),
                    ],
                  ))
                : _demandes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.inbox_outlined, size: 64, color: AppColors.textSecondary),
                            const SizedBox(height: 16),
                            Text('Aucune demande', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            const Text('Créez votre première demande d\'assistance',
                                style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _demandes.length,
                        itemBuilder: (ctx, i) => _DemandeCard(
                          demande: _demandes[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DemandeDetailScreen(
                                demande: _demandes[i],
                                onRefresh: _chargerDemandes,
                              ),
                            ),
                          ),
                        ),
                      ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateDemandeScreen()),
          );
          if (result == true) _chargerDemandes();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle demande'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _DemandeCard extends StatelessWidget {
  final Demande demande;
  final VoidCallback onTap;

  const _DemandeCard({required this.demande, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CategorieIcon(categorie: demande.categorie),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(demande.categorie,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(demande.adresseIntervention,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  if (demande.urgence)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('URGENT',
                          style: TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(demande.description,
                  style: const TextStyle(color: AppColors.textSecondary),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatutBadge(statut: demande.statut),
                  if (demande.montant != null)
                    Text('${demande.montant!.toStringAsFixed(0)} MAD',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategorieIcon extends StatelessWidget {
  final String categorie;
  const _CategorieIcon({required this.categorie});

  IconData get icon {
    switch (categorie.toUpperCase()) {
      case 'MATERIEL': return Icons.memory;
      case 'LOGICIEL': return Icons.app_settings_alt;
      case 'RESEAU': return Icons.wifi;
      case 'SECURITE': return Icons.security;
      case 'FORMATION': return Icons.school;
      default: return Icons.computer;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.primary, size: 24),
    );
  }
}

class _StatutBadge extends StatelessWidget {
  final String statut;
  const _StatutBadge({required this.statut});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.statutColor(statut).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.statutColor(statut), width: 1),
      ),
      child: Text(
        statut.replaceAll('_', ' '),
        style: TextStyle(
          color: AppColors.statutColor(statut),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
