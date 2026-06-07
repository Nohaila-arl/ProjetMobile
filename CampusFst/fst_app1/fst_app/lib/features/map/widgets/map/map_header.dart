// ─────────────────────────────────────────────────────────────
// widgets/map/map_header.dart
// En-tête : logo, titre, bouton Itinéraire, barre de recherche
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';

class MapHeader extends ConsumerStatefulWidget {
  const MapHeader({super.key});

  @override
  ConsumerState<MapHeader> createState() => _MapHeaderState();
}

class _MapHeaderState extends ConsumerState<MapHeader> {
  final TextEditingController _ctrl  = TextEditingController();
  final FocusNode             _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      final q = ref.read(searchProvider).query;
      if (_focus.hasFocus && q.isEmpty) {
        ref.read(searchProvider.notifier).setShowHistory(true);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _ctrl.clear();
    ref.read(searchProvider.notifier).updateQuery('');
    _focus.unfocus();
  }

  void _submit() {
    ref.read(searchProvider.notifier).submitSearch();
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final navState    = ref.watch(navProvider);
    final navActive   = navState.panelOpen || navState.routePath != null;

    return Container(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(children: [
            // ── Titre + bouton Itinéraire ──────────────────────
            Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradientVertical,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [BoxShadow(color: AppColors.orange.withOpacity(0.25), blurRadius: 8)],
                ),
                child: const Icon(Icons.map_outlined, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Carte du Campus',
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              GestureDetector(
                onTap: () => ref.read(navProvider.notifier).togglePanel(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: navActive ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: navActive ? AppColors.primary : AppColors.surfaceBorder),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.directions_rounded, size: 15,
                      color: navActive ? Colors.white : AppColors.textSecondary),
                    const SizedBox(width: 5),
                    Text('Itinéraire',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: navActive ? Colors.white : AppColors.textSecondary,
                      )),
                  ]),
                ),
              ),
            ]),

            const SizedBox(height: 14),

            // ── Barre de recherche ─────────────────────────────
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.surfaceBorder),
              ),
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                textInputAction: TextInputAction.search,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                onChanged: (v) {
                  ref.read(searchProvider.notifier).updateQuery(v);
                  ref.read(searchProvider.notifier)
                      .setShowHistory(v.isEmpty && _focus.hasFocus);
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: 'Rechercher un lieu, salle…',
                  hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  prefixIcon: GestureDetector(
                    onTap: _submit,
                    child: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                  ),
                  suffixIcon: searchState.query.isNotEmpty
                    ? GestureDetector(
                        onTap: _clear,
                        child: const Icon(Icons.close_rounded, size: 18, color: AppColors.textMuted))
                    : null,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
