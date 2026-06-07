import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/services/auth_service.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/events/services/event_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      debugPrint(details.toString());
    }
  };

  ErrorWidget.builder = (details) => Material(
        color: AppColors.background,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Erreur d\'affichage:\n${details.exceptionAsString()}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error, fontSize: 14),
            ),
          ),
        ),
      );

  try {
    await AuthService.instance.loadSession();
    if (AuthService.instance.currentUser != null) {
      try {
        await EventService.instance.init();
      } catch (_) {
        // Backend indisponible : l'app reste utilisable.
      }
    }
  } catch (e, st) {
    if (kDebugMode) {
      debugPrint('Init session: $e\n$st');
    }
  }

  runApp(const ProviderScope(child: FSTApp()));
}

class FSTApp extends StatelessWidget {
  const FSTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Campus FST',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
