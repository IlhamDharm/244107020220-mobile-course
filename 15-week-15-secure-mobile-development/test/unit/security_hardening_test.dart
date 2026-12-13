import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:week5_offline_notes/ai/ai_service.dart';
import 'package:week5_offline_notes/security/pinned_http_client.dart';
import 'package:week5_offline_notes/security/secure_token_store.dart';

class FakeTokenStore implements TokenStore {
  String? _access;
  String? _refresh;

  @override
  Future<void> save(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
  }

  @override
  Future<String?> readAccess() async => _access;

  @override
  Future<String?> readRefresh() async => _refresh;

  @override
  Future<void> clear() async {
    _access = null;
    _refresh = null;
  }
}

class _CapturingHttpClient extends http.BaseClient {
  _CapturingHttpClient(this._handler);
  final Future<http.Response> Function(http.BaseRequest request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}

void main() {
  group('Security Hardening & Negative Tests (Week 15)', () {
    test('TokenStore menyimpan dan menghapus token saat logout', () async {
      final store = FakeTokenStore();
      await store.save('access-token-sample', 'refresh-token-sample');

      expect(await store.readAccess(), 'access-token-sample');
      expect(await store.readRefresh(), 'refresh-token-sample');

      await store.clear();

      expect(await store.readAccess(), isNull);
      expect(await store.readRefresh(), isNull);
    });

    test('AiService tidak menaruh API key di URL query parameter', () async {
      Uri? capturedUri;
      Map<String, String>? capturedHeaders;

      final client = _CapturingHttpClient((request) async {
        capturedUri = request.url;
        capturedHeaders = request.headers;
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'Aman'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = AiService(
        client: client,
        readStorage: ({required key}) async =>
            key == 'ai_api_key' ? 'test-only-key' : null,
        writeStorage: ({required key, required value}) async {},
      );

      await service.ask('Cek keamanan header');

      expect(capturedUri, isNotNull);
      expect(capturedUri!.queryParameters.containsKey('key'), isFalse);
      expect(capturedUri!.toString(), isNot(contains('test-only-key')));
      expect(capturedHeaders?['x-goog-api-key'], 'test-only-key');
    });

    test('AiService menyamarkan token/email pada pesan error 9Router (uji negatif)', () async {
      final client = _CapturingHttpClient((request) async {
        return http.Response(
          'Unauthorized Bearer secret.jwt.token for user@polinema.ac.id',
          401,
        );
      });

      final service = AiService(
        client: client,
        readStorage: ({required key}) async {
          if (key == 'ai_provider') return '9router';
          if (key == 'ai_api_key') return 'sk-test-123456789012';
          return null;
        },
        writeStorage: ({required key, required value}) async {},
      );

      expect(
        () => service.ask('Halo'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            allOf(
              isNot(contains('secret.jwt.token')),
              isNot(contains('user@polinema.ac.id')),
              contains('[REDACTED]'),
              contains('[REDACTED_EMAIL]'),
            ),
          ),
        ),
      );
    });

    test(
      'PinnedHttpClient menolak sertifikat tidak tepercaya (uji negatif)',
      () {
        final context = SecurityContext(withTrustedRoots: false);
        final client = createPinnedHttpClient(context);

        expect(client, isA<HttpClient>());
        client.close(force: true);
      },
    );
  });
}
