# Dokumentasi Bukti Keamanan & Verifikasi (Week 15 Screenshots)

Folder ini menyimpan bukti hasil pemeriksaan statis, unit/negative test keamanan, dan pipeline CI/CD *hardened build* untuk modul **#15 | Secure Mobile Development**.

## Daftar Bukti

| File | Deskripsi | Status |
| :--- | :--- | :---: |
| [`01_security_tests.png`](01_security_tests.png) | Bukti eksekusi unit & negative tests keamanan (`security_hardening_test.dart` 4/4 & full regression 52/52 pass), path lokal disamarkan | **Tersimpan** |
| [`02_static_secret_scan.png`](02_static_secret_scan.png) | Bukti `dart format`, `flutter analyze --fatal-infos` (`0 issues`), dan secret keyword scan (`0 hardcoded credentials`) | **Tersimpan** |
| `03_week15_ci_hardened_build.png` | Tangkapan layar workflow GitHub Actions job `week15-security-hardening` (`--obfuscate --split-debug-info=build/symbols`) | *Opsional setelah push* |

> **Catatan Etika & Privasi:** Tidak ada API key, token, kredensial produksi, maupun data pribadi asli yang disertakan dalam tangkapan layar atau dokumen pada repository ini.
