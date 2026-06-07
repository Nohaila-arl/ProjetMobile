// ─────────────────────────────────────────────────────────────
// providers/map_providers.dart
// Tous les StateNotifier + providers Riverpod de la carte
// ─────────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/locations_data.dart';
import '../models/campus_models.dart';
import '../utils/campus_graph.dart';

// ══════════════════════════════════════════════════════════════
// 1. FILTRE DE CATÉGORIE
// ══════════════════════════════════════════════════════════════

final filterProvider = StateProvider<MarkerCategory>((ref) => MarkerCategory.tous);

// ══════════════════════════════════════════════════════════════
// 2. RECHERCHE (query + sélection + historique)
// ══════════════════════════════════════════════════════════════

class SearchState {
  final String query;
  final CampusLocation? selected;
  final String? selectedRoom;
  final List<String> history;
  final bool showHistory;

  const SearchState({
    this.query = '',
    this.selected,
    this.selectedRoom,
    this.history = const [],
    this.showHistory = false,
  });

  SearchState copyWith({
    String? query,
    CampusLocation? Function()? selected,
    String? Function()? selectedRoom,
    List<String>? history,
    bool? showHistory,
  }) => SearchState(
    query:        query        ?? this.query,
    selected:     selected     != null ? selected()    : this.selected,
    selectedRoom: selectedRoom != null ? selectedRoom() : this.selectedRoom,
    history:      history      ?? this.history,
    showHistory:  showHistory  ?? this.showHistory,
  );
}

class SearchNotifier extends StateNotifier<SearchState> {
  SearchNotifier() : super(const SearchState());

  void updateQuery(String v) {
    CampusLocation? found;
    String? foundRoom;

    if (v.isNotEmpty) {
      final q = v.toLowerCase();
      outer:
      for (final loc in kLocations) {
        if (loc.label.toLowerCase().contains(q) ||
            loc.subtitle.toLowerCase().contains(q) ||
            loc.id.toLowerCase().contains(q)) {
          found = loc;
          break;
        }
        for (final fl in loc.floors) {
          for (final r in fl.rooms) {
            if (r.code.toLowerCase().contains(q) || r.label.toLowerCase().contains(q)) {
              found = loc;
              foundRoom = r.code;
              break outer;
            }
          }
        }
      }
    }

    state = state.copyWith(
      query:        v,
      selected:     () => found,
      selectedRoom: () => foundRoom,
      showHistory:  v.isEmpty && state.showHistory,
    );
  }

  void selectLocation(CampusLocation loc) {
    state = state.copyWith(
      selected:    () => state.selected?.id == loc.id ? null : loc,
      selectedRoom: () => null,
    );
  }

  void clearSelection() {
    state = state.copyWith(
      selected:     () => null,
      selectedRoom: () => null,
    );
  }

  void setShowHistory(bool v) => state = state.copyWith(showHistory: v);

  void submitSearch() {
    final t = state.query.trim();
    if (t.isNotEmpty) _addHistory(t);
    state = state.copyWith(showHistory: false);
  }

  void applyHistory(String term) {
    _addHistory(term);
    updateQuery(term);
    state = state.copyWith(showHistory: false);
  }

  void removeHistory(String term) {
    final h = List<String>.from(state.history)..remove(term);
    state = state.copyWith(history: h);
  }

  void clearHistory() {
    state = state.copyWith(history: [], showHistory: false);
  }

  void _addHistory(String t) {
    final h = List<String>.from(state.history)..remove(t);
    h.insert(0, t);
    if (h.length > 8) h.removeLast();
    state = state.copyWith(history: h);
  }

  // Visibilité d'un marker selon le filtre courant et la recherche
  bool isMarkerVisible(CampusLocation loc, MarkerCategory filter) {
    if (state.selected?.id == loc.id) return true;

    if (state.query.isNotEmpty) {
      final q = state.query.toLowerCase();
      if (loc.label.toLowerCase().contains(q) ||
          loc.subtitle.toLowerCase().contains(q) ||
          loc.id.toLowerCase().contains(q)) return true;
      for (final f in loc.floors) {
        for (final r in f.rooms) {
          if (r.code.toLowerCase().contains(q) || r.label.toLowerCase().contains(q)) return true;
        }
      }
      return false;
    }

    if (filter == MarkerCategory.tous) {
      return loc.category != MarkerCategory.toilettes && loc.category != MarkerCategory.papeterie;
    }
    if (filter == MarkerCategory.services) {
      return loc.category == MarkerCategory.services ||
             loc.category == MarkerCategory.toilettes ||
             loc.category == MarkerCategory.papeterie;
    }
    return loc.category == filter;
  }
}

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>(
  (_) => SearchNotifier(),
);

// ══════════════════════════════════════════════════════════════
// 3. NAVIGATION / ITINÉRAIRE
// ══════════════════════════════════════════════════════════════

class NavState {
  final bool panelOpen;
  final String? fromId;
  final String? toId;
  final List<String>? routePath;
  final bool gpsActive;
  final bool gpsLoading;
  final String? gpsError;
  final Offset? gpsMapPosition;

  const NavState({
    this.panelOpen    = false,
    this.fromId,
    this.toId,
    this.routePath,
    this.gpsActive    = false,
    this.gpsLoading   = false,
    this.gpsError,
    this.gpsMapPosition,
  });

  NavState copyWith({
    bool? panelOpen,
    String? Function()? fromId,
    String? Function()? toId,
    List<String>? Function()? routePath,
    bool? gpsActive,
    bool? gpsLoading,
    String? Function()? gpsError,
    Offset? Function()? gpsMapPosition,
  }) => NavState(
    panelOpen:      panelOpen      ?? this.panelOpen,
    fromId:         fromId         != null ? fromId()         : this.fromId,
    toId:           toId           != null ? toId()           : this.toId,
    routePath:      routePath      != null ? routePath()      : this.routePath,
    gpsActive:      gpsActive      ?? this.gpsActive,
    gpsLoading:     gpsLoading     ?? this.gpsLoading,
    gpsError:       gpsError       != null ? gpsError()       : this.gpsError,
    gpsMapPosition: gpsMapPosition != null ? gpsMapPosition() : this.gpsMapPosition,
  );
}

class NavNotifier extends StateNotifier<NavState> {
  NavNotifier() : super(const NavState());

  Timer? _gpsTimer;

  void togglePanel() => state = state.copyWith(panelOpen: !state.panelOpen);
  void closePanel()  => state = state.copyWith(panelOpen: false);

  void setFrom(String? id) {
    state = state.copyWith(
      fromId: () => id,
      gpsActive: false,
      gpsMapPosition: () => null,
    );
    _gpsTimer?.cancel();
    _computeRoute();
  }

  void setTo(String? id) {
    state = state.copyWith(toId: () => id);
    _computeRoute();
  }

  void _computeRoute() {
    if (state.fromId == null || state.toId == null) return;
    final result = campusGraph.shortestPath(state.fromId!, state.toId!);
    state = state.copyWith(routePath: () => result?.path);
  }

  Future<void> locateMe() async {
    state = state.copyWith(gpsLoading: true, gpsError: () => null);
    try {
      // ── Remplacer par Geolocator en production ──
      await Future.delayed(const Duration(milliseconds: 1200));
      _applyGps(33.49975, -7.62120);
      _startDemoGps();
    } catch (e) {
      state = state.copyWith(gpsLoading: false, gpsError: () => 'Erreur: $e');
    }
  }

  void _applyGps(double lat, double lng) {
    final imgPos = gpsToImagePercent(lat, lng);
    if (imgPos == null) {
      state = state.copyWith(gpsLoading: false, gpsError: () => 'Calibration invalide');
      return;
    }
    final nodeId = campusGraph.closestNodeTo(imgPos.dx, imgPos.dy);
    state = state.copyWith(
      gpsActive:      true,
      gpsLoading:     false,
      gpsMapPosition: () => imgPos,
      fromId:         () => nodeId,
    );
    _computeRoute();
  }

  void _startDemoGps() {
    _gpsTimer?.cancel();
    double lat = 33.49975, lng = -7.62120;
    _gpsTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      lat += (math.Random().nextDouble() - 0.5) * 0.00005;
      lng += (math.Random().nextDouble() - 0.5) * 0.00005;
      _applyGps(lat, lng);
    });
  }

  void clearRoute() {
    _gpsTimer?.cancel();
    state = const NavState();
  }

  @override
  void dispose() {
    _gpsTimer?.cancel();
    super.dispose();
  }
}

final navProvider = StateNotifierProvider<NavNotifier, NavState>(
  (_) => NavNotifier(),
);

// ══════════════════════════════════════════════════════════════
// 4. ANIMATION DU CHEMIN (valeurs tick)
// ══════════════════════════════════════════════════════════════

class RouteAnimState {
  final double pathT;      // 0..1 position du "marqueur mobile"
  final double dashOffset; // décalage des tirets animés

  const RouteAnimState({this.pathT = 0, this.dashOffset = 0});
}

final routeAnimProvider = StateProvider<RouteAnimState>((ref) => const RouteAnimState());
