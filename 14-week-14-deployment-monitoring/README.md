# Week 14 — Deployment dan Monitoring

## Identitas Mahasiswa
- **Nama:** Ilham Dharma A
- **NIM:** 244107020220
- **Program Studi:** D4 Teknik Informatika
- **Mata Kuliah:** Pemrograman Mobile
- **Modul Praktikum:** `#14 | Deployment dan Monitoring`

---

## 1. Deskripsi Proyek

Folder ini berisi implementasi praktikum **#14 | Deployment dan Monitoring** pada aplikasi *Campus Notes & AI Assistant*. Fokus utama modul ini adalah menyiapkan kandidat rilis beta (`1.2.0+3`), membangun **Android App Bundle (AAB)** & APK rilis melalui CI/CD, menerapkan mekanisme **Crash Reporting & Analytics** yang aman terhadap privasi pengguna (*PII redaction*), serta menyusun laporan keputusan rilis berdasarkan bukti terukur di [`docs/release-report.md`](docs/release-report.md).

---

## 2. Alur Rilis Beta & Monitoring

1. **Persiapan Kandidat Rilis:** Menaikkan versi pada [`pubspec.yaml`](pubspec.yaml) menjadi **`1.2.0+3`** (`versionName: 1.2.0`, `versionCode: 3`).
2. **Quality Gate & Build AAB:** Menjalankan `dart format`, `flutter analyze --fatal-infos`, `flutter test --coverage`, dan `flutter build appbundle --release` (terintegrasi pada job `week14-beta-candidate` di [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml)).
3. **Global Error Handling & Telemetry (`lib/monitoring/telemetry_service.dart`):**
   - Memasang handler global `FlutterError.onError` dan `PlatformDispatcher.instance.onError` di [`lib/main.dart`](lib/main.dart).
   - Mencatat event non-sensitif (`beta_session_started`, `beta_feedback_sent`) melalui `TelemetryService.logBetaEvent()`.
   - Menyaring otomatis parameter sensitif (`email`, `token`, `password`, `apiKey`, `uid`) dan menyamarkan kredensial pada log error melalui `TelemetryService.sanitizeLogContext()`.
4. **Evaluasi & Keputusan Rilis:** Seluruh temuan, keterbatasan akses layanan eksternal (Play Console & Firebase Console), serta keputusan rilis dicatat secara lengkap di [`docs/release-report.md`](docs/release-report.md).

---

## 3. Dokumentasi Event Analytics Non-Sensitif

| Nama Event | Parameter Aman | Tujuan Evaluasi |
| :--- | :--- | :--- |
| `beta_session_started` | `screen_name: 'home'`, `track: 'internal_beta'` | Memantau jumlah sesi pengujian beta yang dimulai tanpa mengidentifikasi individu. |
| `beta_feedback_sent` | `screen_name` | Mengukur seberapa sering tester menggunakan alur umpan balik beta. |

> **Perlindungan Privasi:** Tidak ada isi catatan, email pengguna, API key Gemini, maupun token autentikasi yang dikirim ke event Analytics atau log Crashlytics.

---

## 4. Bukti Verifikasi Lokal

| Pemeriksaan | Perintah | Hasil | Status |
| :--- | :--- | :--- | :---: |
| **Dependensi** | `flutter pub get` | `Got dependencies!` | **PASS** |
| **Format Kode** | `dart format --output=none --set-exit-if-changed .` | `0 changed` | **PASS** |
| **Analisis Statis** | `flutter analyze --fatal-infos` | `No issues found!` | **PASS** |
| **Test & Telemetry** | `flutter test --coverage` | `00:05 +48: All tests passed!` (48/48) | **PASS** |
| **CI/CD & Artefak Beta** | `Flutter CI #6` (`commit 2ee2447`) | `Run #47660740609` (`8m 52s`) -> `week14-beta-builds` (`80.9 MB`) | **PASS** |

<img src="screenshots/01_week14_ci_release_candidate.png" width="700" alt="GitHub Actions Week 14 Beta Release Candidate Success"/>

---

## 5. Jawaban Pertanyaan Refleksi Modul 14

### 1. Bukti apa yang diperlukan sebelum memperluas distribusi beta?
> **Jawaban:**
> Sebelum memperluas distribusi beta ke kelompok pengguna yang lebih besar (*Closed/Open Testing* atau produksi), bukti objektif yang harus dipenuhi meliputi:
> - **Seluruh Pemeriksaan CI Hijau:** `dart format`, `flutter analyze --fatal-infos`, dan seluruh unit/widget test lulus pada commit kandidat rilis.
> - **Metrik Stabilitas & Crash-Free:** Angka *crash-free users/sessions* yang tinggi (misalnya ≥ 99%) pada pengujian internal tanpa ada *fatal crash* baru pada alur utama aplikasi.
> - **Verifikasi Perangkat Nyata & Telemetry Bersih:** Bukti instalasi AAB/APK pada perangkat fisik Android, verifikasi bahwa event Analytics dan error terkirim dengan nomor versi yang tepat (`1.2.0+3`), serta dipastikan tidak ada kebocoran data pribadi (PII/token) di log.
> - **Konfigurasi Signing Produksi:** Pastikan *release build* ditandatangani dengan *upload keystore* resmi yang aman, bukan *debug key*.

### 2. Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?
> **Jawaban:**
> Keputusan untuk menahan (*hold/rollback*) atau melanjutkan (*promote*) rilis didasarkan pada evaluasi dampak masalah terhadap pengguna:
> - **Tahan / Hentikan Rilis (*Hold / Rollback*)** jika ditemukan *fatal crash* pada alur utama (misalnya gagal membuka catatan atau crash saat menyimpan data), regresi keamanan/kebocoran kredensial, atau kegagalan instalasi/kompatibilitas di perangkat target. Catat bukti, versi bermasalah, dan penanggung jawab perbaikannya.
> - **Lanjutkan Rilis (*Go / Promote*)** jika seluruh pengujian otomatis lulus, tidak ada error kritis baru pada telemetry internal, performa UI stabil, dan seluruh temuan ringan sudah didokumentasikan batasannya serta tidak menghambat fungsi inti aplikasi.

### 3. Data apa yang tidak perlu dikirim ke layanan monitoring?
> **Jawaban:**
> Data yang **tidak boleh dan tidak perlu** dikirim ke layanan monitoring (Crashlytics/Analytics) maupun ke AI saat menganalisis log adalah:
> - **Informasi Identitas Pribadi (PII):** Alamat email, nomor telepon, nama lengkap, atau ID pengguna mentah (*raw user ID*).
> - **Kredensial & Rahasia:** Token autentikasi (`Bearer ...`), API key (`AIza...`, `sk-...`), password, cookie sesi, maupun informasi keystore.
> - **Konten Privat Pengguna:** Isi catatan mahasiswa, riwayat percakapan penuh dengan AI Assistant, serta input formulir sensitif. Cukup kirimkan metadata non-sensitif seperti `screen_name`, kode status error, jenis exception yang sudah disanitasi, serta versi aplikasi (`1.2.0+3`).
