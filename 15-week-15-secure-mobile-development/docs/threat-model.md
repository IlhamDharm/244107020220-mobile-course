# Threat Model — Campus Notes & AI Assistant (`1.3.0+4`)

Dokumen ini memetakan aset aplikasi, jalur serangan, ancaman berdasarkan **OWASP Mobile Top 10 (2024)**, kontrol yang tersedia, serta tingkat risiko awal sebelum proses *hardening* Week 15.

---

## 1. Ringkasan Ruang Lingkup & Aktor Ancaman

- **Aplikasi:** Campus Notes & AI Assistant (`week5_offline_notes` / `1.3.0+4`)
- **Platform Target:** Android (Release Build)
- **Prinsip Dasar:** *Never trust the client* — perangkat dapat hilang, di-*root*, atau lalu lintas jaringannya disadap di jaringan Wi-Fi publik.
- **Aktor Ancaman (*Threat Actors*):**
  1. Penyerang dengan akses fisik ke perangkat hilang atau perangkat yang di-*root* (`adb backup`, inspeksi file lokal).
  2. Penyerang jaringan (*Man-in-the-Middle* / rogue proxy pada Wi-Fi publik).
  3. Pihak ketiga pada rantai pasok (*supply chain*) atau pembaca log crash/analytics.

---

## 2. Tabel Pemetaan Aset, Ancaman, dan Kontrol (Minimal 5 Aset)

| ID Aset | Aset yang Dilindungi | Klasifikasi | Jalur Serangan | Kategori OWASP (2024) | Ancaman Spesifik | Kontrol Sebelum Hardening | Risiko Awal |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :---: |
| **AST-01** | **API Key AI (`ai_api_key` Gemini / 9Router)** | Terbatas | URL query string, log proxy, memory/error trace | **M1** Improper Credential Usage, **M5** Insecure Communication | API key dikirim lewat `?key=...` pada URL Gemini sehingga berisiko tercatat di log proxy/server & stack trace. | Disimpan di `FlutterSecureStorage`, namun masih dikirim lewat query string URL. | **Tinggi** |
| **AST-02** | **Basis Data Catatan Lokal (`notes.db` SQLite)** | Konfidensial | Backup Android (`adb backup`), perangkat *rooted* | **M8** Security Misconfiguration, **M9** Insecure Data Storage | `android:allowBackup` belum disetel `false` sehingga data catatan lokal berpotensi diekstrak melalui backup sistem. | Tidak ada enkripsi database penuh; backup sistem belum diblokir. | **Tinggi** |
| **AST-03** | **Komunikasi Jaringan API (Gemini, 9Router, Posts)** | Konfidensial | Wi-Fi publik, MITM proxy, downgrade HTTP cleartext | **M5** Insecure Communication, **M8** Security Misconfiguration | `usesCleartextTraffic` belum dinonaktifkan di `AndroidManifest.xml`; belum ada helper *certificate pinning* untuk endpoint privat. | Endpoint Gemini memakai HTTPS, namun manifest tidak memiliki `network_security_config`. | **Sedang–Tinggi** |
| **AST-04** | **Log Error, Telemetry, & Prompt AI** | Konfidensial | Crashlytics/Analytics log, tangkapan layar, clipboard | **M6** Inadequate Privacy Controls | Pesan error HTTP (misal 401 dari 9Router) meneruskan `response.body` mentah yang bisa memuat token/email ke exception/log. | `TelemetryService.sanitizeLogContext` sudah ada, namun belum dipakai di error handler `AiService`. | **Sedang** |
| **AST-05** | **Biner Aplikasi Release (APK / AAB)** | Internal | Reverse engineering (`jadx` / `apktool`), tampering | **M7** Insufficient Binary Protections | Build release tanpa `--obfuscate` dan `--split-debug-info` memudahkan pembacaan simbol nama kelas/fungsi Dart. | R8 aktif standar Gradle, tetapi simbol Dart belum di-obfuscate. | **Sedang** |
| **AST-06** | **Rantai Pasok Dependensi (`pubspec.lock`)** | Internal | Paket usang dengan celah keamanan atau dependensi tak terverifikasi | **M2** Inadequate Supply Chain Security | Ketergantungan pada paket pihak ketiga (`http`, `dio`, `sqflite`, `flutter_secure_storage`) tanpa audit berkala. | Versi dikunci di `pubspec.lock` dan dicek lewat CI `flutter pub get`. | **Rendah–Sedang** |

---

## 3. Prioritas Penanganan

1. **Prioritas 1 (Tinggi):** Hapus API key dari URL query string (`AST-01`), nonaktifkan `allowBackup` & `usesCleartextTraffic` dengan `network_security_config.xml` (`AST-02`, `AST-03`).
2. **Prioritas 2 (Sedang):** Bungkus penyimpanan token dalam abstraksi `TokenStore` (`AST-01`), sanitasi error payload `AiService` (`AST-04`), sediakan `PinnedHttpClient` (`AST-03`), dan aktifkan `--obfuscate --split-debug-info` di CI (`AST-05`).
3. **Prioritas 3 (Rendah–Sedang):** Audit dependensi (`flutter pub outdated`) dan dokumentasikan risiko sisa di `docs/risk-register.md` (`AST-06`).
