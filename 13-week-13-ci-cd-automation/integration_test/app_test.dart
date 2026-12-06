import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week5_offline_notes/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Application Integration Tests (Alur Utama)', () {
    testWidgets(
      'pengguna dapat membuka aplikasi, menambah catatan baru, dan melihatnya di daftar',
      (tester) async {
        // 1. Arrange: Jalankan entry point aplikasi utama
        app.main();
        await tester.pumpAndSettle();

        // 2. Act: Cari dan tekan tombol Tambah Catatan
        final addButton = find.byKey(const Key('add-note-button'));
        expect(addButton, findsOneWidget);

        await tester.tap(addButton);
        await tester.pumpAndSettle();

        // 3. Act: Isi form judul dan deskripsi catatan
        final titleField = find.byKey(const Key('note-title-field'));
        final bodyField = find.byKey(const Key('note-body-field'));
        final saveButton = find.byKey(const Key('save-note-button'));

        expect(titleField, findsOneWidget);
        expect(saveButton, findsOneWidget);

        await tester.enterText(titleField, 'Tugas Pengujian & QA');
        await tester.enterText(
          bodyField,
          'Pengujian End-to-End dengan Integration Test',
        );

        // 4. Act: Simpan catatan
        await tester.tap(saveButton);
        await tester.pumpAndSettle();

        // 5. Assert: Pastikan dialog tertutup dan catatan baru terdaftar di UI
        expect(find.text('Catatan baru'), findsNothing);
        expect(find.text('Tugas Pengujian & QA'), findsOneWidget);
      },
    );
  });
}
