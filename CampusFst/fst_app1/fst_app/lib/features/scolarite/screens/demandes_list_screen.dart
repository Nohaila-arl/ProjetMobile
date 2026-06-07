import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

class DemandesListScreen extends StatefulWidget {
  const DemandesListScreen({super.key});

  @override
  State<DemandesListScreen> createState() => _DemandesListScreenState();
}

class _DemandesListScreenState extends State<DemandesListScreen> {
  List<ReservationModel>? _items;
  List<ReservationModel> _filtered = [];
  String? _error;
  bool _loading = true;

  final TextEditingController _searchCtrl = TextEditingController();
  String _filterStatut = '';
  String _filterType   = '';

  // ── Cycle de vie ────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Chargement ──────────────────────────────────────────────────────────────

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final list = await ReservationService.instance.allReservations();
      if (mounted) {
        setState(() { _items = list; _loading = false; });
        _applyFilters();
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

  // ── Filtres ─────────────────────────────────────────────────────────────────

  void _applyFilters() {
    if (_items == null) return;
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _items!.where((r) {
        final matchQ = q.isEmpty ||
            (r.userName ?? '').toLowerCase().contains(q) ||
            r.typeLabel.toLowerCase().contains(q) ||
            r.statusLabel.toLowerCase().contains(q) ||
            r.id.toString().contains(q);
        final matchStatut = _filterStatut.isEmpty || r.statut == _filterStatut;
        final matchType   = _filterType.isEmpty   || r.typeDocument == _filterType;
        return matchQ && matchStatut && matchType;
      }).toList();
    });
  }

  // ── Stats dynamiques ─────────────────────────────────────────────────────────

  int get _total     => _items?.length ?? 0;
  int get _enAttente => _items?.where((r) => r.statut == 'en_attente').length ?? 0;
  int get _enCours   => _items?.where((r) => r.statut == 'en_cours').length   ?? 0;
  int get _termine   => _items?.where((r) => r.statut == 'termine').length    ?? 0;

  List<String> get _presentTypes =>
      _items?.map((r) => r.typeDocument).toSet().toList() ?? [];

  // ── Couleurs statut ──────────────────────────────────────────────────────────

  Color _statusColor(String status) {
    switch (status) {
      case 'en_attente': return AppColors.warning;
      case 'en_cours':   return AppColors.primary;
      case 'termine':    return AppColors.success;
      default:           return Colors.grey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'en_attente': return Icons.hourglass_empty_rounded;
      case 'en_cours':   return Icons.sync_rounded;
      case 'termine':    return Icons.check_circle_outline_rounded;
      default:           return Icons.help_outline;
    }
  }

  // ── Widget : carte stat (grille 2×2) ─────────────────────────────────────────

  Widget _statCard({
    required String label,
    required int value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.18), width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$value',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: color,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: color.withOpacity(0.75),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Widget : section statistiques ────────────────────────────────────────────

  Widget _statsSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre
          Row(
            children: [
              Container(
                width: 4, height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Vue d\'ensemble',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Ligne 1 : Total + En attente
          Row(
            children: [
              _statCard(
                label: 'Total',
                value: _total,
                color: AppColors.primary,
                icon: Icons.inbox_rounded,
              ),
              const SizedBox(width: 10),
              _statCard(
                label: 'En attente',
                value: _enAttente,
                color: AppColors.warning,
                icon: Icons.hourglass_empty_rounded,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Ligne 2 : En cours + Terminées
          Row(
            children: [
              _statCard(
                label: 'En cours',
                value: _enCours,
                color: const Color(0xFF3D8EF0),
                icon: Icons.sync_rounded,
              ),
              const SizedBox(width: 10),
              _statCard(
                label: 'Terminées',
                value: _termine,
                color: AppColors.success,
                icon: Icons.check_circle_outline_rounded,
              ),
            ],
          ),

          // Barre de répartition
          if (_total > 0) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Répartition des statuts',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[600]),
                ),
                Text(
                  '$_total demande${_total > 1 ? 's' : ''}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Row(
                children: [
                  if (_enAttente > 0)
                    Flexible(flex: _enAttente, child: Container(height: 12, color: AppColors.warning)),
                  if (_enCours > 0)
                    Flexible(flex: _enCours, child: Container(height: 12, color: const Color(0xFF3D8EF0))),
                  if (_termine > 0)
                    Flexible(flex: _termine, child: Container(height: 12, color: AppColors.success)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _legendItem(AppColors.warning,          'En attente', _enAttente),
                const SizedBox(width: 14),
                _legendItem(const Color(0xFF3D8EF0),    'En cours',   _enCours),
                const SizedBox(width: 14),
                _legendItem(AppColors.success,          'Terminées',  _termine),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 5),
        Text(
          '$label ($count)',
          style: TextStyle(fontSize: 11, color: Colors.grey[500]),
        ),
      ],
    );
  }

  // ── Widget : recherche + filtres ─────────────────────────────────────────────

  Widget _searchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre section
          Row(
            children: [
              Container(
                width: 4, height: 18,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Demandes reçues',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
              const Spacer(),
              if (_items != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_filtered.length} résultat${_filtered.length > 1 ? 's' : ''}',
                    style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Barre de recherche
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Nom, numéro, type, statut…',
              hintStyle: TextStyle(fontSize: 14, color: Colors.grey[400]),
              prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey[400]),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear, size: 18, color: Colors.grey[400]),
                      onPressed: () { _searchCtrl.clear(); _applyFilters(); },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary.withOpacity(0.4), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Filtres
          Row(
            children: [
              Expanded(
                child: _filterDropdown(
                  hint: 'Tous les statuts',
                  value: _filterStatut.isEmpty ? null : _filterStatut,
                  items: const [
                    DropdownMenuItem(value: 'en_attente', child: Text('En attente')),
                    DropdownMenuItem(value: 'en_cours',   child: Text('En cours')),
                    DropdownMenuItem(value: 'termine',    child: Text('Terminée')),
                  ],
                  onChanged: (v) { setState(() => _filterStatut = v ?? ''); _applyFilters(); },
                  activeColor: AppColors.warning,
                  isActive: _filterStatut.isNotEmpty,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _filterDropdown(
                  hint: 'Tous les types',
                  value: _filterType.isEmpty ? null : _filterType,
                  items: _presentTypes.map((key) => DropdownMenuItem(
                    value: key,
                    child: Text(
                      ReservationModel.documentLabels[key] ?? key,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  )).toList(),
                  onChanged: (v) { setState(() => _filterType = v ?? ''); _applyFilters(); },
                  activeColor: AppColors.primary,
                  isActive: _filterType.isNotEmpty,
                ),
              ),
              if (_filterStatut.isNotEmpty || _filterType.isNotEmpty) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() { _filterStatut = ''; _filterType = ''; });
                    _applyFilters();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Icon(Icons.filter_alt_off, size: 18, color: Colors.red[400]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown({
    required String hint,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    required bool isActive,
    required Color activeColor,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? activeColor.withOpacity(0.07) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? activeColor.withOpacity(0.4) : Colors.grey[200]!,
          width: isActive ? 1.5 : 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(hint, style: TextStyle(fontSize: 13, color: Colors.grey[500])),
          style: TextStyle(fontSize: 13, color: isActive ? activeColor : Colors.black87),
          icon: Icon(Icons.keyboard_arrow_down, size: 18,
              color: isActive ? activeColor : Colors.grey[400]),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Widget : état vide ────────────────────────────────────────────────────────

  Widget _emptyFiltered() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.search_off_rounded, size: 36, color: Colors.grey[300]),
          ),
          const SizedBox(height: 16),
          Text('Aucun résultat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.grey[500])),
          const SizedBox(height: 6),
          Text('Essaye un autre terme ou filtre',
              style: TextStyle(fontSize: 13, color: Colors.grey[400])),
        ],
      ),
    );
  }

  // ── Widget : card demande ─────────────────────────────────────────────────────

  Widget _demandeCard(ReservationModel r) {
    final color = _statusColor(r.statut);
    final icon  = _statusIcon(r.statut);
    final date  = '${r.createdAt.day.toString().padLeft(2, '0')}/'
                  '${r.createdAt.month.toString().padLeft(2, '0')}/'
                  '${r.createdAt.year}';
    final initials = (r.userName ?? 'E')
        .trim()
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.go('/scolarite/detail/${r.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar initiales
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Infos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom + numéro
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.userName ?? 'Étudiant',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '#${r.id}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Type document
                    Text(
                      r.typeLabel,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Statut badge + date
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(icon, size: 11, color: color),
                              const SizedBox(width: 4),
                              Text(
                                r.statusLabel,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.calendar_today_outlined, size: 11, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                        ),
                        const SizedBox(width: 6),
                        Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey[300]),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build principal ──────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        elevation: 0,
        toolbarHeight: 72,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Demandes reçues',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 3),
            Text(
              'Secrétariat & Scolarité',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text(_error!, textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _load,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: CustomScrollView(
                    slivers: [
                      // Stats
                      SliverToBoxAdapter(child: _statsSection()),

                      // Séparateur
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                          child: Divider(color: Colors.grey[200], height: 1),
                        ),
                      ),

                      // Recherche + filtres
                      SliverToBoxAdapter(child: _searchAndFilters()),
                      const SliverToBoxAdapter(child: SizedBox(height: 12)),

                      // Liste ou état vide
                      _filtered.isEmpty
                          ? SliverFillRemaining(
                              hasScrollBody: false,
                              child: _emptyFiltered(),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (_, i) => _demandeCard(_filtered[i]),
                                  childCount: _filtered.length,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
    );
  }
}