// ─────────────────────────────────────────────────────────────
// campus_map_page.dart
// Page principale — orchestre les widgets, gère les animations
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/map_providers.dart';
import 'widgets/map/filter_bar.dart';
import 'widgets/map/map_canvas.dart';
import 'widgets/map/map_header.dart';
import 'widgets/nav/nav_panel.dart';
import 'widgets/popup/location_popup.dart';
import 'widgets/search/search_history_dropdown.dart';
import 'utils/campus_theme.dart';

class CampusMapPage extends ConsumerStatefulWidget {
  const CampusMapPage({super.key});

  @override
  ConsumerState<CampusMapPage> createState() => _CampusMapPageState();
}

class _CampusMapPageState extends ConsumerState<CampusMapPage>
    with TickerProviderStateMixin {
  late AnimationController _pathCtrl;
  late AnimationController _dashCtrl;
  late Animation<double>   _pathT;

  @override
  void initState() {
    super.initState();

    // ── Marqueur mobile (loop 4 s) ────────────────────────────
    _pathCtrl = AnimationController(
      vsync: this, duration: const Duration(seconds: 4),
    )..addListener(() {
      ref.read(routeAnimProvider.notifier).update(
        (s) => RouteAnimState(pathT: _pathT.value, dashOffset: s.dashOffset));
    });
    _pathT = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pathCtrl, curve: Curves.easeInOut));

    // ── Tirets animés (loop 600 ms) ───────────────────────────
    _dashCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600),
    )..repeat()
     ..addListener(() {
       ref.read(routeAnimProvider.notifier).update(
         (s) => RouteAnimState(pathT: s.pathT, dashOffset: _dashCtrl.value * 28));
     });

    // Démarre/arrête l'animation selon la présence d'un chemin
    ref.listenManual(navProvider, (prev, next) {
      final hasRoute = next.routePath != null && next.routePath!.isNotEmpty;
      if (hasRoute) {
        _pathCtrl.reset();
        _pathCtrl.repeat();
      } else {
        _pathCtrl.stop();
        _pathCtrl.reset();
      }
    });
  }

  @override
  void dispose() {
    _pathCtrl.dispose();
    _dashCtrl.dispose();
    super.dispose();
  }

  void _dismissHistory() {
    ref.read(searchProvider.notifier).setShowHistory(false);
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final navState    = ref.watch(navProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        // ── Colonne principale ───────────────────────────────
        Column(children: [
          const MapHeader(),
          const FilterBar(),
          Expanded(
            child: Stack(children: [
              // Carte
              const MapCanvas(),

              // Panneau itinéraire
              if (navState.panelOpen)
                Positioned(
                  top: 10, left: 12, right: 12,
                  child: const NavPanel(),
                ),

              // Fiche POI
              if (searchState.selected != null)
                Positioned(
                  left: 12, bottom: 12,
                  child: const LocationPopup(),
                ),
            ]),
          ),
        ]),

        // ── Overlay + dropdown historique ───────────────────
        if (searchState.showHistory && searchState.history.isNotEmpty) ...[
          Positioned.fill(
            child: GestureDetector(
              onTap: _dismissHistory,
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.black.withOpacity(0.25)),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 100,
            left: 16, right: 16,
            child: Material(
              color: Colors.transparent,
              child: const SearchHistoryDropdown(),
            ),
          ),
        ],
      ]),
    );
  }
}
