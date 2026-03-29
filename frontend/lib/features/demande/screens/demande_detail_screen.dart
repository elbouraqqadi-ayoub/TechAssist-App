import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/models.dart';
import '../repository/demande_repository.dart';

class DemandeDetailScreen extends StatefulWidget {
  final Demande demande;
  final VoidCallback onRefresh;

  const DemandeDetailScreen({super.key, required this.demande, required this.onRefresh});

  @override
  State<DemandeDetailScreen> createState() => _DemandeDetailScreenState();
}

class _DemandeDetailScreenState extends State<DemandeDetailScreen> {
  late Demande _demande;
  bool _loading = false;
  final _repo = DemandeRepository(ApiClient());

  @override
  void initState() {
    super.initState();
    _demande = widget.demande;
  }

  Future<void> _action(Future<Demande> Function() action) async {
    setState(() => _loading = true);
    try {
      final updated = await action();
      setState(() { _demande = updated; _loading = false; });
      widget.onRefresh();
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  void _showEvaluationDialog() {
    int note = 5;
    final commentaireCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Évaluer l\'intervention'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Note :'),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) => IconButton(
                  icon: Icon(i < note ? Icons.star : Icons.star_border, color: Colors.amber),
                  onPressed: () => setStateDialog(() => note = i + 1),
                )),
              ),
              TextField(
                controller: commentaireCtrl,
                decoration: const InputDecoration(labelText: 'Commentaire (optionnel)'),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                setState(() => _loading = true);
                try {
                  await _repo.evaluerDemande(_demande.id, note, commentaireCtrl.text);
                  final updated = await _repo.detailDemande(_demande.id);
                  setState(() { _demande = updated; _loading = false; });
                  widget.onRefresh();
                } catch (e) {
                  setState(() => _loading = false);
                }
              },
              child: const Text('Envoyer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail de la demande')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statut
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.statutColor(_demande.statut).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.statutColor(_demande.statut)),
                ),
                child: Text(
                  _demande.statut.replaceAll('_', ' '),
                  style: TextStyle(
                    color: AppColors.statutColor(_demande.statut),
                    fontWeight: FontWeight.bold, fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _InfoTile(label: 'Catégorie', value: _demande.categorie, icon: Icons.category),
            _InfoTile(label: 'Description', value: _demande.description, icon: Icons.description),
            _InfoTile(label: 'Adresse', value: _demande.adresseIntervention, icon: Icons.location_on),
            if (_demande.montant != null)
              _InfoTile(label: 'Montant', value: '${_demande.montant} MAD', icon: Icons.attach_money),
            if (_demande.urgence)
              const _InfoTile(label: 'Priorité', value: 'URGENT', icon: Icons.warning_amber),

            if (_demande.technicien != null) ...[
              const Divider(height: 32),
              Text('Technicien assigné', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text('${_demande.technicien!.nom} ${_demande.technicien!.prenom}'),
                  subtitle: _demande.technicien!.noteMoyenne != null
                      ? Row(children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          Text(' ${_demande.technicien!.noteMoyenne!.toStringAsFixed(1)}'),
                        ])
                      : null,
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Actions selon statut
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (_demande.statut == 'REALISEE')
                ElevatedButton.icon(
                  onPressed: () => _action(() => _repo.confirmerDemande(_demande.id)),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Confirmer l\'intervention'),
                ),
              if (_demande.statut == 'CONFIRMEE')
                ElevatedButton.icon(
                  onPressed: _showEvaluationDialog,
                  icon: const Icon(Icons.star),
                  label: const Text('Évaluer le technicien'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _InfoTile({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
