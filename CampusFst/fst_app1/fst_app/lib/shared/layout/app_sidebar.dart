import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../widgets/app_animations.dart';
import '../widgets/glass_card.dart';

class AppSidebar extends StatelessWidget {
  final String currentLocation;
  final bool compact;

  const AppSidebar({
    super.key,
    required this.currentLocation,
    this.compact = false,
  });

  int _activeIndex() {
    if (currentLocation.startsWith('/home')) return 0;
    if (currentLocation.startsWith('/map')) return 1;
    if (currentLocation.startsWith('/scolarite')) return 2;
    if (currentLocation.startsWith('/events')) return 3;
    if (currentLocation.startsWith('/profile')) return 4;
    return 0;
  }

  static const _items = [
    _NavItem(route: '/home', icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Accueil'),
    _NavItem(route: '/map', icon: Icons.map_outlined, activeIcon: Icons.map_rounded, label: 'Carte du campus'),
    _NavItem(route: '/scolarite/my', icon: Icons.assignment_outlined, activeIcon: Icons.assignment_rounded, label: 'Demandes'),
    _NavItem(route: '/events', icon: Icons.event_outlined, activeIcon: Icons.event_rounded, label: 'Événements'),
    _NavItem(route: '/profile', icon: Icons.person_outline, activeIcon: Icons.person_rounded, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final active = _activeIndex();
    final width = compact ? 72.0 : 220.0;

    return Container(
      width: width,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          right: BorderSide(color: AppColors.surfaceBorder.withValues(alpha: 0.8)),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.blue.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          FadeSlideIn(index: 0, child: _buildLogo(compact)),
          const SizedBox(height: 32),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
              children: _items.asMap().entries.map((e) {
                return FadeSlideIn(
                  index: e.key + 1,
                  child: _navTile(context, e.value, e.key == active, compact),
                );
              }).toList(),
            ),
          ),
          if (!compact) FadeSlideIn(index: 6, child: _promoCard(context)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildLogo(bool compact) {
    if (compact) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          gradient: AppColors.brandGradientVertical,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: AppColors.orange.withValues(alpha: 0.3), blurRadius: 12),
          ],
        ),
        child: const Icon(Icons.school, color: Colors.white, size: 22),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradientVertical,
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(color: AppColors.orange.withValues(alpha: 0.25), blurRadius: 12),
              ],
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (b) => AppColors.brandGradient.createShader(b),
            child: const Text(
              'CampusFST',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navTile(BuildContext context, _NavItem item, bool isActive, bool compact) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(item.route),
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 0 : 14,
              vertical: compact ? 12 : 11,
            ),
            decoration: BoxDecoration(
              gradient: isActive ? AppColors.brandGradient : null,
              color: isActive ? null : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: compact
                ? Center(
                    child: Icon(
                      isActive ? item.activeIcon : item.icon,
                      color: isActive ? Colors.white : AppColors.textMuted,
                      size: 22,
                    ),
                  )
                : Row(
                    children: [
                      Icon(
                        isActive ? item.activeIcon : item.icon,
                        color: isActive ? Colors.white : AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                            color: isActive ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _promoCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GlassCard(
        glowColor: AppColors.orange,
        padding: const EdgeInsets.all(14),
        borderRadius: 14,
        onTap: () => context.go('/scolarite/new'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.orange.withValues(alpha: 0.2),
                    AppColors.blue.withValues(alpha: 0.15),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.school, color: AppColors.orange, size: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Réussis ton avenir',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Fais tes demandes en ligne',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: ArrowCircleButton(color: AppColors.blue),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
