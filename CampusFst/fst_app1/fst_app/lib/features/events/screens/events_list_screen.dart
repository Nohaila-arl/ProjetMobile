import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_animations.dart';
import '../../../shared/widgets/glass_card.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';

class EventsListScreen extends StatefulWidget {
  const EventsListScreen({super.key});

  @override
  State<EventsListScreen> createState() => _EventsListScreenState();
}

class _EventsListScreenState extends State<EventsListScreen> {
  static const _months = [
    'JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUN',
    'JUL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC',
  ];

  @override
  void initState() {
    super.initState();
    EventService.instance.init();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.instance.isAdmin;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Événements',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Actualités & Vie Étudiante',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        actions: [
          if (isAdmin)
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradientVertical,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
              tooltip: 'Créer un événement',
              onPressed: () => context.go('/events/create'),
            ),
          if (!isAdmin)
            IconButton(
              icon: const Icon(Icons.bookmark_outline, color: AppColors.textSecondary),
              onPressed: () => context.go('/events/my-registrations'),
            ),
        ],
      ),
      body: ValueListenableBuilder<bool>(
        valueListenable: EventService.instance.loading,
        builder: (context, isLoading, _) {
          if (isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            );
          }

          return ValueListenableBuilder<String?>(
            valueListenable: EventService.instance.error,
            builder: (context, error, _) {
              if (error != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textMuted),
                        const SizedBox(height: 16),
                        Text(
                          error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => EventService.instance.init(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ValueListenableBuilder<List<EventModel>>(
                valueListenable: EventService.instance.events,
                builder: (context, events, _) {
                  if (events.isEmpty) {
                    return Center(
                      child: FadeSlideIn(
                        child: GlassCard(
                          glowColor: AppColors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.event_outlined, size: 40, color: AppColors.blue.withValues(alpha: 0.5)),
                              const SizedBox(height: 12),
                              const Text(
                                'Aucun événement pour le moment',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                              ),
                              if (isAdmin) ...[
                                const SizedBox(height: 20),
                                ScaleTap(
                                  onTap: () => context.go('/events/create'),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.brandGradient,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.orange.withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.add, color: Colors.white, size: 20),
                                        SizedBox(width: 8),
                                        Text(
                                          'Créer un événement',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(height: 12),
                                const Text(
                                  'Connectez-vous en tant qu\'admin pour publier',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: events.length,
                    itemBuilder: (context, index) {
                      final event = events[index];
                      return FadeSlideIn(
                        index: index,
                        child: _EventCard(
                          event: event,
                          months: _months,
                          onTap: () => context.go('/events/${event.id}'),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => context.go('/events/create'),
              icon: const Icon(Icons.add),
              label: const Text('Nouvel événement'),
            )
          : null,
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;
  final List<String> months;
  final VoidCallback onTap;

  const _EventCard({
    required this.event,
    required this.months,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final day = event.date.day.toString().padLeft(2, '0');
    final month = months[event.date.month - 1];
    final accentColors = [AppColors.orange, AppColors.blue, AppColors.orange, AppColors.blue];
    final accent = accentColors[event.title.hashCode.abs() % accentColors.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 140,
              width: double.infinity,
              child: event.imageUrl != null
                  ? Image.network(
                      event.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imagePlaceholder(accent),
                    )
                  : event.imageBytes != null
                      ? Image.memory(event.imageBytes!, fit: BoxFit.cover, width: double.infinity)
                      : _imagePlaceholder(accent),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: accent.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          day,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: accent),
                        ),
                        Text(
                          month,
                          style: TextStyle(fontSize: 11, color: accent, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                event.location,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(Color accent) {
    return Container(
      color: accent.withValues(alpha: 0.08),
      child: Center(child: Icon(Icons.event, size: 50, color: accent)),
    );
  }
}
