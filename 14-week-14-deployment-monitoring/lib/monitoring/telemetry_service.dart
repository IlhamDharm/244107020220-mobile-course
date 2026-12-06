import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;

/// Record of a non-sensitive analytics event.
class TelemetryEventRecord {
  const TelemetryEventRecord({
    required this.name,
    required this.parameters,
    required this.timestamp,
  });

  final String name;
  final Map<String, Object?> parameters;
  final DateTime timestamp;
}

/// Record of a captured crash or non-fatal error.
class TelemetryErrorRecord {
  const TelemetryErrorRecord({
    required this.message,
    required this.stackTrace,
    required this.fatal,
    required this.appVersion,
    required this.timestamp,
  });

  final String message;
  final StackTrace stackTrace;
  final bool fatal;
  final String appVersion;
  final DateTime timestamp;
}

/// Contract for Crashlytics & Analytics providers.
/// Allows swapping Firebase Crashlytics/Analytics in production with a local
/// in-memory backend during automated testing or offline beta verification.
abstract interface class TelemetryBackend {
  Future<void> logEvent(
    String name, {
    Map<String, Object?> parameters = const {},
  });

  Future<void> recordError(
    String sanitizedMessage,
    StackTrace stack, {
    required bool fatal,
    required String appVersion,
  });
}

/// In-memory telemetry backend for deterministic unit tests and local beta demos.
class InMemoryTelemetryBackend implements TelemetryBackend {
  final List<TelemetryEventRecord> events = [];
  final List<TelemetryErrorRecord> errors = [];

  @override
  Future<void> logEvent(
    String name, {
    Map<String, Object?> parameters = const {},
  }) async {
    events.add(
      TelemetryEventRecord(
        name: name,
        parameters: Map.unmodifiable(parameters),
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> recordError(
    String sanitizedMessage,
    StackTrace stack, {
    required bool fatal,
    required String appVersion,
  }) async {
    errors.add(
      TelemetryErrorRecord(
        message: sanitizedMessage,
        stackTrace: stack,
        fatal: fatal,
        appVersion: appVersion,
        timestamp: DateTime.now(),
      ),
    );
  }
}

/// Centralized telemetry & crash-reporting service for Week 14 Deployment & Monitoring.
/// Filters sensitive PII/credentials from events and error logs before emission.
class TelemetryService {
  TelemetryService({TelemetryBackend? backend, this.appVersion = '1.2.0+3'})
    : _backend = backend ?? InMemoryTelemetryBackend();

  final TelemetryBackend _backend;
  final String appVersion;

  static const Set<String> _blockedParameterKeys = {
    'email',
    'token',
    'password',
    'apikey',
    'api_key',
    'secret',
    'uid',
    'userid',
    'user_id',
    'authorization',
    'cookie',
    'body',
    'content',
  };

  /// Installs global Flutter & PlatformDispatcher error handlers.
  /// Mirrors FirebaseCrashlytics.instance.recordFlutterFatalError & recordError.
  void installGlobalErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      recordFatal(details.exception, details.stack ?? StackTrace.current);
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      recordFatal(error, stack);
      return true;
    };
  }

  /// Logs a non-sensitive analytics event (e.g., `beta_feedback_sent`).
  /// Any sensitive parameter keys are automatically stripped.
  Future<void> logBetaEvent(
    String name, {
    Map<String, Object?> parameters = const {},
  }) async {
    final safeParams = <String, Object?>{};
    for (final entry in parameters.entries) {
      if (_blockedParameterKeys.contains(entry.key.toLowerCase())) {
        continue;
      }
      final value = entry.value;
      if (value is String) {
        safeParams[entry.key] = sanitizeLogContext(value);
      } else {
        safeParams[entry.key] = value;
      }
    }
    await _backend.logEvent(name, parameters: safeParams);
  }

  Future<void> recordNonFatal(Object error, StackTrace stack) {
    return _backend.recordError(
      sanitizeLogContext(error.toString()),
      stack,
      fatal: false,
      appVersion: appVersion,
    );
  }

  Future<void> recordFatal(Object error, StackTrace stack) {
    return _backend.recordError(
      sanitizeLogContext(error.toString()),
      stack,
      fatal: true,
      appVersion: appVersion,
    );
  }

  /// Redacts tokens, API keys, emails, and credentials before logging or AI triage.
  static String sanitizeLogContext(String raw) {
    var sanitized = raw;
    // Redact Bearer tokens
    sanitized = sanitized.replaceAll(
      RegExp(r'Bearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false),
      'Bearer [REDACTED]',
    );
    // Redact Google/Gemini API keys (AIza...)
    sanitized = sanitized.replaceAll(
      RegExp(r'AIza[0-9A-Za-z\-_]{16,}'),
      '[REDACTED_API_KEY]',
    );
    // Redact OpenAI/9Router style keys (sk-...)
    sanitized = sanitized.replaceAll(
      RegExp(r'sk-[0-9A-Za-z\-_]{12,}'),
      '[REDACTED_API_KEY]',
    );
    // Redact email addresses
    sanitized = sanitized.replaceAll(
      RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
      '[REDACTED_EMAIL]',
    );
    // Redact key=value secrets
    sanitized = sanitized.replaceAllMapped(
      RegExp(
        r'(password|token|api_key|secret)\s*[:=]\s*[^\s,;]+',
        caseSensitive: false,
      ),
      (match) => '${match.group(1)}=[REDACTED]',
    );
    return sanitized;
  }
}
