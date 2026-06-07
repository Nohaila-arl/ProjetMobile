// ─────────────────────────────────────────────────────────────
// widgets/map/map_marker.dart
// Marker de POI sur la carte (pin + label)
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../../models/campus_models.dart';
import '../../utils/campus_theme.dart';

class MapMarker extends StatelessWidget {
  final CampusLocation loc;
  final bool selected;
  final bool onRoute;

  const MapMarker({
    super.key,
    required this.loc,
    this.selected = false,
    this.onRoute  = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = onRoute ? AppColors.primary : markerAccentColor(loc);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: BoxConstraints(maxWidth: selected ? 130 : 110),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface.withOpacity(0.96),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: (selected || onRoute) ? accent.withOpacity(0.5) : AppColors.surfaceBorder,
            width: (selected || onRoute) ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(selected ? 0.25 : 0.12),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width:  selected ? 28 : 24,
            height: selected ? 28 : 24,
            decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(7)),
            child: Icon(loc.icon, color: Colors.white, size: selected ? 15 : 13),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              loc.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ]),
      ),
      // Petite pointe de pin
      CustomPaint(
        size: const Size(14, 8),
        painter: _PinTipPainter(color: AppColors.surface.withOpacity(0.96)),
      ),
    ]);
  }
}

class _PinTipPainter extends CustomPainter {
  final Color color;
  const _PinTipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 0.35, 0)
        ..lineTo(size.width * 0.65, 0)
        ..lineTo(size.width * 0.5, size.height)
        ..close(),
      Paint()..color = color..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_PinTipPainter old) => old.color != color;
}
