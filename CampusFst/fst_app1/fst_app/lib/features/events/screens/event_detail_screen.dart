import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../models/event_model.dart';
import '../services/event_service.dart';
import '../services/registration_service.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;

  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _loadingAction = false;

  Future<void> _toggleRegistration(EventModel event) async {
    setState(() => _loadingAction = true);

    try {
      if (event.isRegistered) {
        await EventService.instance.unregister(event.id);
      } else {
        await EventService.instance.register(event.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingAction = false);
    }
  }

  Future<void> _confirmDelete(EventModel event) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer l\'événement'),
        content: Text('Voulez-vous vraiment supprimer "${event.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await EventService.instance.delete(event.id);
        if (mounted) context.go('/events');
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = AuthService.instance.isAdmin;

    return ValueListenableBuilder<List<EventModel>>(
      valueListenable: EventService.instance.events,
      builder: (context, _, __) {
        final event = EventService.instance.findById(widget.eventId);

        if (event == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Détail événement')),
            body: const Center(child: Text('Événement introuvable.')),
          );
        }

        final formattedDate = '${event.date.day.toString().padLeft(2, '0')}/'
            '${event.date.month.toString().padLeft(2, '0')}/'
            '${event.date.year} à '
            '${event.date.hour.toString().padLeft(2, '0')}:'
            '${event.date.minute.toString().padLeft(2, '0')}';

        return Scaffold(
appBar: AppBar(
  backgroundColor: const Color.fromRGBO(0, 150, 136, 1), // Même bleu lisse et propre
  elevation: 0,
  toolbarHeight: 72, // Même hauteur pour garder une cohérence visuelle parfaite
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      bottomRight: Radius.circular(24), // L'effet arrondi asymétrique signature
    ),
  ),
  leading: BackButton(
    color: Colors.white,
    onPressed: () {
      if (Navigator.of(context).canPop()) {
        context.pop();
      } else {
        context.go('/events');
      }
    },
  ),
  title: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Text(
        'Détail événement',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        'Informations complètes',
        style: TextStyle(
          fontSize: 11,
          color: Colors.white.withValues(alpha: 0.7),
          fontWeight: FontWeight.w400,
        ),
      ),
    ],
  ),
  actions: isAdmin
      ? [
          IconButton(
  icon: const Icon(Icons.more_vert, color: Colors.white),
  onPressed: () {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text("Modifier"),
            onTap: () {
              Navigator.pop(context);
              context.push('/events/edit/${event.id}');
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Inscriptions"),
            onTap: () {
              Navigator.pop(context);
              context.push('/events/${event.id}/registrations');
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Supprimer"),
            onTap: () {
              Navigator.pop(context);
              _confirmDelete(event);
            },
          ),
        ],
      ),
    );
  },
)
        ]
      : null,
),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // IMAGE
                SizedBox(
                  height: 240,
                  width: double.infinity,
                  child: event.imageUrl != null
                      ? Image.network(
                          event.imageUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.primary.withOpacity(0.12),
                            child: const Icon(Icons.event,
                                size: 80, color: AppColors.primary),
                          ),
                        )
                      : Container(
                          color: AppColors.primary.withOpacity(0.12),
                          child: const Center(
                            child: Icon(Icons.event,
                                size: 80, color: AppColors.primary),
                          ),
                        ),
                ),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _InfoRow(Icons.calendar_today, formattedDate),
                      const SizedBox(height: 8),
                      _InfoRow(Icons.location_on, event.location),
                      const SizedBox(height: 8),
                      _InfoRow(
                        Icons.people,
                        '${event.currentParticipants} / ${event.maxParticipants}',
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        event.description,
                        style: const TextStyle(
                          color: Colors.grey,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // BUTTON USER ONLY
                 if (!isAdmin)
  Padding(
    padding: const EdgeInsets.only(top: 10),
    child: SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: event.isRegistered
              ? const Color.fromARGB(255, 213, 73, 57)
              :const Color.fromRGBO(0, 150, 136, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _loadingAction
            ? null
            : (event.isFull && !event.isRegistered)
                ? null
                : () => _toggleRegistration(event),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _loadingAction
              ? const SizedBox(
                  key: ValueKey("loading"),
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  key: ValueKey("content"),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      event.isRegistered
                          ? Icons.remove_circle_outline
                          : Icons.check_circle_outline,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      event.isRegistered
                          ? 'Se désinscrire'
                          : 'S\'inscrire',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ),
  )
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// INFO ROW WIDGET
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
