import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/core/session/session_bus.dart';
import 'package:grocery_store_app/core/session/suspension_interceptor.dart';

void main() {
  test('403 "suspended" ends the session, carrying the reason', () async {
    final signals = <String>[];
    final sub = SessionBus.instance.stream.listen(
      (s) => signals.add(s.message),
    );

    await const SuspensionInterceptor().onError(
      ApiException(
        message: 'This account has been suspended. Reason: Fraud',
        type: ApiErrorType.forbidden,
        statusCode: 403,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(signals, hasLength(1));
    expect(signals.single, contains('Reason: Fraud'));
    await sub.cancel();
  });

  test('an unrelated 403 does NOT end the session', () async {
    final signals = <String>[];
    final sub = SessionBus.instance.stream.listen(
      (s) => signals.add(s.message),
    );

    await const SuspensionInterceptor().onError(
      ApiException(
        message: 'You do not have access to this resource',
        type: ApiErrorType.forbidden,
        statusCode: 403,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(signals, isEmpty);
    await sub.cancel();
  });
}
