import 'package:flutter/material.dart';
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

  await setupLocator();
  log.i('🚀 GroceryStore starting — locator ready');

  runApp(const MyApp());
}
