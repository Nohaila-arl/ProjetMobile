// ─────────────────────────────────────────────────────────────
// painters/route_painter.dart
// CustomPainter : tracé du chemin, marqueur GPS, animations
// ─────────────────────────────────────────────────────────────

import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/graph_data.dart';
import '../models/campus_models.dart';
import '../utils/campus_graph.dart';
import '../utils/campus_theme.dart';

class RoutePainter extends CustomPainter {
  final List<String> path;
  final Offset? gpsPosition;
  final Size contentSize;
  final double animT;
  final double dashOffset;

  static final Map<String, GraphNode> _nm = {
    for (final n in kGraphNodes) n.id: n,
  };

  const RoutePainter({
    required this.path,
    required this.gpsPosition,
    required this.contentSize,
    required this.animT,
    required this.dashOffset,
  });

  // NOTE: node -> point conversion is done in `paint` to keep IDs aligned
  // with the filtered node list; `_pts` helper removed to avoid mismatches.

  void _drawDashedPath(
    Canvas canvas,
    List<Offset> pts,
    Paint paint,
    double dashLen,
    double gapLen,
  ) {
    if (pts.length < 2) return;
    double remaining = dashOffset % (dashLen + gapLen);
    bool drawing = true;
    for (int i = 1; i < pts.length; i++) {
      final seg    = pts[i] - pts[i - 1];
      final segLen = seg.distance;
      if (segLen == 0) continue;
      final dir = seg / segLen;
      double pos = 0;
      while (pos < segLen) {
        final piece = math.min(
          drawing ? dashLen - remaining : gapLen - remaining,
          segLen - pos,
        );
        if (drawing) {
          canvas.drawLine(
            pts[i - 1] + dir * pos,
            pts[i - 1] + dir * (pos + piece),
            paint,
          );
        }
        pos += piece;
        remaining += piece;
        if (drawing && remaining >= dashLen)     { remaining = 0; drawing = false; }
        else if (!drawing && remaining >= gapLen) { remaining = 0; drawing = true;  }
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = contentSize.width, h = contentSize.height;
    // Build node list and corresponding points in the same order
    final nodes = path.map((id) => _nm[id]).whereType<GraphNode>().toList();
    final pts = nodes.map((n) => Offset(n.left * w, n.top * h)).toList();

    if (pts.length >= 2) {
      // Halo
      canvas.drawPath(
        Path()..moveTo(pts[0].dx, pts[0].dy)
              ..let((p) { for (int i = 1; i < pts.length; i++) p.lineTo(pts[i].dx, pts[i].dy); return p; }),
        Paint()
          ..color = AppColors.primary.withOpacity(0.18)
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );

      // Fond blanc
      final fullPath = Path()..moveTo(pts[0].dx, pts[0].dy);
      for (int i = 1; i < pts.length; i++) fullPath.lineTo(pts[i].dx, pts[i].dy);
      canvas.drawPath(
        fullPath,
        Paint()
          ..color = Colors.white.withOpacity(0.9)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );

      // Tirets animés
      _drawDashedPath(
        canvas, pts,
        Paint()
          ..color = AppColors.primary
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
        18, 10,
      );

      // Points de passage (nœuds internes) — use the filtered `nodes` list to
      // keep IDs aligned with `pts` and avoid indexing mismatches.
      for (int i = 1; i < pts.length - 1; i++) {
        if (!nodes[i].id.startsWith('P_')) continue;
        canvas.drawCircle(pts[i], 4, Paint()..color = AppColors.primary..style = PaintingStyle.fill);
        canvas.drawCircle(pts[i], 4, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
      }

      _drawStartMarker(canvas, pts.first);
      _drawDestPin(canvas, pts.last);

      // Marqueur mobile animé
      final pathAnim = PathAnimController.fromNodeIds(path);
      final animPos  = pathAnim.positionAt(animT);
      final ap       = Offset(animPos.dx * w, animPos.dy * h);

      canvas.drawCircle(ap, 11, Paint()..color = AppColors.primary.withOpacity(0.25));
      canvas.drawCircle(ap, 9,  Paint()..color = Colors.white);
      canvas.drawCircle(ap, 7,  Paint()..color = AppColors.primary);

      if (animT < 0.98 && pts.length >= 2) {
        final nT   = (animT + 0.02).clamp(0.0, 1.0);
        final next = pathAnim.positionAt(nT);
        final dir  = (Offset(next.dx * w, next.dy * h) - ap);
        if (dir.distance > 1) {
          final angle = math.atan2(dir.dy, dir.dx);
          canvas.save();
          canvas.translate(ap.dx, ap.dy);
          canvas.rotate(angle);
          canvas.drawPath(
            Path()..moveTo(3, 0)..lineTo(-3, -3)..lineTo(-3, 3)..close(),
            Paint()..color = Colors.white..style = PaintingStyle.fill,
          );
          canvas.restore();
        }
      }
    }

    // Marqueur GPS
    if (gpsPosition != null) {
      final gx = gpsPosition!.dx * w, gy = gpsPosition!.dy * h;
      canvas.drawCircle(Offset(gx, gy), 20, Paint()..color = AppColors.primary.withOpacity(0.15));
      canvas.drawCircle(Offset(gx, gy), 20,
        Paint()..color = AppColors.primary.withOpacity(0.35)..style = PaintingStyle.stroke..strokeWidth = 1.5);
      canvas.drawCircle(Offset(gx, gy), 9,  Paint()..color = Colors.white);
      canvas.drawCircle(Offset(gx, gy), 7,  Paint()..color = AppColors.primary);
    }
  }

  void _drawStartMarker(Canvas canvas, Offset c) {
    const color = Color(0xFF2E7D52);
    canvas.drawCircle(c, 14, Paint()..color = color.withOpacity(0.2));
    canvas.drawCircle(c, 9,  Paint()..color = Colors.white);
    canvas.drawCircle(c, 7,  Paint()..color = color);
    canvas.drawCircle(c, 9,  Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  void _drawDestPin(Canvas canvas, Offset c) {
    const color = Color(0xFFE65100);
    final p = Paint()..color = color..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(c.dx, c.dy - 13), 9, p);
    canvas.drawCircle(Offset(c.dx, c.dy - 13), 4,
      Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 6, c.dy - 13)..lineTo(c.dx + 6, c.dy - 13)
        ..lineTo(c.dx, c.dy + 2)..close(),
      p,
    );
  }

  @override
  bool shouldRepaint(RoutePainter old) =>
      old.animT      != animT      ||
      old.dashOffset != dashOffset ||
      old.path       != path       ||
      old.gpsPosition!= gpsPosition;
}

// Extension utilitaire locale
extension _PathExt on Path {
  Path let(Path Function(Path) fn) => fn(this);
}
