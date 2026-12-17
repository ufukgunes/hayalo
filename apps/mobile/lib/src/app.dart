import 'dart:async';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'data/content_catalog.dart';
import 'data/database.dart';
import 'data/links.dart';
import 'data/photo_store.dart';
import 'data/purchases.dart';
import 'data/review.dart';
import 'data/share.dart';
import 'state/app_state.dart';
import 'ui/alive_screen.dart';
import 'ui/art_book.dart';
import 'ui/badges_screen.dart';
import 'ui/camera_view.dart';
import 'ui/clip_maker.dart';
import 'ui/gallery_screen.dart';
import 'ui/map_screen.dart';
import 'ui/onboarding_screen.dart';
import 'ui/parent_screen.dart';
import 'ui/paywall_screen.dart';
import 'ui/player_screen.dart';
import 'ui/profiles_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/theme.dart';
import 'ui/world_screen.dart';

/// Everything loaded before the first frame.
class AppEnvironment {
  const AppEnvironment({
    required this.database,
    required this.content,
    required this.photoStore,
    required this.initialState,
  });

  final AppDatabase database;
  final ContentCatalog content;
  final PhotoStore photoStore;
  final AppState initialState;

  static Future<AppEnvironment> load({
    required AppDatabase database,
    required Directory photoRoot,
    AssetBundle? bundle,
    ContentCatalog? content,
  }) async {
    final catalog = content ?? await ContentCatalog.load(bundle ?? rootBundle);
    return AppEnvironment(
      database: database,
      content: catalog,
      photoStore: PhotoStore(photoRoot),
      initialState: await loadAppState(database, content: catalog),
    );
  }
}

/// The app with its dependencies wired in. Tests pass fakes for the device
/// services ([capture], [narrator]).
class HayaloApp extends StatelessWidget {
  const HayaloApp({
    required this.environment,
    required this.capture,
    required this.processor,
    this.narrator = const SilentNarrator(),
    this.cameraView,
    this.purchases,
    this.requestReview,
    this.clipMaker,
    this.shareFile,
    this.artBookMaker,
    this.openLink,
    this.theme,
    super.key,
  });

  final AppEnvironment environment;
  final PhotoCapture capture;
  final DrawingProcessor processor;
  final Narrator narrator;

  /// Live camera picture for the trace mode; the device camera by default.
  final CameraViewBuilder? cameraView;

  /// The stores; none by default (tests, and until store setup).
  final PurchaseService? purchases;

  /// The store's rating sheet; none by default (tests).
  final ReviewRequest? requestReview;

  /// Renders shareable clips; on this device by default.
  final ClipMaker? clipMaker;

  /// The system share sheet by default.
  final ShareFile? shareFile;

  /// Makes the year-end art book; on this device by default.
  final ArtBookMaker? artBookMaker;

  /// Opens web pages; the device browser by default.
  final OpenLink? openLink;

  /// [hayaloTheme] by default; the store screenshot tool passes one with an
  /// emoji font, which the test renderer lacks.
  final ThemeData? theme;

  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(environment.database),
      contentProvider.overrideWithValue(environment.content),
      photoStoreProvider.overrideWithValue(environment.photoStore),
      initialAppStateProvider.overrideWithValue(environment.initialState),
      photoCaptureProvider.overrideWithValue(capture),
      drawingProcessorProvider.overrideWithValue(processor),
      narratorProvider.overrideWithValue(narrator),
      if (cameraView != null) cameraViewProvider.overrideWithValue(cameraView!),
      if (purchases != null)
        purchaseServiceProvider.overrideWithValue(purchases!),
      if (requestReview != null)
        reviewRequestProvider.overrideWithValue(requestReview!),
      if (clipMaker != null) clipMakerProvider.overrideWithValue(clipMaker!),
      if (shareFile != null) shareFileProvider.overrideWithValue(shareFile!),
      if (artBookMaker != null)
        artBookMakerProvider.overrideWithValue(artBookMaker!),
      if (openLink != null) openLinkProvider.overrideWithValue(openLink!),
      if (theme != null) themeProvider.overrideWithValue(theme!),
    ],
    child: const _HayaloRoot(),
  );
}

class _HayaloRoot extends ConsumerStatefulWidget {
  const _HayaloRoot();

  @override
  ConsumerState<_HayaloRoot> createState() => _HayaloRootState();
}

class _HayaloRootState extends ConsumerState<_HayaloRoot> {
  StreamSubscription<PurchaseUpdate>? _purchases;

  @override
  void initState() {
    super.initState();
    // Whatever the store confirms, wherever it was started, unlocks (or
    // relocks) the lessons.
    _purchases = ref
        .read(purchaseServiceProvider)
        .updates
        .listen(
          (u) => ref
              .read(appProvider.notifier)
              .setEntitlement(
                u.productId,
                active: u.active,
                expiresAt: u.expiresAt,
              ),
        );
  }

  @override
  void dispose() {
    unawaited(_purchases?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(appProvider.select((s) => s.settings.locale));
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ref.watch(themeProvider),
      // Until a language is chosen the device language decides.
      locale: locale == null ? null : Locale(locale),
      // Not `AppLocalizations.localizationsDelegates`: gen-l10n still lists
      // the deprecated flutter_localizations Material/Cupertino delegates,
      // which the material_ui widgets do not look up.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

final themeProvider = Provider<ThemeData>((ref) => hayaloTheme());

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(appProvider, (_, _) => refresh.value++);
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      final app = ref.read(appProvider);
      final location = state.matchedLocation;
      if (!app.settings.onboardingDone) {
        return location == '/onboarding' ? null : '/onboarding';
      }
      if (location == '/onboarding') return '/';
      if (app.activeProfile == null && !location.startsWith('/profiles')) {
        return '/profiles';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/profiles',
        builder: (_, _) => const ProfilesScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => ProfileEditScreen(
              profileId: int.tryParse(state.uri.queryParameters['id'] ?? ''),
              backTo: state.uri.queryParameters['back'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/',
        builder: (_, _) => const MapScreen(),
        routes: [
          GoRoute(
            path: 'lesson/:id',
            builder: (_, state) => LessonPlayerScreen(
              // A new lesson must not reuse the previous player's state.
              key: ValueKey(state.pathParameters['id']),
              lessonId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: 'done/:id',
            builder: (_, state) =>
                LessonDoneScreen(lessonId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'alive/:id',
            builder: (_, state) {
              final id = int.tryParse(state.pathParameters['id']!) ?? -1;
              return AliveScreen(
                key: ValueKey(id),
                artworkId: id,
                fromGallery: state.uri.queryParameters['from'] == 'gallery',
              );
            },
          ),
          GoRoute(path: 'gallery', builder: (_, _) => const GalleryScreen()),
          GoRoute(path: 'badges', builder: (_, _) => const BadgesScreen()),
          GoRoute(
            path: 'world',
            builder: (_, state) => WorldScreen(
              scene: state.uri.queryParameters['scene'] ?? 'ocean',
            ),
          ),
          GoRoute(
            path: 'paywall',
            builder: (_, state) => PaywallScreen(
              then: state.uri.queryParameters['then'] ?? '/',
              firstDrawing: state.uri.queryParameters['first'] == '1',
            ),
          ),
          GoRoute(
            path: 'parent',
            builder: (_, _) => const ParentScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
