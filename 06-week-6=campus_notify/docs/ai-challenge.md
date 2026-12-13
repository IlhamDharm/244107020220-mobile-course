# AI Challenge — Week 6 Authentication, Security & FCM

## Prompt yang digunakan

```text
Aplikasi Flutter Campus Notification App.
Stack: firebase_messaging, flutter_local_notifications,
flutter_secure_storage, go_router, Riverpod.
Buatkan PushService dengan:
- requestPermission + getToken + onTokenRefresh (kirim ke POST /devices)
- onMessage (tampilkan local notification manual)
- onMessageOpenedApp + getInitialMessage (navigasi ke data.route)
- subscribe/unsubscribe topic pengumuman-kampus
- background handler top-level dengan @pragma('vm:entry-point')
Tandai bagian yang BERBEDA untuk Android 13+ vs iOS,
dan bagian yang tidak boleh mengakses BuildContext.
```

## Output awal AI yang diterima

Implementasi awal dibuat dalam beberapa bagian:

- `lib/data/token_store.dart` untuk penyimpanan access token dan refresh token memakai `flutter_secure_storage`.
- `lib/data/auth_repository.dart` untuk mock login dan refresh token.
- `lib/data/api_client.dart` untuk Dio interceptor yang memasang header `Authorization`, refresh satu kali saat `401`, lalu retry request.
- `lib/app_router.dart` dan `lib/routes.dart` untuk route guard dan konstanta route.
- `lib/notifications/push_service.dart` untuk permission, FCM token lifecycle, local notification foreground, klik background/terminated, dan topic messaging.
- `lib/notifications/route_from_message.dart` untuk parsing payload murni agar bisa diuji tanpa Firebase.

## Perbaikan manual

- Route string dipindahkan ke `lib/routes.dart` supaya GoRouter dan FCM deep link memakai sumber konstanta yang sama.
- Parsing `RemoteMessage.data` diekstrak menjadi fungsi murni `routeFromMessage(Map<String, dynamic>)`.
- Mapping `DioException` ke pesan ramah pengguna dipindahkan ke `lib/data/api_errors.dart`.
- Token FCM hanya ditampilkan dalam bentuk terpotong di UI, bukan token penuh.
- `onTokenRefresh` tidak hanya mencetak log; service menyediakan callback `onTokenChanged` untuk mengirim token ke backend `POST /devices` ketika endpoint tersedia.
- Background handler dibuat sebagai fungsi top-level dengan `@pragma('vm:entry-point')` dan tidak mengakses `BuildContext` atau Riverpod.
- Foreground notification ditampilkan manual dengan `flutter_local_notifications`.
- Unit test ditambahkan untuk route payload, auth state, logout, dan refresh/retry Dio.

## Bagian yang berbeda Android 13+ vs iOS

- Android 13+ membutuhkan runtime permission `POST_NOTIFICATIONS`. Permission dideklarasikan di `AndroidManifest.xml`, lalu diminta lewat `FirebaseMessaging.requestPermission()` dari tombol UI.
- iOS membutuhkan permission Apple Push Notification, APNs key di Firebase Console, capability Push Notifications, dan Background Modes untuk remote notifications.
- iOS/APNs belum bisa diuji dari repository ini tanpa konfigurasi Apple Developer dan APNs.

## Bagian yang tidak boleh mengakses BuildContext

- `firebaseMessagingBackgroundHandler(RemoteMessage message)` berjalan di background isolate, sehingga tidak boleh mengakses `BuildContext`, GoRouter langsung, atau Riverpod provider.
- Navigasi dilakukan di handler klik foreground/background/terminated pada isolate utama melalui callback route.

## Checklist verifikasi AI

| Item | Status | Catatan |
| --- | --- | --- |
| Background handler top-level + `@pragma` | Ya | Ada di `push_service.dart`. |
| `onTokenRefresh` mengirim token baru | Siap | Callback `onTokenChanged` disediakan; jika backend belum ada, UI memberi status endpoint belum dikonfigurasi. |
| Foreground memakai local notification manual | Ya | `FirebaseMessaging.onMessage` memanggil `_showForegroundMessage`. |
| Klik foreground/background/terminated masuk route | Ya secara kode | Perlu bukti manual setelah Firebase dikonfigurasi. |
| Token/secret tidak hardcode dan tidak di-log penuh | Ya | Token hanya preview 12 karakter di UI. |
| Minimal 2 test lulus | Ya | `flutter test` mencakup route, sesi, dan refresh. |

## Keputusan final

Implementasi mock auth dipertahankan agar praktikum dapat dijalankan tanpa backend. Integrasi FCM sudah disiapkan, tetapi pengujian notifikasi nyata memerlukan `google-services.json` dan project Firebase milik pengguna. Selama konfigurasi Firebase belum ditambahkan, aplikasi tetap berjalan dan menampilkan pesan status bahwa FCM belum siap.
