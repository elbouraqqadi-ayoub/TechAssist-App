import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_event.dart';
import '../../../shared/models/models.dart';
import '../../demande/repository/demande_repository.dart';

class TechnicienHomeScreen extends StatefulWidget {
  const TechnicienHomeScreen({super.key});

  @override
  State<TechnicienHomeScreen> createState() => _TechnicienHomeScreenState();
}

class _TechnicienHomeScreenState extends State<TechnicienHomeScreen> {
  final _repo = DemandeRepository(ApiClient());
  List<Demande> _demandes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);
    try {
      // Le technicien voit les demandes qui lui sont assignées ou disponibles
      final d = await _repo.listerDemandesClient();
      setState(() { _demandes = d; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _action(String demandeId, String action) async {
    try {
      switch (action) {
        case 'accepter': await _repo.accepterDemande(demandeId); break;
        case 'demarrer': await _repo.demarrerDemande(demandeId); break;
        case 'terminer': await _repo.terminerDemande(demandeId); break;
      }
      _charger();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord Technicien'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _charger),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _charger,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _demandes.length,
                itemBuilder: (ctx, i) {
                  final d = _demandes[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(d.categorie,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              _StatutChip(statut: d.statut),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(d.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.location_on, size: 16, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Expanded(child: Text(d.adresseIntervention,
                                style: const TextStyle(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                          ]),
                          if (d.montant != null) ...[
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.attach_money, size: 16, color: AppColors.success),
                              Text('${d.montant} MAD',
                                  style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                            ]),
                          ],
                          const SizedBox(height: 12),
                          _ActionButtons(statut: d.statut, onAction: (a) => _action(d.id, a)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

class _StatutChip extends StatelessWidget {
  final String statut;
  const _StatutChip({required this.statut});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.statutColor(statut).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(statut.replaceAll('_', ' '),
          style: TextStyle(color: AppColors.statutColor(statut), fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final String statut;
  final void Function(String) onAction;
  const _ActionButtons({required this.statut, required this.onAction});

  @override
  Widget build(BuildContext context) {
    switch (statut) {
      case 'NOTIFIEE':
      case 'CREEE':
        return ElevatedButton.icon(
          onPressed: () => onAction('accepter'),
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Accepter'),
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
        );
      case 'ACCEPTEE':
        return ElevatedButton.icon(
          onPressed: () => onAction('demarrer'),
          icon: const Icon(Icons.play_arrow, size: 18),
          label: const Text('Démarrer l\'intervention'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 40),
            backgroundColor: AppColors.success,
          ),
        );
      case 'EN_COURS':
        return ElevatedButton.icon(
          onPressed: () => onAction('terminer'),
          icon: const Icon(Icons.stop, size: 18),
          label: const Text('Déclarer terminée'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(0, 40),
            backgroundColor: AppColors.warning,
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
