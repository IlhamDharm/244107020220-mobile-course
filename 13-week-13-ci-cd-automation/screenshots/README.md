# Dokumentasi Bukti Pipeline CI/CD (Week 13 Screenshots)

Folder ini disiapkan untuk menyimpan tangkapan layar bukti eksekusi **GitHub Actions CI/CD** pada modul **#13 | CI/CD dan Otomatisasi**.

---

## Daftar Bukti yang Dilampirkan

| File Bukti | Deskripsi | Status |
| :--- | :--- | :---: |
| [`01_github_actions_run.png`](01_github_actions_run.png) | Tampilan tab **Actions** di GitHub saat workflow `Flutter CI #3` (`18b19c7`) selesai **Success** dalam `6m 30s` | **Tersimpan** |
| `02_android_artifacts.png` | Bagian **Artifacts** pada halaman run workflow yang menampilkan `android-builds` (`app-release.apk` & `app-release.aab`, ~80.8 MB) | *Opsional (terverifikasi via API)* |

---

## Cara Mengambil Screenshot Setelah Push ke GitHub

1. Jalankan `git add`, `git commit`, dan `git push origin main`.
2. Buka repository GitHub Anda (`https://github.com/ianmen10/244107020220-mobile-course`), lalu klik tab **Actions**.
3. Pilih workflow **Flutter CI** pada commit terbaru dan tunggu seluruh step selesai (centang hijau).
4. Ambil screenshot daftar step yang berhasil sebagai `01_github_actions_run.png`.
5. Scroll ke bagian **Artifacts**, pastikan `android-builds` muncul (berisi `app-release.apk` dan `app-release.aab`), lalu ambil screenshot sebagai `02_android_artifacts.png`.
