import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

class NewDemandeScreen extends StatefulWidget {
  const NewDemandeScreen({super.key});

  @override
  State<NewDemandeScreen> createState() => _NewDemandeScreenState();
}

class _NewDemandeScreenState extends State<NewDemandeScreen> {
  String _typeDocument = 'attestation_scolarite';
  final _commentaire = TextEditingController();
  final _anneeCtrl = TextEditingController();
  final _semestreCtrl = TextEditingController();
  
  bool _redirected = false;
  String? _filiere;
  String? _typeStage;
  bool _loading = false;

  final _types = ReservationModel.documentLabels.entries
      .map((e) => {'value': e.key, 'label': e.value})
      .toList();

  final _filieres = ['DEUST', 'LST', 'MST', 'Cycle Ingénieur'];
  final _stages = ['PFA (Stage d\'initiation)', 'PFE (Stage de fin d\'études)'];

  bool get _needsFiliere => [
        'convention_stage',
        'demande_stage',
        'releve_notes',
        'diplome',
        'attestation_reussite'
      ].contains(_typeDocument);

  bool get _needsStage =>
      ['convention_stage', 'demande_stage'].contains(_typeDocument);

  bool get _needsSemestre => _typeDocument == 'releve_notes';

  @override
  void dispose() {
    _commentaire.dispose();
    _anneeCtrl.dispose();
    _semestreCtrl.dispose();
    super.dispose();
  }

  IconData _getIconForType(String value) {
    switch (value) {
      case 'convention_stage':
      case 'demande_stage':
        return Icons.business_center_outlined;
      case 'releve_notes':
        return Icons.grade_outlined;
      case 'diplome':
      case 'attestation_reussite':
        return Icons.school_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await ReservationService.instance.create(
        typeDocument: _typeDocument,
        filiere: _filiere,
        annee: _anneeCtrl.text.trim().isEmpty ? null : _anneeCtrl.text.trim(),
        typeStage: _typeStage,
        semestre: _semestreCtrl.text.trim().isEmpty ? null : _semestreCtrl.text.trim(),
        commentaire: _commentaire.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande envoyée avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go('/scolarite/my');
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
      if (mounted) setState(() => _loading = false);
    }
  }

  // Petit helper pour générer les en-têtes de section stylisés avec icône
  Widget _buildSectionHeader({required IconData icon, required String title, required String subtitle}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF1E293B)),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AuthService.instance.isAdmin) {
      if (!_redirected) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/scolarite/list');
        });
      }
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
              'Nouvelle demande',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Formulaire de scolarité',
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
            
            // 📦 CARTE SECTION 1 : Choix du document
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
                  children: [
                    _buildSectionHeader(
                      icon: Icons.article_outlined,
                      title: 'Type de document',
                      subtitle: 'Choisissez la pièce administrative requise',
                    ),
                    const SizedBox(height: 10),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _types.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, idx) {
                        final t = _types[idx];
                        final isSelected = _typeDocument == t['value'];
                        return InkWell(
                          onTap: () => setState(() {
                            _typeDocument = t['value']!;
                            _filiere = null;
                            _typeStage = null;
                            _semestreCtrl.clear();
                          }),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
                                width: isSelected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getIconForType(t['value']!),
                                  color: isSelected ? AppColors.primary : const Color(0xFF94A3B8),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    t['label']!,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                      color: isSelected ? AppColors.primary : const Color(0xFF334155),
                                    ),
                                  ),
                                ),
                                Radio<String>(
                                  value: t['value']!,
                                  groupValue: _typeDocument,
                                  activeColor: AppColors.primary,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (v) => setState(() => _typeDocument = v!),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 📦 CARTE SECTION 2 : Infos complémentaires
            if (_needsFiliere || _needsStage || _needsSemestre) ...[
              const SizedBox(height: 14),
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
                    children: [
                      _buildSectionHeader(
                        icon: Icons.assignment_ind_outlined,
                        title: 'Détails du cursus',
                        subtitle: 'Informations requises pour ce type de pièce',
                      ),
                      const SizedBox(height: 12),
                      if (_needsFiliere) ...[
                        const Text('Filière', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _filiere,
                          hint: const Text('Choisir votre filière', style: TextStyle(fontSize: 13)),
                          decoration: InputDecoration(
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                          items: _filieres.map((f) => DropdownMenuItem(value: f, child: Text(f, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) => setState(() => _filiere = v),
                        ),
                      ],
                      if (_needsStage) ...[
                        if (_needsFiliere) const SizedBox(height: 14),
                        const Text('Type de stage', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _typeStage,
                          hint: const Text('Sélectionner le type de stage', style: TextStyle(fontSize: 13)),
                          decoration: InputDecoration(
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                          items: _stages.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
                          onChanged: (v) => setState(() => _typeStage = v),
                        ),
                      ],
                      if (_needsSemestre) ...[
                        if (_needsFiliere) const SizedBox(height: 14),
                        const Text('Semestre concerné', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _semestreCtrl,
                          style: const TextStyle(fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'Ex: S1, S3, S5...',
                            fillColor: const Color(0xFFF8FAFC),
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),

            // 📦 CARTE SECTION 3 : Détails optionnels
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
                  children: [
                    _buildSectionHeader(
                      icon: Icons.rate_review_outlined,
                      title: 'Notes & Précisions',
                      subtitle: 'Ajouter des détails complémentaires (optionnel)',
                    ),
                    const SizedBox(height: 12),
                    const Text('Année universitaire', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _anneeCtrl,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Ex: 2025-2026',
                        fillColor: const Color(0xFFF8FAFC),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Commentaire / Précision', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _commentaire,
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Ajoutez une note pour le secrétariat si nécessaire...',
                        fillColor: const Color(0xFFF8FAFC),
                        filled: true,
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 28),
            
            // 🚀 Bouton de validation principal
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Text(
                        'Soumettre la demande',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}