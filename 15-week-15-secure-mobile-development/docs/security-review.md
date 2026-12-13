# Security Review & Hardening Report — Week 15

Dokumen ini mencatat hasil *security review* statis, temuan kerentanan, perbaikan (*hardening*) nyata pada kode dan konfigurasi, hasil *AI Challenge* beserta verifikasinya, serta bukti pengujian negatif dan regresi.

---

## 1. Pemeriksaan Statis Awal

Perintah pemeriksaan yang dijalankan pada `15-week-15-secure-mobile-development/`:
```powershell
flutter analyze --fatal-infos
flutter test --coverage
Select-String -Path "lib/**/*.dart" -Pattern "(api[_-]?key|secret|password|token)" -CaseSensitive:$false
```
**Hasil Scan Keyword Sensitif:** Seluruh kecocokan pada `lib/` hanya berupa nama kunci penyimpanan (`'ai_api_key'`, `'access_token'`, `'refresh_token'`), nama parameter header (`'x-goog-api-key'`), dan daftar kata kunci yang disamarkan pada `TelemetryService`. **Tidak ditemukan API key, password, atau token hardcoded di kode sumber.**

---

## 2. Daftar Temuan & Perbaikan Nyata (Hardening)

### `SEC-001` — API Key Gemini Dikirim Melalui URL Query String
| Field | Isi |
| :--- | :--- |
| **ID** | `SEC-001` (OWASP **M1**, **M5**) |
| **Temuan** | `AiService._callGeminiEndpoint()` menempelkan `apiKey` langsung di URL (`Uri.parse('$baseUrl?key=$apiKey')`) meskipun header `'x-goog-api-key'` sudah dikirim. |
| **Bukti Sebelum** | `lib/ai/ai_service.dart` baris 169: `final uri = Uri.parse('$baseUrl?key=$apiKey');` |
| **Dampak** | URL beserta query parameter sering tercatat pada log proxy jaringan, log HTTP server, dan stack trace crash, sehingga berisiko membocorkan API key pengguna. |
| **Kemungkinan / Severity** | Sedang / **Tinggi** |
| **Mitigasi (Sesudah)** | Menghapus `?key=$apiKey` pada `Uri.parse(baseUrl)` dan mengirim API key hanya melalui HTTP header `'x-goog-api-key'`. Memperbarui unit test `ai_service_test.dart` serta menambah uji negatif di `security_hardening_test.dart`. |
| **Status** | **Diperbaiki & Terverifikasi** (`flutter test` lulus) |

### `SEC-002` — Konfigurasi Android Mengizinkan Backup & Cleartext Traffic
| Field | Isi |
| :--- | :--- |
| **ID** | `SEC-002` (OWASP **M8**, **M5**) |
| **Temuan** | `AndroidManifest.xml` belum menetapkan `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, dan belum merujuk `@xml/network_security_config`. |
| **Bukti Sebelum** | `android/app/src/main/AndroidManifest.xml` tag `<application>` hanya berisi `label`, `name`, dan `icon`. |
| **Dampak** | Data SQLite dan preferensi lokal berisiko diekstrak melalui backup sistem (`adb backup`), dan aplikasi tidak secara eksplisit memblokir lalu lintas HTTP tanpa enkripsi TLS. |
| **Kemungkinan / Severity** | Sedang / **Tinggi** |
| **Mitigasi (Sesudah)** | Menambahkan `android:allowBackup="false"`, `android:usesCleartextTraffic="false"`, `android:networkSecurityConfig="@xml/network_security_config"` pada `AndroidManifest.xml`, serta membuat `android/app/src/main/res/xml/network_security_config.xml` dengan `cleartextTrafficPermitted="false"`. |
| **Status** | **Diperbaiki & Terverifikasi** (`flutter build` & manifest review) |

### `SEC-003` — Pesan Error HTTP 9Router Meneruskan Payload Mentah & Abstraksi `TokenStore`
| Field | Isi |
| :--- | :--- |
| **ID** | `SEC-003` (OWASP **M6**, **M9**) |
| **Temuan** | 1) `_ask9Router()` melempar `response.body` mentah ke dalam `Exception`, yang berisiko membocorkan token/email bila server mengembalikan detail otentikasi.<br>2) Belum ada kontrak `TokenStore` terpisah untuk menguji siklus hidup penyimpanan & penghapusan token saat logout. |
| **Bukti Sebelum** | `lib/ai/ai_service.dart` baris 122: `'Gagal memanggil 9Router (${response.statusCode}): ${response.body}'` |
| **Dampak** | Kebocoran PII atau bearer token pada log error/Crashlytics saat kegagalan otentikasi API. |
| **Kemungkinan / Severity** | Sedang / **Sedang** |
| **Mitigasi (Sesudah)** | 1) Membungkus `response.body` dengan `TelemetryService.sanitizeLogContext(response.body)`.<br>2) Membuat [`lib/security/secure_token_store.dart`](../lib/security/secure_token_store.dart) (`TokenStore` + `SecureTokenStore` menggunakan `FlutterSecureStorage(aOptions: AndroidOptions())`) dan uji `FakeTokenStore` pada `security_hardening_test.dart`. |
| **Status** | **Diperbaiki & Terverifikasi** (`security_hardening_test.dart` lulus) |

### `SEC-004` — Belum Ada Helper Certificate Pinning & Obfuscation Build Release
| Field | Isi |
| :--- | :--- |
| **ID** | `SEC-004` (OWASP **M5**, **M7**) |
| **Temuan** | Belum ada helper `Dio` dengan *certificate pinning* (`withTrustedRoots: false`) dan pipeline CI belum menggunakan flag `--obfuscate --split-debug-info=build/symbols`. |
| **Dampak** | Tanpa obfuscation, simbol Dart mudah dibaca pada APK/AAB release; tanpa helper pinning, endpoint privat belum terlindungi dari sertifikat CA palsu. |
| **Kemungkinan / Severity** | Rendah–Sedang / **Sedang** |
| **Mitigasi (Sesudah)** | Membuat [`lib/security/pinned_http_client.dart`](../lib/security/pinned_http_client.dart) (`buildPinnedDio` & `createPinnedHttpClient` dengan `badCertificateCallback = (_, _, _) => false`) dan menambahkan job `week15-security-hardening` di `.github/workflows/flutter-ci.yml` dengan `--obfuscate --split-debug-info=build/symbols`. |
| **Status** | **Diperbaiki & Terverifikasi** (`security_hardening_test.dart` & CI pipeline) |

---

## 3. AI Challenge: Review Keamanan dengan Verifikasi

### Prompt yang Digunakan (Kode Disamarkan)
```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, penyimpanan API key dengan flutter_secure_storage, HTTP client untuk AI API, AndroidManifest.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024). Untuk setiap temuan, berikan kategori, alasan, dampak, bukti yang perlu diperiksa, dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (sudah disamarkan):
- FlutterSecureStorage(aOptions: AndroidOptions(encryptedSharedPreferences: true))
- Uri.parse('$baseUrl?key=$apiKey') dengan header x-goog-api-key
- AndroidManifest <application> tanpa allowBackup / usesCleartextTraffic
```

### Hasil Verifikasi & Koreksi Terhadap Saran AI
| Saran / Temuan AI | Keputusan Verifikasi | Alasan Teknis |
| :--- | :---: | :--- |
| Pindahkan `apiKey` dari query string `?key=` ke header `x-goog-api-key` | **Diterima** | Terbukti di `lib/ai/ai_service.dart` bahwa `?key=` redundan dan berisiko terekam di log URL. Diperbaiki & diuji lewat `security_hardening_test.dart`. |
| Tambahkan `AndroidOptions(encryptedSharedPreferences: true)` pada `FlutterSecureStorage` | **Ditolak / Dikoreksi** | Saat diverifikasi terhadap `pubspec.yaml` (`flutter_secure_storage: ^11.2.0`), parameter `encryptedSharedPreferences` **sudah dihapus** di versi 11.2.0 (memicu error kompilasi `No named parameter with the name 'encryptedSharedPreferences'`). Versi 11 menggunakan enkripsi AES-GCM + Android Keystore secara bawaan lewat `const AndroidOptions()`. |
| Tambahkan `allowBackup="false"`, `usesCleartextTraffic="false"`, dan `networkSecurityConfig` | **Diterima** | Sesuai pedoman OWASP M8 & dokumentasi resmi Android Network Security Configuration. |

---

## 4. Keterbatasan Pengujian Perangkat

- Perangkat fisik/emulator Android yang di-*root* tidak digunakan pada sesi ini, sehingga verifikasi `adb shell run-as` dan inspeksi `unzip -l app-release.apk` dilakukan melalui review konfigurasi statis, analisis manifest, dan unit test negatif (`FakeTokenStore`, `PinnedHttpClient`, dan `_CapturingHttpClient`).
- Seluruh 52 unit & widget test (termasuk 4 test keamanan baru di [`test/unit/security_hardening_test.dart`](../test/unit/security_hardening_test.dart)) lulus 100% (`00:05 +52: All tests passed!`).
