# Risk Register & Mini Project Trade-Off — Week 15

Dokumen ini mencatat status risiko sisa (*residual risks*), keputusan penerimaan risiko (*risk acceptance*) beserta justifikasinya, serta rencana verifikasi keamanan untuk satu sprint ke depan.

---

## 1. Risk Register (Risiko Sisa & Keputusan)

| ID | Risiko Sisa | Kategori OWASP | Tingkat Sisa | Keputusan | Justifikasi & Rencana Tindak Lanjut |
| :--- | :--- | :---: | :---: | :---: | :--- |
| **RSK-01** | Database lokal SQLite (`notes.db`) tidak dienkripsi penuh dengan SQLCipher | M9 | Rendah–Sedang | **Diterima Sementara** | Data catatan bersifat offline akademik non-finansial, sedangkan `android:allowBackup="false"` sudah memblokir ekstraksi backup sistem. Enkripsi penuh SQLCipher akan dievaluasi bila aplikasi mulai menyimpan data konfidensial/kesehatan. |
| **RSK-02** | Endpoint lokal 9Router (`http://localhost:20128/v1`) menggunakan HTTP jika dijalankan di mesin lokal pengembang | M5 | Rendah | **Diterima (Dev Only)** | `network_security_config.xml` memblokir cleartext di build release Android (`cleartextTrafficPermitted="false"`). Di produksi, pengguna wajib memakai gateway HTTPS. |
| **RSK-03** | Release signing pada `build.gradle.kts` masih memakai debug key sebelum rilis Play Store | M8 | Sedang | **Mitigasi Terjadwal** | AAB/APK saat ini hanya untuk verifikasi internal & CI/CD. Sebelum rilis publik, *upload keystore* akan disimpan di GitHub Actions Secrets, bukan di repository. |
| **RSK-04** | `buildPinnedDio` belum disambungkan ke certificate PEM produksi karena aplikasi belum memiliki domain backend sendiri | M5 | Rendah | **Diterima Sementara** | Helper pinning siap pakai tersedia di `lib/security/pinned_http_client.dart`. Jangan mem-pin sertifikat domain pihak ketiga (Google Gemini) karena rotasi sertifikatnya di luar kendali kita. |
| **RSK-05** | 34 paket dependensi memiliki versi minor/major lebih baru di `pub.dev` (`flutter pub outdated`) | M2 | Rendah | **Diterima & Dipantau** | Versi saat ini terkunci di `pubspec.lock` dan terverifikasi lulus 52 test. Pembaruan dilakukan bertahap per sprint agar tidak memicu *breaking change* seperti perubahan API `flutter_secure_storage` v11. |

---

## 2. Mini Project / Industry Challenge: Aplikasi Catatan Akademik & Asisten AI Kampus

### Tiga Aset Paling Kritis
1. **API Key Pengguna (`ai_api_key`)** — kebocoran menyebabkan penyalahgunaan kuota dan tagihan tidak sah (M1/M5).
2. **Data Catatan Lokal Mahasiswa (`notes.db`)** — berisi catatan kuliah/tugas pribadi yang wajib dilindungi sesuai prinsip *data minimization* & UU No. 27 Tahun 2022 tentang PDP (M6/M9).
3. **Biner Rilis & Integritas Dependensi (`app-release.aab` & `pubspec.lock`)** — modifikasi biner atau paket rentan mengancam seluruh pengguna (M2/M7).

### Dua Kontrol Wajib & Dua Risiko yang Sadar Diterima
- **Kontrol Wajib Diterapkan:**
  1. Penyimpanan kredensial terenkripsi OS melalui `FlutterSecureStorage` / `TokenStore` + penghapusan API key dari query string URL.
  2. Konfigurasi manifest keras (`allowBackup="false"`, `usesCleartextTraffic="false"`) serta sanitasi log (`TelemetryService.sanitizeLogContext`) dan obfuscation build release (`--obfuscate --split-debug-info`).
- **Risiko yang Secara Sadar Diterima:**
  1. Tidak mengenkripsi penuh `notes.db` dengan SQLCipher pada tahap ini (kompleksitas native library & ukuran APK bertambah).
  2. Tidak mem-pin sertifikat API pihak ketiga (Gemini), karena rotasi CA pihak ketiga di luar kendali tim dapat memutus akses pengguna (*operational availability risk*).

### Rencana Verifikasi Satu Sprint (2 Minggu)
1. **Hari 1–3:** Integrasi *secret scanning* dan `flutter analyze --fatal-infos` + `flutter test` otomatis di GitHub Actions CI.
2. **Hari 4–7:** Uji dinamis pada emulator/perangkat uji untuk memverifikasi `allowBackup="false"` dan inspeksi simbol hasil `--obfuscate`.
3. **Hari 8–10:** Audit `flutter pub outdated` & peninjauan ulang *risk register* sebelum rilis ke track *Internal testing*.

### Trade-Off: Keamanan, Kegunaan, dan Jadwal Pengembangan
- Menolak menyimpan API key di URL dan memblokir backup sistem memberikan peningkatan keamanan besar dengan dampak nol terhadap kenyamanan pengguna.
- Sebaliknya, menunda enkripsi penuh SQLite (SQLCipher) dan menghindari *pinning* domain pihak ketiga menjaga jadwal sprint tetap realistis, ukuran aplikasi ringan, serta mencegah gangguan ketersediaan layanan saat sertifikat eksternal berganti.
