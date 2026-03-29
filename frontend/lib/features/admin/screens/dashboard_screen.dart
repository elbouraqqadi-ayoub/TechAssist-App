import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_event.dart';
import '../../../shared/models/models.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiClient();
  DashboardData? _dashboard;
  List<TechnicienModel> _techniciens = [];
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() => _loading = true);
    try {
      final dashRes = await _api.get(ApiEndpoints.adminDashboard);
      final techRes = await _api.get(ApiEndpoints.adminTechniciens);
      setState(() {
        _dashboard = DashboardData.fromJson(dashRes.data);
        _techniciens = (techRes.data as List).map((e) => TechnicienModel.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration TechAssist'),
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
          : IndexedStack(
              index: _selectedIndex,
              children: [
                _DashboardTab(dashboard: _dashboard),
                _TechnicienTab(techniciens: _techniciens, onRefresh: _charger, api: _api),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Techniciens'),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final DashboardData? dashboard;
  const _DashboardTab({required this.dashboard});

  @override
  Widget build(BuildContext context) {
    if (dashboard == null) return const Center(child: Text('Aucune donnée'));
    final d = dashboard!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vue d\'ensemble', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _KpiCard(title: 'Demandes totales', value: d.totalDemandes.toString(), icon: Icons.list_alt, color: AppColors.primary),
              _KpiCard(title: 'En cours', value: d.demandesEnCours.toString(), icon: Icons.hourglass_top, color: AppColors.warning),
              _KpiCard(title: 'Clients', value: d.totalClients.toString(), icon: Icons.people, color: AppColors.secondary),
              _KpiCard(title: 'Techniciens', value: d.totalTechniciens.toString(), icon: Icons.engineering, color: AppColors.success),
              _KpiCard(
                title: 'Chiffre d\'affaires',
                value: '${d.chiffreAffaires.toStringAsFixed(0)} MAD',
                icon: Icons.payments,
                color: const Color(0xFF7B1FA2),
              ),
              _KpiCard(
                title: 'Satisfaction',
                value: '${d.tauxSatisfaction.toStringAsFixed(1)}/5',
                icon: Icons.star,
                color: Colors.amber.shade700,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _KpiCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _TechnicienTab extends StatelessWidget {
  final List<TechnicienModel> techniciens;
  final VoidCallback onRefresh;
  final ApiClient api;
  const _TechnicienTab({required this.techniciens, required this.onRefresh, required this.api});

  Future<void> _supprimer(BuildContext context, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le technicien ?'),
        content: const Text('Cette action désactivera le compte.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await api.delete('${ApiEndpoints.adminTechniciens}/$id');
        onRefresh();
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur : $e'), backgroundColor: AppColors.error),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: techniciens.length,
      itemBuilder: (ctx, i) {
        final t = techniciens[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text('${t.nom[0]}${t.prenom[0]}',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
            title: Text('${t.nom} ${t.prenom}', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.email, style: const TextStyle(fontSize: 12)),
                if (t.specialites.isNotEmpty)
                  Text(t.specialites.join(' • '),
                      style: const TextStyle(fontSize: 11, color: AppColors.primary)),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(' ${t.noteMoyenne.toStringAsFixed(1)}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ]),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: t.disponible ? AppColors.success.withValues(alpha: 0.15) : AppColors.error.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(t.disponible ? 'Dispo' : 'Occupé',
                          style: TextStyle(
                              fontSize: 10, color: t.disponible ? AppColors.success : AppColors.error,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () => _supprimer(ctx, t.id),
                ),
              ],
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
