// ─────────────────────────────────────────────────────────────
// widgets/map/map_canvas.dart
// Zone de carte interactive (zoom, pan, markers, route)
// ─────────────────────────────────────────────────────────────

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/locations_data.dart';
import '../../models/campus_models.dart';
import '../../painters/route_painter.dart';
import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';
import 'map_marker.dart';

const _mapAsset = 'assets/images/map.png';

class MapCanvas extends ConsumerStatefulWidget {
  const MapCanvas({super.key});

  @override
  ConsumerState<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends ConsumerState<MapCanvas> {
  final TransformationController _transform = TransformationController();
  Offset? _pointerDown;
  Size? _lastVp;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoomBy(double factor) {
    final m = _transform.value.clone()..scale(factor);
    _transform.value = m;
  }

  void _resetView() => _transform.value = Matrix4.identity();

  void _focusOn(CampusLocation loc, Size vp) {
    const s = 2.0;
    _transform.value = Matrix4.identity()
      ..translateByDouble(vp.width / 2 - loc.left * vp.width * s,
                          vp.height / 2 - loc.top * vp.height * s, 0, 1.0)
      ..scaleByDouble(s, s, 1.0, 1.0);
  }

  void _onPointerDown(PointerDownEvent e) => _pointerDown = e.localPosition;

  void _onPointerUp(PointerUpEvent e, Size vp) {
    if (_pointerDown == null) return;
    final moved = (e.localPosition - _pointerDown!).distance;
    _pointerDown = null;
    if (moved > 12) return;

    final px = e.localPosition.dx / vp.width;
    final py = e.localPosition.dy / vp.height;

    CampusLocation? near;
    double minD = double.infinity;
    for (final loc in kLocations) {
      final d = math.sqrt(math.pow(loc.left - px, 2) + math.pow(loc.top - py, 2));
      if (d < minD && d < 0.07) { minD = d; near = loc; }
    }
    if (near != null) {
      ref.read(searchProvider.notifier).selectLocation(near);
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final navState    = ref.watch(navProvider);
    final animState   = ref.watch(routeAnimProvider);
    final filter      = ref.watch(filterProvider);

    // Auto-focus quand une sélection change
    ref.listen<SearchState>(searchProvider, (prev, next) {
      if (next.selected != null && next.selected?.id != prev?.selected?.id && _lastVp != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusOn(next.selected!, _lastVp!);
        });
      }
    });

    return LayoutBuilder(builder: (ctx, c) {
      final vp = Size(c.maxWidth, c.maxHeight);
      _lastVp = vp;

      final hasRoute = navState.routePath != null && navState.routePath!.isNotEmpty;
      final allHidden = kLocations.every(
        (l) => !ref.read(searchProvider.notifier).isMarkerVisible(l, filter),
      );

      return ColoredBox(
        color: AppColors.background,
        child: Stack(children: [
          // ── Carte interactive ────────────────────────────────
          Positioned.fill(
            child: InteractiveViewer(
              transformationController: _transform,
              minScale: 1.0, maxScale: 4.0,
              child: SizedBox(
                width: vp.width, height: vp.height,
                child: Listener(
                  behavior: HitTestBehavior.translucent,
                  onPointerDown: _onPointerDown,
                  onPointerUp: (e) => _onPointerUp(e, vp),
                  child: Stack(clipBehavior: Clip.none, children: [
                    // Image de la carte
                    Positioned.fill(child: Image.asset(_mapAsset, fit: BoxFit.fill)),

                    // Léger overlay dégradé
                    Positioned.fill(child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(0.05),
                            AppColors.background.withOpacity(0.12),
                          ],
                        ),
                      ),
                    )),

                    // Tracé du chemin
                    if (hasRoute || navState.gpsMapPosition != null)
                      Positioned.fill(child: CustomPaint(
                        painter: RoutePainter(
                          path:        navState.routePath ?? [],
                          gpsPosition: navState.gpsMapPosition,
                          contentSize: vp,
                          animT:       animState.pathT,
                          dashOffset:  animState.dashOffset,
                        ),
                      )),

                    // Markers POI
                    ...kLocations.map((loc) {
                      final visible = ref.read(searchProvider.notifier)
                          .isMarkerVisible(loc, filter);
                      final isSel  = searchState.selected?.id == loc.id;
                      final onRoute = navState.routePath?.contains(loc.id) ?? false;
                      final x = loc.left * vp.width, y = loc.top * vp.height;
                      final mW = isSel ? 130.0 : 110.0;

                      return Positioned(
                        left: x - mW / 2,
                        top:  y - (isSel ? 52 : 46),
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: (visible || onRoute) ? 1.0 : 0.0,
                          child: IgnorePointer(
                            ignoring: !(visible || onRoute),
                            child: GestureDetector(
                              onTap: () => ref.read(searchProvider.notifier)
                                  .selectLocation(loc),
                              child: MapMarker(
                                loc:      loc,
                                selected: isSel,
                                onRoute:  onRoute,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ]),
                ),
              ),
            ),
          ),

          // ── Boutons zoom ─────────────────────────────────────
          Positioned(
            right: 12, bottom: 80,
            child: Column(children: [
              _ZoomButton(icon: Icons.add_rounded,                onTap: () => _zoomBy(1.25)),
              const SizedBox(height: 6),
              _ZoomButton(icon: Icons.remove_rounded,             onTap: () => _zoomBy(0.8)),
              const SizedBox(height: 6),
              _ZoomButton(icon: Icons.center_focus_strong_rounded, onTap: _resetView),
            ]),
          ),

          // ── Légende ──────────────────────────────────────────
          const Positioned(
            left: 12, right: 12, bottom: 12,
            child: MapLegend(),
          ),

          // ── Hint tactile quand tout est caché ─────────────────
          if (searchState.selected == null && !hasRoute && allHidden)
            const Positioned(
              top: 14, left: 0, right: 0,
              child: _TapHint(),
            ),
        ]),
      );
    });
  }
}

// ── Bouton zoom ───────────────────────────────────────────────
class _ZoomButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _ZoomButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Icon(icon, size: 19, color: AppColors.textPrimary),
      ),
    ),
  );
}

// ── Légende ───────────────────────────────────────────────────
class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (AppColors.orange, 'Bâtiments'),
      (AppColors.blue,   'Amphis'),
      (AppColors.orange, 'Services'),
      (AppColors.blue,   'Sport'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: items.map((item) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10,
            decoration: BoxDecoration(color: item.$1, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 5),
          Text(item.$2, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        ])).toList(),
      ),
    );
  }
}

// ── Hint ──────────────────────────────────────────────────────
class _TapHint extends StatelessWidget {
  const _TapHint();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.touch_app_rounded, color: AppColors.textSecondary, size: 15),
        SizedBox(width: 6),
        Text('Pincez pour zoomer · Touchez pour explorer',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
      ]),
    ),
  );
}
