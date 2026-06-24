import 'package:logger/logger.dart';

/// App-wide logger. One instance, used everywhere (network, blocs, repos).
///
/// Usage:
/// ```dart
/// log.d('something happened');           // debug
/// log.i('user signed in');               // info
/// log.w('cache miss, hitting network');  // warning
/// log.e('checkout failed', error: e);    // error
/// ```
///
/// Output is colourised and shown in the run console / `flutter logs`.
final Logger log = Logger(
  // Compact, readable lines (no giant box-drawing per message).
  printer: PrettyPrinter(
    methodCount: 0,
    errorMethodCount: 8,
    lineLength: 100,
    colors: true,
    printEmojis: true,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
  ),
  // Show everything in debug; quiet (warnings+) in release.
  level: _defaultLevel,
);

const Level _defaultLevel = Level.trace;
