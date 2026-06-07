# 📦 campus_map — Feature Module

Architecture refactorisée avec **Riverpod** + widgets séparés.
Zéro dépendance externe sauf `flutter_riverpod`.

---

## Structure des fichiers

```
campus_map/
├── campus_map.dart            ← barrel export (1 seul import)
├── campus_map_page.dart       ← page principale (ConsumerStatefulWidget)
│
├── models/
│   └── campus_models.dart     ← CampusLocation, Floor, Room, GraphNode…
│
├── data/
│   ├── locations_data.dart    ← liste kLocations + kFilterCategories
│   └── graph_data.dart        ← kGraphNodes + kGraphEdges
│
├── providers/
│   └── map_providers.dart     ← filterProvider, searchProvider,
│                                 navProvider, routeAnimProvider
│
├── utils/
│   ├── campus_theme.dart      ← AppColors, categoryColor/Label/Icon,
│   │                             markerAccentColor
│   └── campus_graph.dart      ← CampusGraph (Dijkstra), gpsToImagePercent,
│                                 PathAnimController
│
├── painters/
│   └── route_painter.dart     ← CustomPainter du tracé
│
└── widgets/
    ├── map/
    │   ├── map_canvas.dart    ← InteractiveViewer + markers + painter
    │   ├── map_header.dart    ← barre de recherche + bouton Itinéraire
    │   ├── map_marker.dart    ← chip + pointe de pin
    │   └── filter_bar.dart    ← chips de filtre horizontaux
    ├── nav/
    │   └── nav_panel.dart     ← panneau From/To + GPS
    ├── popup/
    │   └── location_popup.dart ← fiche POI avec étages/salles
    └── search/
        └── search_history_dropdown.dart
```

---

## Intégration (3 étapes)

### 1. Dépendance `pubspec.yaml`

```yaml
dependencies:
  flutter_riverpod: ^2.5.1
```

### 2. Wrapper ProviderScope (dans votre `main.dart` existant)

```dart
void main() {
  runApp(
    const ProviderScope(   // ← obligatoire pour Riverpod
      child: MyApp(),
    ),
  );
}
```

### 3. Utilisation dans votre bottom nav / router

```dart
import 'package:votre_app/features/campus_map/campus_map.dart';

// Dans votre IndexedStack / Navigator :
const CampusMapPage()
```

---

## Remplacement AppColors

Le fichier `utils/campus_theme.dart` contient une copie locale de `AppColors`.
Si vous voulez utiliser votre propre `AppColors` :

1. Supprimez la définition `abstract class AppColors` dans `campus_theme.dart`
2. Ajoutez en haut : `import '../../../core/theme/app_theme.dart';`

---

## Activer le vrai GPS (production)

Dans `providers/map_providers.dart`, méthode `locateMe()` :

```dart
// Remplacer le Future.delayed par :
import 'package:geolocator/geolocator.dart';

Future<void> locateMe() async {
  state = state.copyWith(gpsLoading: true, gpsError: () => null);
  try {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Service GPS désactivé');

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) {
      throw Exception('Permission GPS refusée définitivement');
    }

    final pos = await Geolocator.getCurrentPosition();
    _applyGps(pos.latitude, pos.longitude);
    _startRealtimeGps(); // stream Geolocator.getPositionStream(...)
  } catch (e) {
    state = state.copyWith(gpsLoading: false, gpsError: () => 'Erreur: $e');
  }
}
```

---

## Providers disponibles

| Provider | Type | Rôle |
|---|---|---|
| `filterProvider` | `StateProvider<MarkerCategory>` | Catégorie active |
| `searchProvider` | `StateNotifierProvider<SearchNotifier, SearchState>` | Query, sélection, historique |
| `navProvider` | `StateNotifierProvider<NavNotifier, NavState>` | Itinéraire, GPS |
| `routeAnimProvider` | `StateProvider<RouteAnimState>` | Valeurs tick animation |
