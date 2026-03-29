import 'package:flutter/material.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../repository/demande_repository.dart';

class CreateDemandeScreen extends StatefulWidget {
  const CreateDemandeScreen({super.key});

  @override
  State<CreateDemandeScreen> createState() => _CreateDemandeScreenState();
}

class _CreateDemandeScreenState extends State<CreateDemandeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  final _montantCtrl = TextEditingController();
  String _categorie = 'LOGICIEL';
  bool _urgence = false;
  bool _loading = false;

  final List<Map<String, dynamic>> _categories = [
    {'value': 'MATERIEL', 'label': 'Matériel', 'icon': Icons.memory},
    {'value': 'LOGICIEL', 'label': 'Logiciel', 'icon': Icons.app_settings_alt},
    {'value': 'RESEAU', 'label': 'Réseau', 'icon': Icons.wifi},
    {'value': 'SECURITE', 'label': 'Sécurité', 'icon': Icons.security},
    {'value': 'FORMATION', 'label': 'Formation', 'icon': Icons.school},
  ];

  @override
  void dispose() {
    _descCtrl.dispose();
    _adresseCtrl.dispose();
    _montantCtrl.dispose();
    super.dispose();
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final repo = DemandeRepository(ApiClient());
      await repo.creerDemande(
        categorie: _categorie,
        description: _descCtrl.text.trim(),
        adresseIntervention: _adresseCtrl.text.trim(),
        urgence: _urgence,
        montant: _montantCtrl.text.isNotEmpty ? double.tryParse(_montantCtrl.text) : null,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande créée avec succès !'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle demande')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Catégorie', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final selected = _categorie == cat['value'];
                  return ChoiceChip(
                    avatar: Icon(cat['icon'] as IconData,
                        size: 18, color: selected ? Colors.white : AppColors.primary),
                    label: Text(cat['label'] as String),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(color: selected ? Colors.white : AppColors.primary),
                    onSelected: (_) => setState(() => _categorie = cat['value'] as String),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description du problème',
                  hintText: 'Décrivez précisément le problème rencontré...',
                  alignLabelWithHint: true,
                ),
                validator: (v) => v!.length >= 10 ? null : 'Description trop courte (10 car. min)',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _adresseCtrl,
                decoration: const InputDecoration(
                  labelText: 'Adresse d\'intervention',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) => v!.isNotEmpty ? null : 'Adresse requise',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montantCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Budget estimé (MAD) — optionnel',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _urgence,
                onChanged: (val) => setState(() => _urgence = val),
                title: const Text('Demande urgente'),
                subtitle: const Text('Le technicien sera notifié en priorité'),
                activeThumbColor: AppColors.accent,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _loading ? null : _soumettre,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Envoyer la demande'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
