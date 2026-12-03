import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/di/locator.dart';
import 'core/logging/app_logger.dart';
import 'core/logging/logging_bloc_observer.dart';

/// Bootstrap: wire the service locator (ApiClient + repositories + local
/// storage) before the first frame, then run the app. The `flutter_api_services`
/// ApiClient owns token storage and refresh-token logic.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Visibility: log every bloc transition + every API request/response.
  Bloc.observer = const LoggingBlocObserver();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Only transparency is set globally now. Status-bar glyph brightness is
  // decided per theme (see AppTheme.light/dark `systemOverlayStyle`), because
  // the app is no longer light-only — pinning dark glyphs here left them
  // invisible against the dark theme's black.
  //   statusBarIconBrightness: Brightness.dark, // Android
  //   statusBarBrightness: Brightness.light, // iOS
  //   systemNavigationBarIconBrightness: Brightness.dark,
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  await setupLocator();
  log.i('🚀 GroceryStore starting — locator ready');

  runApp(const MyApp());
}
