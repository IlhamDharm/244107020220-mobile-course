# Release Report — Kandidat Beta `1.2.0+3` (Week 14)

- **Aplikasi:** Campus Notes & AI Assistant (`week5_offline_notes`)
- **Versi & Build Number:** `1.2.0+3`
- **Track Target:** Internal Testing / Distribusi Privat Beta
- **Tanggal Laporan:** 6 Desember 2026
- **Penanggung Jawab:** Ilham Dharma A (NIM: 244107020220)

---

## 1. Identitas Kandidat Rilis & Bukti Build

| Atribut | Nilai / Bukti |
| :--- | :--- |
| **Versi Aplikasi (`pubspec.yaml`)** | `1.2.0+3` (`versionName: 1.2.0`, `versionCode: 3`) |
| **Baseline CI/CD & Build Rilis** | Commit `2ee2447` — GitHub Actions `Flutter CI #6` (`Run #47660740609`, Success `8m 52s`) |
| **Artefak Build** | `week14-beta-builds` (`80.9 MB` / `84,788,209 bytes`, berisi `app-release.apk` & `app-release.aab`, masa simpan 7 hari) |
| **Pemeriksaan Format** | `dart format --output=none --set-exit-if-changed .` (**PASS**) |
| **Pengujian Otomatis** | `flutter test --coverage` — **48 / 48 tests passed** (termasuk 4 unit test `TelemetryService`) |

---

## 2. Jalur Distribusi & Keterbatasan Layanan Eksternal

Sesuai pedoman Modul #14 (*"Jika akses layanan tidak tersedia, dokumentasikan demonstrasi alternatif dan keterbatasannya. Jangan membuat bukti dashboard atau distribusi yang tidak benar-benar dilakukan."*):

- **Keterbatasan Layanan:**
  1. Akun **Google Play Console** berbayar belum tersedia untuk mengunggah AAB ke track *Internal testing* Play Store secara langsung.
  2. Proyek **Firebase Console** (`google-services.json` / `firebase_options.dart` via `flutterfire configure`) belum diikat ke kredensial akun produksi karena alasan keamanan dan keterbatasan akses proyek eksternal.
- **Demonstrasi Alternatif yang Dilakukan:**
  1. **Distribusi Artefak Terkontrol:** Build rilis `app-release.apk` dan `app-release.aab` dibangun secara otomatis di runner bersih GitHub Actions (`ubuntu-latest`) dan disimpan sebagai artefak privat `week14-beta-builds` (masa simpan 7 hari, hanya dapat diakses pemilik repository).
  2. **Implementasi & Verifikasi Telemetry Lokal:** Dibangun kontrak `TelemetryBackend` + `InMemoryTelemetryBackend` pada [`lib/monitoring/telemetry_service.dart`](../lib/monitoring/telemetry_service.dart) yang memasang `FlutterError.onError` dan `PlatformDispatcher.instance.onError` di [`lib/main.dart`](../lib/main.dart), serta diverifikasi lewat 4 unit test pada [`test/unit/telemetry_service_test.dart`](../test/unit/telemetry_service_test.dart).

---

## 3. Hasil Uji & Verifikasi Telemetry

| Skenario Uji | Metode | Hasil | Status |
| :--- | :--- | :--- | :---: |
| **Event Analytics Non-Sensitif (`beta_feedback_sent`)** | `TelemetryService.logBetaEvent()` | Event tercatat dengan parameter aman (`screen_name: 'home'`) | **PASS** |
| **Filter Parameter Sensitif (PII Guard)** | `logBetaEvent()` dengan `email`, `token`, `apiKey` | Seluruh parameter sensitif otomatis dihapus sebelum dikirim ke backend | **PASS** |
| **Penangkapan Error Non-Fatal & Fatal** | `recordNonFatal()` & `recordFatal()` | Stack trace dan `appVersion: '1.2.0+3'` terekam dengan flag `fatal` akurat | **PASS** |
| **Redaksi Konteks Log (PII Redaction)** | `TelemetryService.sanitizeLogContext()` | `Bearer ...`, `AIza...`, email, dan `password=...` disamarkan menjadi `[REDACTED]` | **PASS** |
| **Regresi Seluruh Fitur Aplikasi** | `flutter test --coverage` | **48 dari 48 tests passed** | **PASS** |

---

## 4. Temuan, Dampak, dan Keputusan Rilis

### Temuan & Dampak
1. **Signing Config Release Masih Debug Key (`android/app/build.gradle.kts`):**
   - *Dampak:* AAB dapat dibangun di CI untuk pengujian internal, tetapi akan ditolak oleh Google Play Console untuk distribusi produksi/beta publik sebelum menggunakan *upload keystore* resmi.
2. **Telemetry Backend Belum Terhubung ke Dashboard Cloud Firebase:**
   - *Dampak:* Error dan event sudah tertangkap rapi di level aplikasi dan bebas kebocoran PII, namun agregasi *crash-free users/sessions* belum tampil di Firebase Console sebelum `flutterfire configure` dijalankan dengan akun proyek resmi.

### Keputusan Rilis (*Release Gate Decision*)
- **Keputusan:** **LANJUT TERBATAS (Go for Local/CI Internal Verification)** — **TAHAN (Hold) untuk Publikasi Play Store**.
- **Alasan:** Seluruh 48 pengujian fungsional, keamanan PII telemetry, dan build AAB/APK lulus 100%, namun rilis ke pengguna luas ditahan sampai *release keystore* dan proyek Firebase resmi dikonfigurasi.

---

## 5. Penggunaan AI & Konteks Log yang Disamarkan

Dalam menganalisis log dan merancang mekanisme telemetry pada modul ini:
- **Sanitasi Sebelum ke AI:** Seluruh contoh log yang dianalisis selalu disaring terlebih dahulu menggunakan `TelemetryService.sanitizeLogContext(...)` untuk menyamarkan token (`Bearer [REDACTED]`), API key (`[REDACTED_API_KEY]`), alamat email (`[REDACTED_EMAIL]`), dan password (`password=[REDACTED]`).
- **Contoh Konteks Log Aman:**
  ```text
  [Version: 1.2.0+3] [Fatal: false] HttpException: Bearer [REDACTED] failed for [REDACTED_EMAIL] with key [REDACTED_API_KEY] and password=[REDACTED]
  ```
- **Cara Verifikasi Saran AI:** Setiap pola redaksi dan handler error yang disarankan AI tidak langsung dipercaya begitu saja, melainkan diuji dengan *unit test* nyata pada `test/unit/telemetry_service_test.dart` serta diverifikasi melalui `flutter analyze --fatal-infos`.

---

## 6. Langkah Berikutnya
1. Menjalankan `flutterfire configure` dan menambahkan `firebase_crashlytics` + `firebase_analytics` dengan `FirebaseTelemetryBackend` pada proyek Firebase resmi.
2. Membuat *upload keystore* (`.jks`) dan menyimpannya ke GitHub Actions Secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
3. Mengunggah AAB `1.2.0+3` (atau `1.2.0+4`) ke Google Play Console track **Internal testing** dan memantau metrik *crash-free sessions* selama 48 jam sebelum promosi ke *Closed/Open Testing*.
