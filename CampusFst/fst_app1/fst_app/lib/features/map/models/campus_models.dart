// ─────────────────────────────────────────────────────────────
// models/campus_models.dart
// Tous les types de données métier (immuables, const-friendly)
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

// ── Catégories de filtres ──────────────────────────────────────
enum MarkerCategory {
  tous,
  amphis,
  services,
  batiments,
  blocs,
  toilettes,
  papeterie,
}

// ── Salle individuelle ─────────────────────────────────────────
class Room {
  final String code;
  final String label;
  final bool isToilette;
  final bool isPapeterie;

  const Room({
    required this.code,
    required this.label,
    this.isToilette = false,
    this.isPapeterie = false,
  });
}

// ── Étage d'un bâtiment ────────────────────────────────────────
class Floor {
  final String name;
  final List<Room> rooms;

  const Floor({required this.name, required this.rooms});
}

// ── Point d'intérêt sur la carte ───────────────────────────────
class CampusLocation {
  final String id;
  final String label;
  final String subtitle;
  final MarkerCategory category;
  final double left;   // fraction 0..1 de la largeur image
  final double top;    // fraction 0..1 de la hauteur image
  final IconData icon;
  final List<Floor> floors;

  const CampusLocation({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.category,
    required this.left,
    required this.top,
    required this.icon,
    this.floors = const [],
  });
}

// ── Nœud du graphe de navigation ──────────────────────────────
class GraphNode {
  final String id;
  final double left;
  final double top;

  const GraphNode({required this.id, required this.left, required this.top});
}

// ── Résultat Dijkstra ──────────────────────────────────────────
class DijkstraResult {
  final List<String> path;
  final double totalDist;

  const DijkstraResult(this.path, this.totalDist);
}

// ── Ancre GPS pour la calibration ─────────────────────────────
class GpsAnchor {
  final double lat, lng, left, top;

  const GpsAnchor(this.lat, this.lng, this.left, this.top);
}
