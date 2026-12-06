# Week 13 — CI/CD dan Otomatisasi (GitHub Actions)

## Identitas Mahasiswa
- **Nama:** Ilham Dharma A
- **NIM:** 244107020220
- **Program Studi:** D4 Teknik Informatika
- **Mata Kuliah:** Pemrograman Mobile
- **Modul Praktikum:** `#13 | CI/CD dan Otomatisasi`

---

## 1. Deskripsi Proyek

Folder ini berisi implementasi praktikum **#13 | CI/CD dan Otomatisasi** pada proyek *Campus Notes & AI Assistant*. Fokus utama modul ini adalah mengotomatiskan seluruh rangkaian pemeriksaan kualitas kode (*Continuous Integration*) serta pembangunan artefak rilis Android APK dan App Bundle (*Continuous Delivery*) menggunakan **GitHub Actions**.

Dengan pipeline CI/CD pada [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml), setiap `push` atau `pull_request` ke branch `main` secara otomatis menjalankan pemeriksaan format, analisis statis ketat (`--fatal-infos`), 44 unit & widget test beserta cakupan kode (`--coverage`), hingga membangun dan mengunggah artefak rilis Android (`app-release.apk` & `app-release.aab`).

---

## 2. Arsitektur Pipeline CI/CD

```text
[Commit / Pull Request ke branch main]
                │
                ▼
  ┌─────────────────────────────┐
  │  GitHub Actions Trigger     │  (push, pull_request, workflow_dispatch)
  │  Permission: contents: read │  (Least privilege + concurrency cancel-in-progress)
  └─────────────┬───────────────┘
                │
                ▼
  ┌─────────────────────────────┐
  │  Runner: ubuntu-latest      │
  │  1. actions/checkout@v4     │
  │  2. actions/setup-java@v4   │  (Temurin Java 17)
  │  3. flutter-action@v2       │  (Flutter stable + cache)
  └─────────────┬───────────────┘
                │
                ▼
  ┌─────────────────────────────┐
  │  Quality Gate (CI Checks)   │
  │  - flutter pub get          │
  │  - dart format --set-exit.. │
  │  - flutter analyze --fatal  │
  │  - flutter test --coverage  │
  └─────────────┬───────────────┘
                │ (Jika semua lulus)
                ▼
  ┌─────────────────────────────┐
  │  Build & Artifact (CD)      │
  │  - flutter build apk        │
  │  - flutter build appbundle  │
  │  - upload-artifact@v4       │  -> android-builds (retention: 7 hari)
  └─────────────────────────────┘
```

---

## 3. Konfigurasi Workflow GitHub Actions

File workflow berada di root repository: [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml) agar dapat dikenali dan dieksekusi langsung oleh GitHub Actions, dengan `working-directory: 13-week-13-ci-cd-automation`.

Ringkasan konfigurasi utama:
- **Event pemicu (`on`):** `push` ke `main`, `pull_request` ke `main`, dan `workflow_dispatch` (eksekusi manual dari tab Actions).
- **Keamanan izin (`permissions`):** `contents: read` (prinsip *least privilege*).
- **Concurrency:** `cancel-in-progress: true` agar run lama pada branch/PR yang sama otomatis dibatalkan saat ada commit baru.
- **Artefak (`actions/upload-artifact@v4`):** Mengunggah `app-release.apk` dan `app-release.aab` ke dalam paket artefak bernama `android-builds` dengan `if-no-files-found: error` dan `retention-days: 7`.

---

## 4. Pemeriksaan yang Dijalankan

| Tahap | Perintah | Fungsi |
| :--- | :--- | :--- |
| **1. Resolusi Dependensi** | `flutter pub get` | Mengunduh paket sesuai `pubspec.yaml` & `pubspec.lock`. |
| **2. Pemeriksaan Format** | `dart format --output=none --set-exit-if-changed .` | Memastikan seluruh kode mengikuti standar formatting Dart (gagal jika ada file belum terformat). |
| **3. Analisis Statis Ketat** | `flutter analyze --fatal-infos` | Mendeteksi error, warning, maupun lint info sebelum kode di-merge. |
| **4. Pengujian & Cakupan** | `flutter test --coverage` | Menjalankan seluruh 44 unit & widget test sekaligus menghasilkan `coverage/lcov.info`. |
| **5. Build APK Rilis** | `flutter build apk --release` | Menghasilkan APK untuk instalasi & pengujian internal. |
| **6. Build App Bundle (AAB)** | `flutter build appbundle --release` | Menghasilkan AAB sesuai standar distribusi Google Play. |

---

## 5. Versioning & Rencana Rilis Berikutnya

Aplikasi menerapkan **Semantic Versioning** (`MAJOR.MINOR.PATCH+BUILD_NUMBER`) pada [`pubspec.yaml`](pubspec.yaml):

- **Versi Sebelumnya (Week 12):** `1.0.0+1`
- **Versi Saat Ini (Week 13):** `1.1.0+2` *(Minor bump karena penambahan pipeline otomatisasi CI/CD dan kenaikan build number)*
- **Rencana Versi Berikutnya:** `1.1.1+3` *(Patch & build number bump untuk perbaikan konfigurasi signing rilis / bug fix)* atau `1.2.0+3` *(jika ada penambahan fitur baru)*.
- **Strategi Tagging:** Rilis yang sudah lolos seluruh pemeriksaan CI ditandai dengan tag Git seperti `v1.1.0` pada commit yang terverifikasi hijau agar source code, log pipeline, dan artefak dapat ditelusuri.

---

## 6. Risiko Keamanan yang Masih Perlu Ditangani

1. **Signing Config Masih Menggunakan Debug Key (`build.gradle.kts`):**
   - Pada `android/app/build.gradle.kts`, blok `buildTypes.release` masih menggunakan `signingConfigs.getByName("debug")`. Sebelum rilis ke Google Play Store, diperlukan **release keystore** (`.jks`) yang disimpan secara aman di **GitHub Actions Secrets** (misalnya `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) dan diinjeksi hanya pada workflow rilis yang dibatasi.
2. **Keamanan Secrets pada Pull Request dari Fork:**
   - Pull request dari repository fork tidak boleh memiliki akses ke GitHub Secrets produksi untuk mencegah eksfiltrasi credential melalui modifikasi skrip workflow.
3. **Keterbatasan `--dart-define` untuk Rahasia:**
   - Nilai yang diteruskan melalui `--dart-define` saat build dikompilasi ke dalam biner aplikasi klien sehingga tetap berpotensi diekstrak melalui *reverse engineering*. API key sensitif harus dikelola di backend/proxy server atau penyimpanan lokal pengguna terenkripsi (`FlutterSecureStorage`), bukan ditanam permanen di binary CI.
4. **Kebocoran Log Pipeline:**
   - Workflow harus memastikan token atau isi variabel sensitif tidak pernah dicetak ke stdout (`echo`) saat proses build berlangsung.

---

## 7. Bukti Verifikasi Lokal (Sebelum Push)

Seluruh pemeriksaan CI telah diverifikasi secara lokal di folder `13-week-13-ci-cd-automation`:

### 1. Format Kode (`dart format --output=none --set-exit-if-changed .`):
```text
Formatted 28 files (0 changed) in 0.39 seconds.
Exit code: 0
```

### 2. Analisis Statis (`flutter analyze --fatal-infos`):
```text
Analyzing 13-week-13-ci-cd-automation...                        
No issues found! (ran in 93.1s)
```

### 3. Pengujian & Cakupan (`flutter test --coverage`):
```text
00:13 +44: All tests passed!
```

### 4. Bukti GitHub Actions & Artefak:
- **Repository:** `https://github.com/IlhamDharm/244107020220-mobile-course`
- **Workflow:** `.github/workflows/flutter-ci.yml` (`Flutter CI #3`)
- **Commit:** `18b19c7` (*`fix(week13): pin Flutter 3.47.2 in CI workflow to match local toolchain`*)
- **Run ID & Status:** `#47657623975` — **Success** (`6m 30s`)
- **Artefak Rilis (`android-builds`):** Tersedia untuk diunduh (ukuran arsip `80.8 MB` / `84,759,439 bytes`, berisi `app-release.apk` dan `app-release.aab`, masa simpan 7 hari).

<img src="screenshots/01_github_actions_run.png" width="700" alt="GitHub Actions Flutter CI Success"/>

---

## 8. Jawaban Pertanyaan Refleksi Modul 13

### 1. Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?
> **Jawaban:**
> Pipeline CI secara otomatis mendeteksi beberapa kategori masalah sebelum kode masuk ke branch `main`:
> - **Pelanggaran Format Kode (`dart format`):** File yang tidak terformat sesuai standar Dart langsung ditolak oleh flag `--set-exit-if-changed` sehingga menjaga konsistensi gaya kode tim.
> - **Peringatan & Info Analisis Statis (`flutter analyze --fatal-infos`):** Import yang tidak terpakai, variabel mati, penggunaan API usang (*deprecated*), hingga potensi null-safety atau lint ringan langsung gagal karena `--fatal-infos` memperlakukan setiap info sebagai error.
> - **Regresi Fungsional (`flutter test --coverage`):** Perubahan logika bisnis, validasi input, atau UI yang merusak salah satu dari 44 unit & widget test akan menggagalkan job sebelum tahap build APK/AAB dijalankan.
> - **Kegagalan Kompilasi Android (`flutter build apk/appbundle`):** Ketidakcocokan dependensi Gradle, konfigurasi `AndroidManifest.xml`, atau versi SDK/Java terdeteksi lebih awal di runner `ubuntu-latest`.

### 2. Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?
> **Jawaban:**
> Untuk menyelidiki kegagalan build secara cepat dan akurat, informasi yang dibutuhkan meliputi:
> - **Commit SHA, Branch, dan Pemicu Event (`push` / `pull_request`):** Untuk mengetahui perubahan kode terakhir yang menyebabkan kegagalan.
> - **Log Step yang Gagal pada Tab Actions:** Pesan error spesifik beserta *stack trace* (misalnya baris kode yang gagal di `flutter analyze`, nama test yang gagal di `flutter test`, atau error Gradle pada `flutter build`).
> - **Versi Lingkungan Runner:** Versi Flutter SDK, Dart SDK, Java (`setup-java`), dan OS runner (`ubuntu-latest`) untuk mereproduksi kondisi yang sama di lokal.
> - **Diff Perubahan (`git diff`) & `pubspec.lock`:** Untuk memeriksa apakah kegagalan berasal dari perubahan kode aplikasi atau pembaruan versi paket dependensi.

### 3. Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?
> **Jawaban:**
> Meskipun CI/CD telah mengotomatiskan pengujian dan build APK/AAB, bagian berikut tetap memerlukan persetujuan dan pemeriksaan manual sebelum rilis ke pengguna:
> - **Penandatanganan Rilis (*Release Signing*) & Persetujuan Deploy:** Pengaksesan *production keystore* dan pengiriman ke Google Play Console memerlukan persetujuan manual (*environment protection rules / manual approval*).
> - **Pengujian Perangkat Fisik & Eksplorasi UX:** Pengujian manual pada perangkat Android nyata untuk memverifikasi performa animasi, tata letak di berbagai ukuran layar, izin (*permissions*), dan perilaku jaringan/offline nyata.
> - **Audit Keamanan, Privasi, & Kepatuhan Store:** Peninjauan izin aplikasi, kebijakan privasi, metadata Play Store, catatan rilis (*release notes*), serta pengecekan tidak adanya secret/API key yang bocor di binary.
