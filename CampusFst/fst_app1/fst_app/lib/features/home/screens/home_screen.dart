import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_animations.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../events/models/event_model.dart';
import '../../events/services/event_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _months = [
    'JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUN',
    'JUL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC',
  ];

  static const _quickBookings = [
    _QuickBooking(icon: Icons.menu_book_outlined, label: 'Attestation', color: AppColors.blue),
    _QuickBooking(icon: Icons.work_outline, label: 'Convention stage', color: AppColors.orange),
    _QuickBooking(icon: Icons.badge_outlined, label: 'Carte étudiant', color: AppColors.blue),
    _QuickBooking(icon: Icons.description_outlined, label: 'Relevé de notes', color: AppColors.orange),
  ];

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final isAdmin = AuthService.instance.isAdmin;
    final firstName = user?.name.split(' ').first.toLowerCase() ?? 'étudiant';
    final roleLabel = isAdmin ? 'Administrateur' : 'Étudiant — FST';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeSlideIn(index: 0, child: _buildHeader(context, user, firstName, roleLabel)),
          const SizedBox(height: 32),
          FadeSlideIn(index: 1, child: _buildSectionTitle('Raccourcis')),
          const SizedBox(height: 16),
          FadeSlideIn(index: 2, child: _buildShortcuts(context, isAdmin)),
          const SizedBox(height: 32),
          FadeSlideIn(
            index: 3,
            child: _buildSectionHeader('Événements à venir', () => context.go('/events')),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(index: 4, child: _buildEventsList(context)),
          const SizedBox(height: 32),
          FadeSlideIn(
            index: 5,
            child: _buildSectionHeader('Réservations rapides', () => context.go('/scolarite/new')),
          ),
          const SizedBox(height: 14),
          FadeSlideIn(index: 6, child: _buildQuickBookings(context)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic user, String firstName, String roleLabel) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 700;

        final greeting = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Salut, $firstName ! 👋',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                children: [
                  TextSpan(text: 'Bienvenue sur votre '),
                  TextSpan(
                    text: 'espace campus',
                    style: TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        );

        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary, size: 26),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: PulseBadge(
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: AppColors.error.withValues(alpha: 0.5), blurRadius: 8),
                        ],
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            _profileChip(user, roleLabel, context),
          ],
        );

        if (stacked) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              greeting,
              const SizedBox(height: 16),
              actions,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: greeting),
            actions,
          ],
        );
      },
    );
  }

  Widget _profileChip(dynamic user, String roleLabel, BuildContext context) {
    return ScaleTap(
      onTap: () => context.go('/profile'),
      child: GlassCard(
        glowColor: AppColors.orange,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        borderRadius: 14,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradientVertical,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: AppColors.orange.withValues(alpha: 0.25), blurRadius: 10),
                ],
              ),
              child: Center(
                child: Text(
                  user?.name.substring(0, 1).toUpperCase() ?? 'U',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name.split(' ').first.toLowerCase() ?? 'utilisateur',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(roleLabel, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textPrimary),
    );
  }

  Widget _buildShortcuts(BuildContext context, bool isAdmin) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final items = [
          _ShortcutData(
            icon: Icons.map_outlined,
            label: 'Carte du campus',
            color: AppColors.blue,
            onTap: () => context.go('/map'),
          ),
          _ShortcutData(
            icon: Icons.assignment_outlined,
            label: 'Réserver un service',
            color: AppColors.orange,
            onTap: () => context.go(isAdmin ? '/scolarite/list' : '/scolarite/my'),
          ),
          _ShortcutData(
            icon: Icons.event_outlined,
            label: 'Événements',
            color: AppColors.blue,
            onTap: () => context.go('/events'),
          ),
        ];

        if (constraints.maxWidth < 700) {
          return Column(
            children: items.asMap().entries.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FadeSlideIn(index: e.key, child: _shortcutCard(e.value)),
              );
            }).toList(),
          );
        }

        return Row(
          children: items.asMap().entries.map((e) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: e.key < items.length - 1 ? 14 : 0),
                child: FadeSlideIn(index: e.key, child: _shortcutCard(e.value)),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _shortcutCard(_ShortcutData data) {
    return ScaleTap(
      onTap: data.onTap,
      child: GlassCard(
        glowColor: data.color,
        padding: const EdgeInsets.all(18),
        borderRadius: 16,
        child: Row(
          children: [
            GlowIconBox(icon: data.icon, color: data.color, size: 52),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                data.label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ArrowCircleButton(color: data.color, onTap: data.onTap),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textPrimary),
        ),
        ScaleTap(
          onTap: onTap,
          child: const Text(
            'Voir tout',
            style: TextStyle(fontSize: 13, color: AppColors.orange, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildEventsList(BuildContext context) {
    return ValueListenableBuilder<List<EventModel>>(
      valueListenable: EventService.instance.events,
      builder: (context, events, _) {
        if (events.isEmpty) return _emptyEventsState();

        final sorted = List<EventModel>.from(events)..sort((a, b) => a.date.compareTo(b.date));
        final upcoming = sorted.take(3).toList();

        return Column(
          children: upcoming.asMap().entries.map((e) {
            return FadeSlideIn(
              index: e.key,
              child: _eventCard(e.value, context),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _emptyEventsState() {
    return GlassCard(
      glowColor: AppColors.primary,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_outlined, color: AppColors.textMuted.withValues(alpha: 0.4), size: 28),
          const SizedBox(width: 12),
          const Text(
            'Aucun événement à venir',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(EventModel event, BuildContext context) {
    final day = event.date.day.toString().padLeft(2, '0');
    final month = _months[event.date.month - 1];
    final categories = ['Campus', 'Sport', 'Conférence'];
    final tag = categories[event.title.hashCode.abs() % categories.length];
    final tagColors = {
      'Campus': AppColors.blue,
      'Sport': AppColors.orange,
      'Conférence': AppColors.blue,
    };
    final tagColor = tagColors[tag] ?? AppColors.primary;

    return ScaleTap(
      onTap: () => context.go('/events/${event.id}'),
      child: GlassCard(
        glowColor: tagColor,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: tagColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tagColor.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Text(day, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: tagColor)),
                  Text(month, style: TextStyle(fontSize: 11, color: tagColor, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        '${event.date.hour.toString().padLeft(2, '0')}:${event.date.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.location,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      event.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tagColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(tag, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: tagColor)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickBookings(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 700) {
          return Column(
            children: _quickBookings.asMap().entries.map((e) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FadeSlideIn(index: e.key, child: _quickBookingCard(e.value, context)),
              );
            }).toList(),
          );
        }

        return Row(
          children: _quickBookings.asMap().entries.map((e) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: e.key < _quickBookings.length - 1 ? 14 : 0),
                child: FadeSlideIn(index: e.key, child: _quickBookingCard(e.value, context)),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _quickBookingCard(_QuickBooking item, BuildContext context) {
    return ScaleTap(
      onTap: () => context.go('/scolarite/new'),
      child: GlassCard(
        glowColor: item.color,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlowIconBox(icon: item.icon, color: item.color, size: 44),
            const SizedBox(height: 14),
            Text(
              item.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Disponible',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.green),
                  ),
                ),
                const Spacer(),
                ArrowCircleButton(color: item.color),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickBooking {
  final IconData icon;
  final String label;
  final Color color;
  const _QuickBooking({required this.icon, required this.label, required this.color});
}

class _ShortcutData {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ShortcutData({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}
