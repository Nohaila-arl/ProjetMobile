// ─────────────────────────────────────────────────────────────
// utils/campus_graph.dart
// Service Dijkstra + calibration GPS
// ─────────────────────────────────────────────────────────────

import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/graph_data.dart';
import '../models/campus_models.dart';

// ── GPS calibration ────────────────────────────────────────────
const _anchor1 = GpsAnchor(33.50050, -7.62150, 0.455, 0.075);
const _anchor2 = GpsAnchor(33.49900, -7.62050, 0.455, 0.800);

Offset? gpsToImagePercent(double lat, double lng) {
  final dLat = _anchor2.lat - _anchor1.lat;
  final dLng = _anchor2.lng - _anchor1.lng;
  if (dLat == 0 && dLng == 0) return null;
  final sT = dLat != 0 ? (_anchor2.top  - _anchor1.top)  / dLat : 0.0;
  final sL = dLng != 0 ? (_anchor2.left - _anchor1.left) / dLng : 0.0;
  return Offset(
    (_anchor1.left + (lng - _anchor1.lng) * sL).clamp(0.0, 1.0),
    (_anchor1.top  + (lat - _anchor1.lat) * sT).clamp(0.0, 1.0),
  );
}

// ── Graphe + Dijkstra ──────────────────────────────────────────
class CampusGraph {
  final Map<String, GraphNode> _nodes = {};
  final Map<String, List<String>> _adj = {};

  CampusGraph() {
    for (final n in kGraphNodes) {
      _nodes[n.id] = n;
      _adj[n.id]   = [];
    }
    for (final e in kGraphEdges) {
      if (_nodes.containsKey(e.a) && _nodes.containsKey(e.b)) {
        _adj[e.a]!.add(e.b);
        _adj[e.b]!.add(e.a);
      }
    }
  }

  double _euclidean(String a, String b) {
    final na = _nodes[a]!, nb = _nodes[b]!;
    return math.sqrt(math.pow(na.left - nb.left, 2) + math.pow(na.top - nb.top, 2));
  }

  DijkstraResult? shortestPath(String start, String end) {
    if (!_nodes.containsKey(start) || !_nodes.containsKey(end)) return null;
    if (start == end) return DijkstraResult([start], 0);

    final dist    = <String, double>{for (final id in _nodes.keys) id: double.infinity};
    final prev    = <String, String?>{for (final id in _nodes.keys) id: null};
    final visited = <String>{};
    dist[start]   = 0;

    // SplayTreeSet comme priority-queue légère
    final pq = SplayTreeSet<MapEntry<double, String>>(
      (a, b) => a.key != b.key ? a.key.compareTo(b.key) : a.value.compareTo(b.value),
    );
    pq.add(MapEntry(0.0, start));

    while (pq.isNotEmpty) {
      final cur = pq.first; pq.remove(cur);
      final u = cur.value;
      if (visited.contains(u)) continue;
      visited.add(u);
      if (u == end) break;

      for (final v in (_adj[u] ?? [])) {
        if (visited.contains(v)) continue;
        final nd = dist[u]! + _euclidean(u, v);
        if (nd < dist[v]!) {
          pq.remove(MapEntry(dist[v]!, v));
          dist[v] = nd;
          prev[v] = u;
          pq.add(MapEntry(nd, v));
        }
      }
    }

    if (dist[end]!.isInfinite) return null;

    final path = <String>[];
    String? cur = end;
    while (cur != null) { path.insert(0, cur); cur = prev[cur]; }
    return DijkstraResult(path, dist[end]!);
  }

  /// Retourne le nœud le plus proche d'une position fractionnaire
  String closestNodeTo(double left, double top) {
    String best = _nodes.keys.first;
    double bestD = double.infinity;
    for (final n in _nodes.values) {
      final d = math.sqrt(math.pow(n.left - left, 2) + math.pow(n.top - top, 2));
      if (d < bestD) { bestD = d; best = n.id; }
    }
    return best;
  }
}

// Singleton global (léger, pas d'état mutable)
final campusGraph = CampusGraph();

// ── Animateur de position sur le chemin ───────────────────────
class PathAnimController {
  final List<Offset> points;
  final List<double> _cumulLen;
  final double totalLen;

  PathAnimController._(this.points, this._cumulLen, this.totalLen);

  factory PathAnimController.fromNodeIds(List<String> ids) {
    final nodeMap = {for (final n in kGraphNodes) n.id: n};
    final pts = ids
        .map((id) => nodeMap[id])
        .whereType<GraphNode>()
        .map((n) => Offset(n.left, n.top))
        .toList();

    if (pts.length < 2) return PathAnimController._(pts, [0.0], 0.0);

    final cumLen = <double>[0.0];
    for (int i = 1; i < pts.length; i++) {
      cumLen.add(cumLen.last + (pts[i] - pts[i - 1]).distance);
    }
    return PathAnimController._(pts, cumLen, cumLen.last);
  }

  Offset positionAt(double t) {
    if (points.isEmpty) return Offset.zero;
    if (points.length == 1) return points[0];
    final target = (t * totalLen).clamp(0.0, totalLen);
    for (int i = 1; i < _cumulLen.length; i++) {
      if (_cumulLen[i] >= target) {
        final segLen = _cumulLen[i] - _cumulLen[i - 1];
        final segT = segLen == 0 ? 0.0 : (target - _cumulLen[i - 1]) / segLen;
        return Offset.lerp(points[i - 1], points[i], segT)!;
      }
    }
    return points.last;
  }
}
