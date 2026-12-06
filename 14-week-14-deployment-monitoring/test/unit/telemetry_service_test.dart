import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/monitoring/telemetry_service.dart';

void main() {
  group('TelemetryService (Monitoring, Crash Reporting & PII Redaction)', () {
    test('mencatat event Analytics non-sensitif dengan benar', () async {
      final backend = InMemoryTelemetryBackend();
      final telemetry = TelemetryService(
        backend: backend,
        appVersion: '1.2.0+3',
      );

      await telemetry.logBetaEvent(
        'beta_feedback_sent',
        parameters: {'screen_name': 'home'},
      );

      expect(backend.events, hasLength(1));
      expect(backend.events.first.name, 'beta_feedback_sent');
      expect(backend.events.first.parameters, {'screen_name': 'home'});
    });

    test(
      'menghapus parameter sensitif (PII & credentials) dari event Analytics',
      () async {
        final backend = InMemoryTelemetryBackend();
        final telemetry = TelemetryService(backend: backend);

        await telemetry.logBetaEvent(
          'beta_feedback_sent',
          parameters: {
            'screen_name': 'home',
            'email': 'mahasiswa@polinema.ac.id',
            'token': 'secret-jwt-token',
            'apiKey': 'AIzaSyDummyKey1234567890',
          },
        );

        final params = backend.events.first.parameters;
        expect(params.containsKey('screen_name'), isTrue);
        expect(params.containsKey('email'), isFalse);
        expect(params.containsKey('token'), isFalse);
        expect(params.containsKey('apiKey'), isFalse);
      },
    );

    test('mencatat error non-fatal dan fatal beserta versi rilis', () async {
      final backend = InMemoryTelemetryBackend();
      final telemetry = TelemetryService(
        backend: backend,
        appVersion: '1.2.0+3',
      );

      await telemetry.recordNonFatal(
        Exception('Gagal sinkronisasi ringan'),
        StackTrace.current,
      );
      await telemetry.recordFatal(
        StateError('Crash uji beta'),
        StackTrace.current,
      );

      expect(backend.errors, hasLength(2));
      expect(backend.errors[0].fatal, isFalse);
      expect(backend.errors[0].appVersion, '1.2.0+3');
      expect(backend.errors[1].fatal, isTrue);
      expect(backend.errors[1].message, contains('Crash uji beta'));
    });

    test('menyembunyikan token, API key, dan email pada konteks log error', () {
      const rawLog =
          'HttpException: Bearer abc.def.ghi failed for user@example.com with key AIzaSySecretKey1234567890 and password=mySecret123';

      final sanitized = TelemetryService.sanitizeLogContext(rawLog);

      expect(sanitized, isNot(contains('abc.def.ghi')));
      expect(sanitized, isNot(contains('user@example.com')));
      expect(sanitized, isNot(contains('AIzaSySecretKey1234567890')));
      expect(sanitized, isNot(contains('mySecret123')));
      expect(sanitized, contains('Bearer [REDACTED]'));
      expect(sanitized, contains('[REDACTED_EMAIL]'));
      expect(sanitized, contains('[REDACTED_API_KEY]'));
      expect(sanitized, contains('password=[REDACTED]'));
    });
  });
}
