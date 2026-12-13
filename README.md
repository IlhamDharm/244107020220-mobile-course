# Repository Mobile Development

## Identitas Mahasiswa

- Nama: Ilham Dharma A
- NIM: 244107020220
- Program Studi: Teknik Informatika
- Mata Kuliah: Mobile Development

## Deskripsi

Repositori ini merupakan dokumentasi dan pengembangan proyek pembelajaran dalam mata kuliah Mobile Development menggunakan framework Flutter. Proyek ini dibuat untuk mendukung kegiatan perkuliahan, terutama dalam memahami dasar-dasar pengembangan aplikasi mobile, struktur proyek Flutter, serta penerapan antar muka (UI) yang responsif dan sesuai dengan prinsip desain modern.

## Tujuan

Tujuan utama pembuatan repositori ini adalah untuk:

- mempelajari ekosistem Flutter dan Dart;
- memahami struktur aplikasi mobile berbasis Flutter;
- menerapkan konsep UI declarative dan desain responsif;
- mengembangkan aplikasi sederhana yang relevan dengan kebutuhan pembelajaran.

## Struktur Repository

- `01-week-1=mobile-development-ecosystem-flutter-refresh/`  
  Folder ini berisi proyek pertama yang mencakup pengenalan ekosistem Flutter dan pembuatan aplikasi profil mahasiswa sederhana.

- `02-week-2=declarative-ui-responsive-design/`  
  Folder ini berisi latihan lanjutan terkait pemrograman UI declarative dan desain antarmuka yang responsif.

- `03-week-3=Navigation & State Management/`  
  Folder ini berisi implementasi navigasi dan manajemen state.

- [`04-week-4=api/`](04-week-4=api/README.md)  
  Folder ini berisi implementasi integrasi REST API, pagination, dan penanganan error jaringan.

- [`05-week-5=offline_notes/`](05-week-5=offline_notes/README.md)  
  Folder ini berisi implementasi penyimpanan offline-first dengan SQLite dan sinkronisasi data.

- [`06-week-6=campus_notify/`](06-week-6=campus_notify/README.md)  
  Folder ini berisi implementasi autentikasi, penyimpanan token, dan notifikasi aplikasi kampus.

- `07-week-7-clean-architecture/`  
  Folder ini berisi arsitektur bersih (*Clean Architecture*) berbasis feature-first.

- [`09-week-8-ai-assisted-development/`](09-week-8-ai-assisted-development/README.md)  
  Folder ini berisi praktikum AI-Assisted Development / Vibe Coding (Minggu 9), meliputi implementasi fitur pencarian catatan dengan Riverpod & Clean Architecture, penanganan halusinasi AI, audit perbandingan usulan, unit & widget testing, dan log prompt 5 slot.

- [`10-week-10-ai-feature-integration/`](10-week-10-ai-feature-integration/README.md)  
  Folder ini berisi praktikum Integrasi Fitur AI (Minggu 10), meliputi integrasi Google Gemini AI API & 9Router OpenAI Gateway, layanan `AiService` dengan `FlutterSecureStorage`, antarmuka chat *Campus AI Assistant*, quick prompt chips, mitigasi risiko privasi & biaya, dialog fallback error handling (*"Layanan AI Sibuk"*), dokumentasi screenshots visual, serta 24/24 unit & widget test.

- [`11-week-11-performance-optimization/`](11-week-11-performance-optimization/README.md)  
  Folder ini berisi praktikum Optimasi Performa (Minggu 11), meliputi analisis profiling CPU & Memori dengan Flutter DevTools (Flame Chart before vs after), pengurangan widget rebuild berlebih dengan konstruktor `const` & Riverpod `.select()`, isolasi render layer dengan `RepaintBoundary`, infinite scroll pagination & lazy loading, strategi caching Stale-While-Revalidate, pencegahan memory leak, dokumen temuan & laporan komparasi metrik, serta 28/28 unit & widget test.

- [`12-week-12-testing-quality-assurance/`](12-week-12-testing-quality-assurance/README.md)  
  Folder ini berisi praktikum Pengujian dan Jaminan Kualitas (Minggu 12), meliputi strategi pengujian berjenjang (Testing Pyramid), unit testing logika bisnis & kasus batas (*edge cases* input kosong/spasi/panjang karakter), pengujian async dengan abstraksi kontrak & `FakeTaskRepository`, widget testing interaksi antarmuka pengguna (`NotesPage` dialog form & `Key`), integration testing alur utama aplikasi (`integration_test/app_test.dart`), analisis statis (*Quality Gate* `flutter analyze` 0 issues & `dart format`), laporan cakupan pengujian (*Code Coverage* LCOV 64.93% overall & 100% domain layer), dokumentasi visual screenshot, serta jawaban lengkap 3 pertanyaan refleksi modul.

- [`13-week-13-ci-cd-automation/`](13-week-13-ci-cd-automation/README.md)  
  Folder ini berisi praktikum CI/CD dan Otomatisasi (Minggu 13), meliputi konfigurasi pipeline GitHub Actions ([`.github/workflows/flutter-ci.yml`](.github/workflows/flutter-ci.yml)) untuk otomatisasi `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, `flutter test --coverage`, pembangunan `app-release.apk` dan `app-release.aab`, pengunggahan artefak `android-builds`, penerapan Semantic Versioning (`1.1.0+2`), analisis risiko keamanan, serta jawaban lengkap 3 pertanyaan refleksi modul.

- [`14-week-14-deployment-monitoring/`](14-week-14-deployment-monitoring/README.md)  
  Folder ini berisi praktikum Deployment dan Monitoring (Minggu 14), meliputi penyiapan kandidat rilis beta (`1.2.0+3`), pembangunan AAB/APK rilis di CI (`week14-beta-builds`), implementasi `TelemetryService` dengan handler error global (`FlutterError.onError` & `PlatformDispatcher.instance.onError`), filter event non-sensitif dan redaksi PII/kredensial (`sanitizeLogContext`), laporan rilis lengkap ([`docs/release-report.md`](14-week-14-deployment-monitoring/docs/release-report.md)), 48/48 unit & widget test, serta jawaban lengkap 3 pertanyaan refleksi modul.

- [`15-week-15-secure-mobile-development/`](15-week-15-secure-mobile-development/README.md)  
  Folder ini berisi praktikum Secure Mobile Development (Minggu 15), meliputi pemodelan ancaman OWASP Mobile Top 10 (2024) ([`docs/threat-model.md`](15-week-15-secure-mobile-development/docs/threat-model.md)), audit keamanan & perbaikan nyata ([`docs/security-review.md`](15-week-15-secure-mobile-development/docs/security-review.md)), pengelolaan risiko sisa ([`docs/risk-register.md`](15-week-15-secure-mobile-development/docs/risk-register.md)), *hardening* penghapusan API key dari URL query string, `allowBackup="false"` & `network_security_config.xml`, abstraksi `TokenStore`, helper *certificate pinning* `buildPinnedDio`, build release `--obfuscate --split-debug-info`, 52/52 unit & security tests, serta jawaban lengkap 4 pertanyaan refleksi modul.

## Prasyarat

Sebelum menjalankan aplikasi, pastikan perangkat telah memiliki:

- Flutter SDK
- Dart SDK
- VS Code atau Android Studio
- Emulator Android/iOS atau perangkat fisik

## Catatan

Repositori ini masih dalam proses pengembangan sesuai dengan materi pembelajaran yang diberikan pada setiap sesi perkuliahan. Setiap perubahan dan penambahan materi akan dicatat secara bertahap sesuai perkembangan project.


