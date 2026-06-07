// ─────────────────────────────────────────────────────────────
// widgets/popup/location_popup.dart
// Fiche d'un POI : header, salles par étage, CTA
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/campus_models.dart';
import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';

class LocationPopup extends ConsumerWidget {
  const LocationPopup({super.key});

  /// Largeur idéale basée sur le nombre de chips max par étage
  double _computeWidth(BuildContext context, CampusLocation loc) {
    if (loc.floors.isEmpty) return 240.0;

    int maxNormal = 0;
    for (final f in loc.floors) {
      final n = f.rooms.where((r) => !r.isToilette && !r.isPapeterie).length;
      if (n > maxNormal) maxNormal = n;
    }
    if (maxNormal == 0) return 240.0;

    const chipW   = 52.0, gap = 8.0, padH = 28.0, outerH = 32.0;
    final cols    = maxNormal.clamp(2, 5);
    final contentW = cols * chipW + (cols - 1) * gap + padH * 2;
    final totalW  = contentW + outerH * 2;
    return totalW.clamp(240.0, MediaQuery.of(context).size.width * 0.72);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchState = ref.watch(searchProvider);
    final loc = searchState.selected;
    if (loc == null) return const SizedBox.shrink();

    final color   = markerAccentColor(loc);
    final popupW  = _computeWidth(context, loc);
    final screenH = MediaQuery.of(context).size.height;

    return Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:  popupW,
          minWidth:  240,
          maxHeight: screenH * 0.82,
        ),
        child: Container(
          width: popupW,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surfaceBorder),
            boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 28, offset: const Offset(0, 8),
            )],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // ── Header ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(loc.icon, color: color, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(loc.label,
                      style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(loc.subtitle,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ])),
                  GestureDetector(
                    onTap: () => ref.read(searchProvider.notifier).clearSelection(),
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted),
                    ),
                  ),
                ]),
              ),

              // ── Badge catégorie ───────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(categoryIcon(loc.category), size: 12, color: color),
                      const SizedBox(width: 5),
                      Text(categoryLabel(loc.category),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
                    ]),
                  ),
                ]),
              ),

              // ── Salles ────────────────────────────────────────
              if (loc.floors.isNotEmpty) ...[
                const Divider(height: 1, color: AppColors.surfaceBorder),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(children: [
                    const Text('Salles',
                      style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    if (searchState.selectedRoom != null) ...[
                      const SizedBox(width: 8),
                      _HighlightedRoomBadge(code: searchState.selectedRoom!),
                    ],
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...loc.floors.map((f) => _FloorCard(
                        floor:       f,
                        accentColor: color,
                        highlighted: searchState.selectedRoom,
                      )),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ],

              // ── CTA ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.navigation_rounded, color: Colors.white, size: 17),
                      SizedBox(width: 8),
                      Text('Voir le lieu',
                        style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Badge de salle trouvée ────────────────────────────────────
class _HighlightedRoomBadge extends StatelessWidget {
  final String code;
  const _HighlightedRoomBadge({required this.code});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF9C4),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFF9A825)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.search_rounded, size: 11, color: Color(0xFFF57F17)),
      const SizedBox(width: 4),
      Text(code, style: const TextStyle(
        fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFF57F17))),
    ]),
  );
}

// ── Card d'un étage ───────────────────────────────────────────
class _FloorCard extends StatelessWidget {
  final Floor floor;
  final Color accentColor;
  final String? highlighted;

  const _FloorCard({
    required this.floor,
    required this.accentColor,
    this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final normal    = floor.rooms.where((r) => !r.isToilette && !r.isPapeterie).toList();
    final toilettes = floor.rooms.where((r) => r.isToilette).toList();
    final papeterie = floor.rooms.where((r) => r.isPapeterie).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Nom étage
        Text(floor.name,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accentColor)),

        // Chips salles
        if (normal.isNotEmpty) ...[
          const SizedBox(height: 9),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: normal.map((r) {
              final hi = highlighted == r.code;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: hi ? AppColors.warning.withOpacity(0.15) : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hi ? AppColors.warning : AppColors.surfaceBorder,
                    width: hi ? 2.0 : 1.0,
                  ),
                  boxShadow: hi
                    ? [BoxShadow(color: const Color(0xFFF9A825).withOpacity(0.25), blurRadius: 6)]
                    : [],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (hi) ...[
                    const Icon(Icons.search_rounded, size: 11, color: Color(0xFFF57F17)),
                    const SizedBox(width: 4),
                  ],
                  Text(r.code,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: hi ? AppColors.warning : AppColors.textPrimary,
                    )),
                ]),
              );
            }).toList(),
          ),
        ],

        // Toilettes
        if (toilettes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF0097A7).withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF0097A7).withOpacity(0.22)),
            ),
            child: Row(children: [
              const Icon(Icons.wc_rounded, size: 14, color: Color(0xFF0097A7)),
              const SizedBox(width: 6),
              Expanded(child: Text(
                toilettes.map((r) => r.label.replaceAll('Toilettes ', '')).join(' & '),
                style: const TextStyle(
                  fontSize: 11, color: Color(0xFF0097A7), fontWeight: FontWeight.w600))),
              const Text('Couloir', style: TextStyle(fontSize: 10, color: Color(0xFFAAAAAA))),
            ]),
          ),
        ],

        // Papeterie
        if (papeterie.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF8D6E63).withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF8D6E63).withOpacity(0.22)),
            ),
            child: const Row(children: [
              Icon(Icons.print_rounded, size: 14, color: Color(0xFF8D6E63)),
              SizedBox(width: 6),
              Expanded(child: Text('Papeterie — réservé aux profs',
                style: TextStyle(fontSize: 11, color: Color(0xFF8D6E63), fontWeight: FontWeight.w600))),
              Icon(Icons.lock_outline_rounded, size: 13, color: Color(0xFF8D6E63)),
            ]),
          ),
        ],
      ]),
    );
  }
}
