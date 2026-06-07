import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../services/registration_service.dart';

class MyRegistrationsScreen extends StatefulWidget {
  const MyRegistrationsScreen({super.key});

  @override
  State<MyRegistrationsScreen> createState() => _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends State<MyRegistrationsScreen> {
  late Future<List<dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = RegistrationService.instance.myRegistrations();
  }

  String formatDate(String date) {
    final d = DateTime.parse(date);
    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/"
        "${d.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
         backgroundColor: const Color.fromRGBO(0, 150, 136, 1), // 🟦 Ta couleur bleue principale
        elevation: 0,
        toolbarHeight: 72, 
        title: const Text('Mes inscriptions'),
        leading: BackButton(onPressed: () => context.go('/events')),
        shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      bottomRight: Radius.circular(24), 
    ),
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
           return const Center(
  child: Text(
    "Aucune inscription",
    style: TextStyle(fontSize: 16, color: Colors.grey),
  ),
);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final item = data[i];
              final event = item;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.event, color: AppColors.primary),
                  title: Text(event['title'] ?? ''),
                  subtitle: Text(
                    "${formatDate(event['date'])} • ${event['location']}",
                  ),
                  trailing: const Icon(Icons.check_circle, color: Colors.green),
                ),
              );
            },
          );
        },
      ),
    );
  }
}