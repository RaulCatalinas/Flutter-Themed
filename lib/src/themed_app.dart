import 'package:material_ui/material_ui.dart'
    show
        Action,
        AnimationStyle,
        BackButtonDispatcher,
        BuildContext,
        Color,
        Curve,
        GenerateAppTitle,
        GlobalKey,
        Intent,
        InitialRouteListFactory,
        Locale,
        LocaleListResolutionCallback,
        LocaleResolutionCallback,
        LocalizationsDelegate,
        MaterialApp,
        NavigationNotification,
        NavigatorObserver,
        NavigatorState,
        NotificationListenerCallback,
        RouteFactory,
        RouteInformationParser,
        RouteInformationProvider,
        RouterConfig,
        RouterDelegate,
        ScaffoldMessengerState,
        ScrollBehavior,
        ShortcutActivator,
        StatelessWidget,
        ThemeData,
        TransitionBuilder,
        ValueListenableBuilder,
        Widget,
        WidgetBuilder,
        kThemeAnimationDuration,
        Curves;

import 'flutter_themed.dart' show Themed;

/// A theme-aware replacement for [MaterialApp].
///
/// ThemedApp listens to [Themed] and automatically applies the active theme
/// whenever it changes.
///
/// Theme configuration and selection are managed by [Themed].
///
/// **Important:** Theme-related parameters such as [MaterialApp.theme],
/// [MaterialApp.darkTheme] and [MaterialApp.themeMode] are managed internally
/// and cannot be configured directly.
///
/// ## Standard usage
/// ```dart
/// ThemedApp(
///   title: 'My App',
///   home: HomePage(),
/// )
/// ```
///
/// ## Router usage
/// ```dart
/// ThemedApp.router(
///   title: 'My App',
///   routerConfig: myRouter,
/// )
/// ```
class ThemedApp extends StatelessWidget {
  // ─── Shared parameters ────────────────────────────────────────────────────

  /// The title of the application.
  final String? title;

  /// Optional font family to apply to all text in the active theme.
  ///
  /// This overrides the font family defined by the active theme.
  final String? fontFamily;

  /// The color used by the operating system to represent the application.
  final Color? color;

  /// A callback that generates the application title.
  final GenerateAppTitle? onGenerateTitle;

  /// A callback invoked when a navigation notification is received.
  final NotificationListenerCallback<NavigationNotification>?
  onNavigationNotification;

  /// A builder that can wrap the app's widgets.
  final TransitionBuilder? builder;

  /// The locale for this app.
  final Locale? locale;

  /// The delegates for this app's localization.
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Resolves the locale from the list of preferred locales.
  final LocaleListResolutionCallback? localeListResolutionCallback;

  /// Resolves the locale when the preferred locale cannot be supported.
  final LocaleResolutionCallback? localeResolutionCallback;

  /// The list of locales that this app supports.
  final Iterable<Locale> supportedLocales;

  /// Whether to show the material grid in debug mode.
  final bool debugShowMaterialGrid;

  /// Whether to show the performance overlay.
  final bool showPerformanceOverlay;

  /// Whether to checkerboard raster cache images.
  final bool checkerboardRasterCacheImages;

  /// Whether to checkerboard offscreen layers.
  final bool checkerboardOffscreenLayers;

  /// Whether to show the semantics debugger.
  final bool showSemanticsDebugger;

  /// Whether to show the debug banner in debug mode.
  final bool debugShowCheckedModeBanner;

  /// The default shortcuts for the application.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// The default actions for the application.
  final Map<Type, Action<Intent>>? actions;

  /// The restoration scope identifier for the application.
  final String? restorationScopeId;

  /// The scroll behavior for the application.
  final ScrollBehavior? scrollBehavior;

  /// The duration of theme transition animations.
  final Duration themeAnimationDuration;

  /// The curve used by theme transition animations.
  final Curve themeAnimationCurve;

  /// The animation style used by theme transitions.
  final AnimationStyle? themeAnimationStyle;

  // ─── Standard constructor parameters ─────────────────────────────────────

  /// The navigator key for the application's root navigator.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The scaffold messenger key for the application.
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;

  /// The widget for the default route of the app.
  final Widget? home;

  /// The application's top-level routing table.
  final Map<String, WidgetBuilder> routes;

  /// The name of the first route to show.
  final String? initialRoute;

  /// The route generator callback for when [routes] doesn't contain a route.
  final RouteFactory? onGenerateRoute;

  /// Generates the initial route stack.
  final InitialRouteListFactory? onGenerateInitialRoutes;

  /// Called when [onGenerateRoute] fails to generate a route.
  final RouteFactory? onUnknownRoute;

  /// The list of observers for the application's navigator.
  final List<NavigatorObserver> navigatorObservers;

  // ─── Router constructor parameters ───────────────────────────────────────

  /// The dispatcher for handling the Android back button.
  final BackButtonDispatcher? backButtonDispatcher;

  /// The router configuration for use with [MaterialApp.router].
  ///
  /// Accepts any [RouterConfig] implementation, including go_router.
  final RouterConfig<Object>? routerConfig;

  /// The route information parser for use with [MaterialApp.router].
  final RouteInformationParser<Object>? routeInformationParser;

  /// The router delegate for use with [MaterialApp.router].
  final RouterDelegate<Object>? routerDelegate;

  /// The route information provider for use with [MaterialApp.router].
  final RouteInformationProvider? routeInformationProvider;

  // ─── Internal flag ────────────────────────────────────────────────────────

  final bool _isRouter;

  // ─── Standard constructor ─────────────────────────────────────────────────

  const ThemedApp({
    super.key,
    this.title = '',
    this.fontFamily,
    this.color,
    this.onGenerateTitle,
    this.onNavigationNotification,
    this.navigatorKey,
    this.scaffoldMessengerKey,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
    this.themeAnimationDuration = kThemeAnimationDuration,
    this.themeAnimationCurve = Curves.linear,
    this.themeAnimationStyle,
  }) : _isRouter = false,
       backButtonDispatcher = null,
       routerConfig = null,
       routeInformationParser = null,
       routerDelegate = null,
       routeInformationProvider = null;

  // ─── Router constructor ───────────────────────────────────────────────────

  /// A theme-aware replacement for [MaterialApp.router].
  ///
  /// Accepts any [RouterConfig] implementation, including go_router and
  /// auto_route.
  ///
  /// This package has no dependency on any routing package.
  ///
  /// ```dart
  /// ThemedApp.router(
  ///   title: 'My App',
  ///   routerConfig: myRouter,
  /// )
  /// ```
  const ThemedApp.router({
    super.key,
    this.title,
    this.fontFamily,
    this.color,
    this.onGenerateTitle,
    this.onNavigationNotification,
    this.scaffoldMessengerKey,
    this.backButtonDispatcher,
    this.routerConfig,
    this.routeInformationParser,
    this.routerDelegate,
    this.routeInformationProvider,
    this.builder,
    this.locale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.actions,
    this.restorationScopeId,
    this.scrollBehavior,
    this.themeAnimationDuration = kThemeAnimationDuration,
    this.themeAnimationCurve = Curves.linear,
    this.themeAnimationStyle,
  }) : _isRouter = true,
       navigatorKey = null,
       home = null,
       routes = const <String, WidgetBuilder>{},
       initialRoute = null,
       onGenerateRoute = null,
       onGenerateInitialRoutes = null,
       onUnknownRoute = null,
       navigatorObservers = const <NavigatorObserver>[];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeData>(
      valueListenable: Themed.instance.themeNotifier,
      builder: (context, theme, _) {
        final resolvedTheme = theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamily: fontFamily),
        );

        if (_isRouter) {
          return MaterialApp.router(
            title: title,
            onGenerateTitle: onGenerateTitle,
            onNavigationNotification: onNavigationNotification,
            color: color,
            theme: resolvedTheme,
            scaffoldMessengerKey: scaffoldMessengerKey,
            routerConfig: routerConfig,
            routeInformationParser: routeInformationParser,
            routerDelegate: routerDelegate,
            routeInformationProvider: routeInformationProvider,
            backButtonDispatcher: backButtonDispatcher,
            builder: builder,
            locale: locale,
            localizationsDelegates: localizationsDelegates,
            localeListResolutionCallback: localeListResolutionCallback,
            localeResolutionCallback: localeResolutionCallback,
            supportedLocales: supportedLocales,
            debugShowMaterialGrid: debugShowMaterialGrid,
            showPerformanceOverlay: showPerformanceOverlay,
            checkerboardRasterCacheImages: checkerboardRasterCacheImages,
            checkerboardOffscreenLayers: checkerboardOffscreenLayers,
            showSemanticsDebugger: showSemanticsDebugger,
            debugShowCheckedModeBanner: debugShowCheckedModeBanner,
            shortcuts: shortcuts,
            actions: actions,
            restorationScopeId: restorationScopeId,
            scrollBehavior: scrollBehavior,
            themeAnimationDuration: themeAnimationDuration,
            themeAnimationCurve: themeAnimationCurve,
            themeAnimationStyle: themeAnimationStyle,
          );
        }

        return MaterialApp(
          title: title,
          onGenerateTitle: onGenerateTitle,
          onNavigationNotification: onNavigationNotification,
          color: color,
          theme: resolvedTheme,
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: scaffoldMessengerKey,
          home: home,
          routes: routes,
          initialRoute: initialRoute,
          onGenerateRoute: onGenerateRoute,
          onGenerateInitialRoutes: onGenerateInitialRoutes,
          onUnknownRoute: onUnknownRoute,
          navigatorObservers: navigatorObservers,
          builder: builder,
          locale: locale,
          localizationsDelegates: localizationsDelegates,
          localeListResolutionCallback: localeListResolutionCallback,
          localeResolutionCallback: localeResolutionCallback,
          supportedLocales: supportedLocales,
          debugShowMaterialGrid: debugShowMaterialGrid,
          showPerformanceOverlay: showPerformanceOverlay,
          checkerboardRasterCacheImages: checkerboardRasterCacheImages,
          checkerboardOffscreenLayers: checkerboardOffscreenLayers,
          showSemanticsDebugger: showSemanticsDebugger,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
          shortcuts: shortcuts,
          actions: actions,
          restorationScopeId: restorationScopeId,
          scrollBehavior: scrollBehavior,
          themeAnimationDuration: themeAnimationDuration,
          themeAnimationCurve: themeAnimationCurve,
          themeAnimationStyle: themeAnimationStyle,
        );
      },
    );
  }
}
