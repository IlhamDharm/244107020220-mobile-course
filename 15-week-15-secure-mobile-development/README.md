# Week 15 — Secure Mobile Development & Hardening

## Identitas Mahasiswa
- **Nama:** Ilham Dharma A
- **NIM:** 244107020220
- **Program Studi:** D4 Teknik Informatika
- **Mata Kuliah:** Pemrograman Mobile
- **Modul Praktikum:** `#15 | Secure Mobile Development`

---

## 1. Tujuan & Ruang Lingkup

Folder ini berisi implementasi praktikum **#15 | Secure Mobile Development** pada final project *Campus Notes & AI Assistant* (`1.3.0+4`). Keamanan diterapkan sebagai properti sistem yang mencakup:
1. Pemodelan ancaman berbasis **OWASP Mobile Top 10 (2024)** pada [`docs/threat-model.md`](docs/threat-model.md).
2. Audit keamanan statis dan perbaikan nyata (*hardening*) pada kode serta konfigurasi Android di [`docs/security-review.md`](docs/security-review.md).
3. Penyusunan *risk register*, keputusan penerimaan risiko sisa, dan *trade-off* sprint pada [`docs/risk-register.md`](docs/risk-register.md).
4. Pengujian negatif & regresi untuk kontrol keamanan pada [`test/unit/security_hardening_test.dart`](test/unit/security_hardening_test.dart).

---

## 2. Ringkasan Perbaikan Nyata (Hardening)

| ID | Perubahan | Berkas Terkait | Verifikasi |
| :--- | :--- | :--- | :--- |
| **SEC-001** | Menghapus `apiKey` dari URL query string (`?key=...`) dan mengirimkannya hanya lewat header `x-goog-api-key`. | [`lib/ai/ai_service.dart`](lib/ai/ai_service.dart) | [`test/ai_service_test.dart`](test/ai_service_test.dart), [`test/unit/security_hardening_test.dart`](test/unit/security_hardening_test.dart) |
| **SEC-002** | Menambahkan `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan `network_security_config.xml` (`cleartextTrafficPermitted="false"`). | [`AndroidManifest.xml`](android/app/src/main/AndroidManifest.xml), [`network_security_config.xml`](android/app/src/main/res/xml/network_security_config.xml) | Review konfigurasi & build CI |
| **SEC-003** | Sanitasi error payload HTTP 9Router via `TelemetryService.sanitizeLogContext` & abstraksi `TokenStore` (`SecureTokenStore`). | [`lib/ai/ai_service.dart`](lib/ai/ai_service.dart), [`lib/security/secure_token_store.dart`](lib/security/secure_token_store.dart) | [`test/unit/security_hardening_test.dart`](test/unit/security_hardening_test.dart) |
| **SEC-004** | Helper *certificate pinning* (`buildPinnedDio`, `createPinnedHttpClient`) dan *obfuscation* build release (`--obfuscate --split-debug-info=build/symbols`) di CI. | [`lib/security/pinned_http_client.dart`](lib/security/pinned_http_client.dart), [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml) | [`test/unit/security_hardening_test.dart`](test/unit/security_hardening_test.dart) & GitHub Actions |

---

## 3. Bukti Verifikasi Lokal

| Pemeriksaan | Perintah | Hasil | Status |
| :--- | :--- | :--- | :---: |
| **Format Kode** | `dart format --output=none --set-exit-if-changed .` | `Formatted 33 files (0 changed)` | **PASS** |
| **Analisis Statis** | `flutter analyze --fatal-infos` | `No issues found! (ran in 10.5s)` | **PASS** |
| **Test & Security Suite** | `flutter test --coverage` | `00:05 +52: All tests passed!` (52/52) | **PASS** |
| **Scan Keyword Sensitif** | `Select-String ... "(api[_-]?key\|secret\|password\|token)"` | `0 hardcoded secrets` | **PASS** |

### Galeri Bukti Verifikasi (Tersamarkan)

| 1. Security Hardening & Negative Tests | 2. Static Analysis & Secret Scan |
| :---: | :---: |
| <img src="screenshots/01_security_tests.png" width="460" alt="Security Tests"/> | <img src="screenshots/02_static_secret_scan.png" width="460" alt="Static Secret Scan"/> |
| *4/4 security tests & 52/52 full regression tests lulus* | *0 issues analyze & 0 hardcoded secrets* |

---

## 4. Jawaban Pertanyaan Refleksi Modul 15

### 1. Risiko keamanan apa yang paling berdampak pada aplikasi Anda dan mengapa?
> **Jawaban:**
> Risiko yang paling berdampak adalah **M1 (Improper Credential Usage)** dan **M5 (Insecure Communication)**, khususnya pengiriman API key Gemini melalui URL query string (`?key=$apiKey`) serta belum diblokirnya `android:allowBackup` pada manifest Android. Jika API key bocor melalui log proxy/crash trace atau data lokal diekstrak melalui backup sistem, pihak tidak berwenang dapat menyalahgunakan kuota API pengguna maupun membaca catatan lokal mahasiswa.

### 2. Kontrol mana yang gagal atau belum ada, dan bagaimana Anda memprioritaskan perbaikannya?
> **Jawaban:**
> Sebelum *hardening*, kontrol yang belum ada atau gagal adalah: (1) pemblokiran query string API key di URL, (2) `allowBackup="false"` dan `network_security_config.xml` di `AndroidManifest.xml`, (3) sanitasi pesan error HTTP dari 9Router, dan (4) `--obfuscate` pada build release. Perbaikan diprioritaskan berdasarkan **Likelihood × Impact**: temuan berdampak tinggi dan mudah dieksploitasi (`SEC-001` & `SEC-002`) dikerjakan lebih dahulu, diikuti penyamaran log (`SEC-003`) dan *binary hardening* (`SEC-004`).

### 3. Bagian mana dari hasil AI yang Anda tolak setelah verifikasi, dan apa alasannya?
> **Jawaban:**
> Pada proses *AI Challenge*, saran untuk menginisialisasi `FlutterSecureStorage` dengan `AndroidOptions(encryptedSharedPreferences: true)` **ditolak dan dikoreksi** setelah diverifikasi terhadap versi paket di `pubspec.yaml` (`flutter_secure_storage: ^11.2.0`). Pada versi 11.2.0, parameter `encryptedSharedPreferences` sudah dihapus sehingga memicu error kompilasi (`No named parameter with the name 'encryptedSharedPreferences'`), dan paket ini sudah menggunakan enkripsi Android Keystore/AES-GCM secara bawaan melalui `const AndroidOptions()`.

### 4. Risiko sisa apa yang Anda terima, dan dengan justifikasi apa?
> **Jawaban:**
> Risiko sisa yang secara sadar diterima (tercatat di [`docs/risk-register.md`](docs/risk-register.md)) adalah:
> - **Tidak menerapkan enkripsi penuh SQLCipher pada `notes.db`:** Catatan aplikasi ini adalah catatan kuliah non-finansial, sedangkan `android:allowBackup="false"` sudah mencegah ekstraksi lewat backup sistem. Menambah SQLCipher akan meningkatkan ukuran binary dan kompleksitas native di luar kebutuhan sprint.
> - **Tidak mem-pin sertifikat API pihak ketiga (Google Gemini):** Rotasi sertifikat CA pihak ketiga berada di luar kendali pengembang, sehingga *pinning* berisiko memutus akses seluruh pengguna saat sertifikat Google berganti.
