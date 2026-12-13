import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

/// Builds a [Dio] instance configured with strict certificate pinning.
///
/// Only certificates matching [pinnedCaBytes] (PEM/DER bytes) are trusted;
/// all other certificates—including rogue/MITM CAs—are strictly rejected.
Dio buildPinnedDio(List<int> pinnedCaBytes) {
  final context = SecurityContext(withTrustedRoots: false)
    ..setTrustedCertificatesBytes(pinnedCaBytes);

  return Dio()
    ..httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => createPinnedHttpClient(context),
    );
}

/// Creates a [HttpClient] bound to [context] that rejects untrusted certificates.
HttpClient createPinnedHttpClient(SecurityContext context) {
  final client = HttpClient(context: context);
  client.badCertificateCallback = (_, _, _) => false;
  return client;
}
