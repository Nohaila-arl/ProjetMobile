import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

class ScheduleRdvScreen extends StatefulWidget {
  final String reservationId;
  const ScheduleRdvScreen({super.key, required this.reservationId});

  @override
  State<ScheduleRdvScreen> createState() => _ScheduleRdvScreenState();
}

class _ScheduleRdvScreenState extends State<ScheduleRdvScreen> {
  ReservationModel? _r;
  DateTime? _rdvDate;
  String _statut = 'en_cours';
  final _reponse = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reponse.dispose(); // ✨ Correction : Toujours libérer les contrôleurs
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await ReservationService.instance
          .getById(int.parse(widget.reservationId));
      if (mounted) {
        setState(() {
          _r = r;
          _statut = r.statut == 'en_attente' ? 'en_cours' : r.statut;
          // Pre-remplir le champ si un message admin existe déjà
          if (r.messageAdmin != null) {
            _reponse.text = r.messageAdmin!;
          }
          // Tenter de parser la date de retrait existante si elle est présente
          if (r.dateRetrait != null) {
            try {
              final parts = r.dateRetrait!.split('/');
              if (parts.length == 3) {
                _rdvDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
              }
            } catch (_) {}
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ReservationService.instance.updateStatut(
        id: int.parse(widget.reservationId),
        statut: _statut,
        dateRetrait: _rdvDate != null
            ? '${_rdvDate!.day.toString().padLeft(2, '0')}/${_rdvDate!.month.toString().padLeft(2, '0')}/${_rdvDate!.year}'
            : null,
        messageAdmin: _reponse.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande mise à jour avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/scolarite/list');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF1F5F9),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final r = _r;
    if (r == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text('Erreur', style: TextStyle(color: Colors.white)),
        ),
        body: const Center(
          child: Text('Demande introuvable', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        ),
      );
    }

    final date = '${r.createdAt.day.toString().padLeft(2, '0')}/${r.createdAt.month.toString().padLeft(2, '0')}/${r.createdAt.year}';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9), // 🎨 Fond d'écran assombri pour le contraste
      
      // 🌟 APP BAR ASSIMÉTRIQUE ET HARMONISÉE COHÉRENTE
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
              context.go('/scolarite/list');
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Traiter la demande',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Espace Secrétariat',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.75),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // 📋 RÉCAPITULATIF DE LA DEMANDE DANS UNE CARTE ÉPURÉE
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demande #${r.id}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Color(0xFFE2E8F0), thickness: 1),
                    const SizedBox(height: 8),
                    if (r.userName != null) _buildSummaryRow('Étudiant', r.userName!),
                    _buildSummaryRow('Type de document', r.typeLabel),
                    _buildSummaryRow('Date d\'envoi', date),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // 🚥 CHOIX DU STATUT
            _buildSectionHeader('Changer le statut', Icons.rule_rounded),
            DropdownButtonFormField<String>(
              value: _statut,
              dropdownColor: Colors.white,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'en_attente', child: Text('En attente', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w500))),
                DropdownMenuItem(value: 'en_cours', child: Text('En cours', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w500))),
                DropdownMenuItem(value: 'termine', child: Text('Terminé / Prêt', style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w500))),
              ],
              onChanged: (v) => setState(() => _statut = v!),
            ),
            
            const SizedBox(height: 20),
            
            // 💬 MESSAGE / INSTRUCTIONS DE L'ADMINISTRATION
            _buildSectionHeader('Note ou réponse destinée à l\'étudiant', Icons.chat_bubble_outline_rounded),
            TextField(
              controller: _reponse,
              maxLines: 4,
              cursorColor: AppColors.primary,
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Ex: Votre attestation est prête. Veuillez vous présenter au bureau 4...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // 📅 SÉLECTION DE LA DATE DE RETRAIT
            _buildSectionHeader('Date de retrait disponible (Optionnel)', Icons.event_available_rounded),
            ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
              ),
              leading: const Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 20),
              title: Text(
                _rdvDate == null
                    ? 'Définir une date de retrait'
                    : '${_rdvDate!.day.toString().padLeft(2, '0')}/${_rdvDate!.month.toString().padLeft(2, '0')}/${_rdvDate!.year}',
                style: TextStyle(
                  color: _rdvDate == null ? const Color(0xFF64748B) : const Color(0xFF0F172A),
                  fontWeight: _rdvDate == null ? FontWeight.w500 : FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF64748B)),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _rdvDate ?? DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime(2027),
                );
                if (d != null) setState(() => _rdvDate = d);
              },
            ),
            
            const SizedBox(height: 36),
            
            // 🚀 BOUTON D'ACTION PRINCIPAL
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'Enregistrer & Notifier l\'étudiant',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.2),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0F172A)),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label : ', style: const TextStyle(color: Color(0xFF475569), fontSize: 13.5, fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(value, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13.5, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}