import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

class DemandeDetailScreen extends StatefulWidget {
  final String demandeId;
  const DemandeDetailScreen({super.key, required this.demandeId});

  @override
  State<DemandeDetailScreen> createState() => _DemandeDetailScreenState();
}

class _DemandeDetailScreenState extends State<DemandeDetailScreen> {
  ReservationModel? _r;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ReservationService.instance
          .getById(int.parse(widget.demandeId));
      if (mounted) {
        setState(() {
          _r = r;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'en_attente':
        return AppColors.warning;
      case 'en_cours':
        return AppColors.primary;
      case 'termine':
        return AppColors.success;
      default:
        return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'en_attente':
        return Icons.schedule_outlined;
      case 'en_cours':
        return Icons.autorenew_rounded;
      case 'termine':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.instance.isAdmin;

    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8FAFC),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _r == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text('Détail de la demande', style: TextStyle(color: Colors.white, fontSize: 16)),
          leading: const BackButton(color: Colors.white),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error ?? 'Erreur de chargement', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500)),
          ),
        ),
      );
    }

    final r = _r!;
    final color = _statusColor(r.statut);
    final icon = _statusIcon(r.statut);
    final date =
        '${r.createdAt.day.toString().padLeft(2, '0')}/${r.createdAt.month.toString().padLeft(2, '0')}/${r.createdAt.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        toolbarHeight: 72,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            bottomRight: Radius.circular(24),
          ),
        ),
        leading: BackButton(
          color: Colors.white,
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              context.pop();
            } else {
              context.go('/scolarite/my');
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Détail de la demande',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Suivi de scolarité',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.7),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // 🚥 BANNIÈRE DE STATUT AVANCÉE
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color.withValues(alpha: 0.08), color.withValues(alpha: 0.03)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withValues(alpha: 0.25), width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'État actuel du traitement',
                          style: TextStyle(color: Color(0xFF64748B), fontSize: 11.5, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          r.statusLabel,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color, letterSpacing: 0.2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 📋 BLOC INFORMATION PRINCIPAL
            _Section(
              title: 'Informations document',
              icon: Icons.assignment_outlined,
              children: [
                _InfoItem('Type de pièce', r.typeLabel, isBoldValue: true),
                _InfoItem('Numéro de suivi', '#${r.id}'),
                _InfoItem('Date de création', date),
                if (r.userName != null) _InfoItem('Demandeur', r.userName!),
                if (r.filiere != null) _InfoItem('Filière', r.filiere!),
                if (r.annee != null) _InfoItem('Année universitaire', r.annee!),
                if (r.typeStage != null) _InfoItem('Type de stage', r.typeStage!),
                if (r.semestre != null) _InfoItem('Semestre', r.semestre!),
                if (r.commentaire != null && r.commentaire!.isNotEmpty)
                  _InfoItem('Note étudiant', r.commentaire!, isMultiLine: true),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 📅 BLOC RETRAIT
            _Section(
              title: 'Disponibilité & Retrait',
              icon: Icons.event_available_outlined,
              children: [
                _InfoItem(
                  'Date de retrait', 
                  r.dateRetrait ?? 'En attente de traitement par le secrétariat',
                  accentColor: r.dateRetrait != null ? AppColors.success : const Color(0xFF64748B),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 💬 BLOC RÉPONSE ADMIN
            _Section(
              title: 'Commentaire du secrétariat',
              icon: Icons.maps_home_work_outlined,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    r.messageAdmin ?? 'Aucune remarque ou consigne particulière enregistrée.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: r.messageAdmin == null ? const Color(0xFF94A3B8) : const Color(0xFF334155),
                      fontStyle: r.messageAdmin == null ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ),
              ],
            ),
            
            // 🚀 ACTION ADMIn
            if (isAdmin) ...[
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => context.go('/scolarite/rdv/${r.id}'),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 20),
                  label: const Text(
                    'Traiter cette demande',
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _Section({required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF475569)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isBoldValue;
  final bool isMultiLine;
  final Color? accentColor;

  const _InfoItem(
    this.label, 
    this.value, {
    this.isBoldValue = false,
    this.isMultiLine = false,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  label,
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: (isBoldValue || accentColor != null) ? FontWeight.bold : FontWeight.w600,
                    color: accentColor ?? const Color(0xFF1E293B),
                  ),
                ),
              ),
            ],
          ),
          // Un séparateur léger sous chaque élément sauf s'il s'agit de commentaires ou de listes de fin
          if (label != 'Note étudiant' && label != 'Date de retrait' && label != 'Commentaire du secrétariat') ...[
            const SizedBox(height: 8),
            const Divider(color: Color(0xFFF1F5F9), thickness: 1, height: 1),
          ]
        ],
      ),
    );
  }
}