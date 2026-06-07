import 'package:go_router/go_router.dart';

// AUTH
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';

// HOME
import '../../features/home/screens/home_screen.dart';

// MAP
import '../../features/map/campus_map_page.dart';

// EVENTS
import '../../features/events/screens/events_list_screen.dart';
import '../../features/events/screens/event_detail_screen.dart';
import '../../features/events/screens/create_event_screen.dart';
import '../../features/events/screens/my_registrations_screen.dart';
import '../../features/events/screens/manage_registrations_screen.dart';

// SCOLARITE
import '../../features/scolarite/screens/new_demande_screen.dart';
import '../../features/scolarite/screens/my_demandes_screen.dart';
import '../../features/scolarite/screens/demandes_list_screen.dart';
import '../../features/scolarite/screens/schedule_rdv_screen.dart';
import '../../features/scolarite/screens/demande_detail_screen.dart';

// PROFILE
import '../../features/profile/screens/profile_screen.dart';

// LAYOUT
import '../../shared/layout/main_layout.dart';


final appRouter = GoRouter(
  initialLocation: '/splash',

  routes: [

    // ================= AUTH (sans navbar) =================
    GoRoute(
      path: '/splash',
      builder: (_, __) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (_, __) => const LoginScreen(),
    ),

    // ================= APP AVEC NAVBAR =================
    ShellRoute(
      builder: (context, state, child) {
        return MainLayout(child: child);
      },
      routes: [

        // PROFIL
        GoRoute(
         path: '/profile',
         builder: (_, __) => const ProfileScreen(),
        ),
        // HOME
        GoRoute(
          path: '/home',
          builder: (_, __) => const HomeScreen(),
        ),

        // MAP
        GoRoute(
          path: '/map',
          builder: (_, __) => const CampusMapPage(),
        ),

        // EVENTS
        GoRoute(
          path: '/events',
          builder: (_, __) => const EventsListScreen(),
        ),

        GoRoute(
          path: '/events/create',
          builder: (_, __) => const CreateEventScreen(),
        ),

        GoRoute(
          path: '/events/my-registrations',
          builder: (_, __) => const MyRegistrationsScreen(),
        ),

        GoRoute(
          path: '/events/:id',
          builder: (ctx, state) => EventDetailScreen(
            eventId: state.pathParameters['id']!,
          ),
        ),

        GoRoute(
          path: '/events/:id/registrations',
          builder: (ctx, state) {
            final eventId = state.pathParameters['id']!;
            return ManageRegistrationsScreen(eventId: eventId);
          },
        ),

        GoRoute(
          path: '/events/edit/:id',
          builder: (ctx, state) => CreateEventScreen(
            eventId: state.pathParameters['id'],
          ),
        ),

        // SCOLARITE
        GoRoute(
          path: '/scolarite/my',
          builder: (_, __) => const MyDemandesScreen(),
        ),

        GoRoute(
          path: '/scolarite/new',
          builder: (_, __) => const NewDemandeScreen(),
        ),

        GoRoute(
          path: '/scolarite/list',
          builder: (_, __) => const DemandesListScreen(),
        ),

        GoRoute(
          path: '/scolarite/rdv/:id',
          builder: (ctx, state) => ScheduleRdvScreen(
            reservationId: state.pathParameters['id']!,
          ),
        ),

        GoRoute(
          path: '/scolarite/detail/:id',
          builder: (ctx, state) => DemandeDetailScreen(
            demandeId: state.pathParameters['id']!,
          ),
        ),
      ],
    ),
  ],
);