// ─────────────────────────────────────────────────────────────
// widgets/nav/nav_panel.dart
// Panneau Itinéraire (From / To + GPS + status)
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/locations_data.dart';
import '../../models/campus_models.dart';
import '../../providers/map_providers.dart';
import '../../utils/campus_theme.dart';

class NavPanel extends ConsumerWidget {
  const NavPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav     = ref.watch(navProvider);
    final notifier = ref.read(navProvider.notifier);

    final items = kLocations.map((l) => DropdownMenuItem<String>(
      value: l.id,
      child: Row(children: [
        Icon(l.icon, size: 14, color: categoryColor(l.category)),
        const SizedBox(width: 6),
        Text(l.label, style: const TextStyle(fontSize: 13)),
      ]),
    )).toList();

    final routeFound = nav.routePath != null && nav.routePath!.isNotEmpty;
    final routeNotFound = nav.fromId != null && nav.toId != null
        && nav.routePath == null && !nav.gpsLoading;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.surfaceBorder),
          boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 6),
          )],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // ── En-tête ─────────────────────────────────────────
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.blue]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            const Text('Itinéraire',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
            const Spacer(),
            if (nav.fromId != null || nav.toId != null)
              GestureDetector(
                onTap: notifier.clearRoute,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Effacer',
                    style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: notifier.closePanel,
              child: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
            ),
          ]),

          const SizedBox(height: 14),

          // ── Champ Départ + bouton GPS ──────────────────────
          Row(children: [
            _GpsButton(
              gpsActive:  nav.gpsActive,
              gpsLoading: nav.gpsLoading,
              hasError:   nav.gpsError != null,
              onTap: nav.gpsLoading ? null : notifier.locateMe,
            ),
            const SizedBox(width: 10),
            Expanded(child: _DropdownBox(
              icon: Icons.radio_button_checked_rounded,
              iconColor: const Color(0xFF2E7D52),
              child: nav.gpsActive
                ? Row(children: [
                    const Icon(Icons.gps_fixed_rounded, size: 13, color: AppColors.primary),
                    const SizedBox(width: 5),
                    const Expanded(child: Text('Ma position (GPS)',
                      style: TextStyle(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600))),
                    GestureDetector(
                      onTap: () => notifier.setFrom(null),
                      child: const Icon(Icons.close_rounded, size: 15, color: Color(0xFFAAAAAA))),
                  ])
                : DropdownButtonHideUnderline(child: DropdownButton<String>(
                    value: nav.fromId,
                    hint: const Text('Départ',
                      style: TextStyle(fontSize: 13, color: Color(0xFFBBBBBB))),
                    isExpanded: true,
                    items: items,
                    onChanged: notifier.setFrom,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
                  )),
            )),
          ]),

          // Erreur GPS
          if (nav.gpsError != null)
            Padding(
              padding: const EdgeInsets.only(left: 52, top: 4),
              child: Row(children: [
                const Icon(Icons.warning_amber_rounded, size: 12, color: Colors.red),
                const SizedBox(width: 4),
                Expanded(child: Text(nav.gpsError!,
                  style: const TextStyle(color: Colors.red, fontSize: 11))),
              ]),
            ),

          // Séparateur
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 52),
            child: Row(children: [
              Expanded(child: Container(height: 1, color: const Color(0xFFEEEEEE))),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: const Icon(Icons.swap_vert_rounded, size: 18, color: Color(0xFFCCCCCC)),
              ),
              Expanded(child: Container(height: 1, color: const Color(0xFFEEEEEE))),
            ]),
          ),

          // ── Champ Destination ─────────────────────────────
          Row(children: [
            const SizedBox(width: 52),
            Expanded(child: _DropdownBox(
              icon: Icons.location_on_rounded,
              iconColor: const Color(0xFFE65100),
              child: DropdownButtonHideUnderline(child: DropdownButton<String>(
                value: nav.toId,
                hint: const Text('Destination',
                  style: TextStyle(fontSize: 13, color: Color(0xFFBBBBBB))),
                isExpanded: true,
                items: items,
                onChanged: notifier.setTo,
                style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A2E)),
              )),
            )),
          ]),

          const SizedBox(height: 12),

          // ── Statut du chemin ──────────────────────────────
          if (routeFound) _StatusBanner(
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF2E7D52),
            text: 'Itinéraire · ${nav.routePath!.length - 1} étapes',
          ),
          if (routeNotFound) const _StatusBanner(
            icon: Icons.warning_amber_rounded,
            color: Colors.red,
            text: 'Aucun chemin trouvé.',
          ),

          // ── Bouton "Utiliser GPS" ─────────────────────────
          if (!nav.gpsActive && !nav.gpsLoading) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: notifier.locateMe,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.secondary]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.my_location_rounded, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text('Utiliser ma position GPS',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                ]),
              ),
            ),
          ],

          if (nav.gpsLoading) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                SizedBox(width: 16, height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                SizedBox(width: 8),
                Text('Localisation…',
                  style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
              ]),
            ),
          ],

          // ── Badge GPS temps réel ──────────────────────────
          if (nav.gpsActive && !nav.gpsLoading)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(children: [
                  Icon(Icons.sensors_rounded, size: 13, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text('Mise à jour GPS en temps réel',
                    style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w600)),
                  Spacer(),
                  _PulsingDot(),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

// ── Bouton GPS ────────────────────────────────────────────────
class _GpsButton extends StatelessWidget {
  final bool gpsActive, gpsLoading, hasError;
  final VoidCallback? onTap;

  const _GpsButton({
    required this.gpsActive,
    required this.gpsLoading,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 42, height: 42,
      decoration: BoxDecoration(
        gradient: gpsActive
          ? const LinearGradient(colors: [AppColors.primary, AppColors.secondary])
          : null,
        color: gpsActive ? null : (hasError ? Colors.red.shade50 : const Color(0xFFF0F4FF)),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: gpsActive
            ? AppColors.primary
            : (hasError ? Colors.red.shade200 : const Color(0xFFCDD5FF)),
          width: 1.5,
        ),
      ),
      child: gpsLoading
        ? const Padding(
            padding: EdgeInsets.all(11),
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
        : Icon(Icons.my_location_rounded, size: 18,
            color: gpsActive ? Colors.white : (hasError ? Colors.red : AppColors.primary)),
    ),
  );
}

// ── Dropdown box ──────────────────────────────────────────────
class _DropdownBox extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Widget child;

  const _DropdownBox({
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.surfaceLight,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.surfaceBorder),
    ),
    child: Row(children: [
      Icon(icon, size: 15, color: iconColor),
      const SizedBox(width: 8),
      Expanded(child: child),
    ]),
  );
}

// ── Bannière de statut ────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _StatusBanner({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.07),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(children: [
      Icon(icon, color: color, size: 16),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
    ]),
  );
}

// ── Point pulsant ─────────────────────────────────────────────
class _PulsingDot extends StatefulWidget {
  const _PulsingDot();
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) => Container(
      width: 8, height: 8,
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.4 + 0.6 * _c.value),
        shape: BoxShape.circle,
      ),
    ),
  );
}
