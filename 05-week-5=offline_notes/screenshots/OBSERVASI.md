# Observasi Praktikum 3

Catatan hasil yang diharapkan saat demonstrasi pada perangkat/emulator. Screenshot harus diambil langsung dari aplikasi yang dijalankan dan disimpan di folder ini.

| Tahap | Hasil observasi yang harus terlihat | Screenshot |
|---|---|---|
| Posts dengan koneksi | Saat pertama kali cache kosong, posts diambil dari JSONPlaceholder dan disimpan lokal; kunjungan berikutnya menampilkan cache lebih dahulu saat refresh berjalan. | `posts-cache.png` |
| Catatan dirty/offline | Catatan baru tetap tampil dari SQLite saat **Paksa mode offline** aktif; badge `Dirty` dan penghitung dirty menunjukkan jumlah yang sama. | `notes-before-sync.png` |
| Sesudah sync | Setelah offline dinonaktifkan dan sync selesai, penghitung dirty menjadi `0` dan catatan berlabel `Tersinkron`. | `notes-after-sync.png` |

**Status screenshot:** belum direkam dalam sesi ini karena aplikasi belum dijalankan pada perangkat/emulator dengan UI yang dapat diambil. Jangan gunakan gambar ilustrasi sebagai bukti observasi.

Aturan konflik yang diuji: *last-write-wins* berdasar `updated_at`. Implementasi hanya menghapus dirty jika timestamp catatan masih sama seperti snapshot yang disinkronkan; edit yang terjadi selama sync tetap dirty.
