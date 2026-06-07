import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../services/registration_service.dart';

class ManageRegistrationsScreen extends StatefulWidget {
  final String eventId;
  const ManageRegistrationsScreen({super.key, required this.eventId});

  @override
  State<ManageRegistrationsScreen> createState() =>
      _ManageRegistrationsScreenState();
}

class _ManageRegistrationsScreenState
    extends State<ManageRegistrationsScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
     print("EVENT ID = ${widget.eventId}");
    _future = RegistrationService.instance.eventRegistrations(widget.eventId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text('Les inscriptions'),
        backgroundColor: AppColors.admin,
       leading: BackButton(
  onPressed: () {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/events');
    }
  },
),
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Erreur chargement"));
          }

          final data = snapshot.data ?? [];

          if (data.isEmpty) {
            return const Center(child: Text("Aucune inscription"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final event = data[i];
              final user = event['user'];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    )
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),

                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      user['name'][0].toUpperCase(),
                      style: const TextStyle(color: AppColors.primary),
                    ),
                  ),

                  title: Text(
                    user['name'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(user['email']),

               
                ),
              );
            },
          );
        },
      ),
    );
  }
}