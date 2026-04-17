# DatingTP - Push Notification Kurulum Rehberi

Bu dokümanda, DatingTP projesine push notification (anlık bildirim) sistemini nasıl kuracağınızı adım adım öğreneceksiniz.

---

## 📋 Gereksinimler

- **Firebase Projesi** (Google Cloud Console)
- **PHP 8.0+** ve Composer
- **Android Studio** (Android) veya **Xcode** (iOS)
- **Flutter 3.9.2+**

---

## Faz 1: Firebase Projesi Kurulumu

### Adım 1.1: Firebase Console'da Proje Oluştur

1. [Firebase Console](https://console.firebase.google.com/) adresine gidin
2. **"Add project"** (Proje ekle) tıklayın
3. Proje adı: `DatingTP` (veya tercih ettiğiniz bir isim)
4. Google Analytics'i aktif edin (isteğe bağlı)
5. Projeyi oluştur

### Adım 1.2: Android App Ekle

1. Firebase projesinde **"Add app"** → **Android** seçin
2. **Android package name**: `com.datingtp.app` (veya `android/app/build.gradle` içindeki `applicationId`)
3. App nickname: `DatingTP Android`
4. `google-services.json` dosyasını indirin
5. Bu dosyayı `android/app/` klasörüne kopyalayın

### Adım 1.3: iOS App Ekle

1. Firebase projesinde **"Add app"** → **iOS** seçin
2. **iOS bundle ID**: `com.datingtp.app` (veya Xcode'daki bundle identifier)
3. `GoogleService-Info.plist` dosyasını indirin
4. Xcode'da Runner projesine sağ tıklayıp "Add Files to Runner" ile ekleyin

### Adım 1.4: Service Account JSON Key Oluştur

1. Firebase Console'da **Project Settings** (Ayarlar) → **Service Accounts** sekmesine gidin
2. **"Generate New Private Key"** tıklayın
3. Onaylayıp JSON dosyasını indirin
4. Dosya adını `firebase-service-account.json` yapın
5. Bu dosyayı `backend/config/` klasörüne kopyalayın

**⚠️ GÜVENLİK UYARISI:**
```bash
# .gitignore dosyasına ekleyin:
backend/config/firebase-service-account.json
```

---

## Faz 2: Backend Kurulumu

### Adım 2.1: Composer Dependency Yükle

```bash
cd backend
composer install
```

Bu komut `google/apiclient` kütüphanesini yükleyecektir.

### Adım 2.2: Database Migration'ları Çalıştır

SQL migration dosyalarını veritabanınızda çalıştırın:

```bash
# user_devices tablosunu oluştur
mysql -u kullanici_adi -p veritabani_adi < database/migrations/create_user_devices_table.sql

# notifications tablosunu güncelle
mysql -u kullanici_adi -p veritabani_adi < database/migrations/alter_notifications_table.sql
```

### Adım 2.3: API Routes Güncelle

`backend/routes/api.php` dosyasına şu rotaları ekleyin:

```php
// Device token kaydetme
$router->post('/users/device-token', [UserController::class, 'saveDeviceToken'], [AuthMiddleware::class]);

// Admin broadcast notification
$router->post('/admin/notifications/send', [AdminController::class, 'sendBroadcastNotification'], [AuthMiddleware::class, AdminMiddleware::class]);
```

### Adım 2.4: Firebase Project ID'yi Ayarla

`backend/config/app.php` dosyasını açın (yoksa oluşturun):

```php
<?php
return [
    'jwt' => [
        'secret' => 'YOUR_SECRET_KEY',
        'algorithm' => 'HS256',
        'access_token_ttl' => 3600, // 1 saat
        'refresh_token_ttl' => 2592000, // 30 gün
        'issuer' => 'DatingTP',
    ],
    
    'firebase' => [
        'project_id' => 'datingtp-xxxxx', // Firebase Console'dan alın
    ],
];
```

**Firebase Project ID'yi bulmak için:**
- Firebase Console → Project Settings → `Project ID` değerini kopyalayın

---

## Faz 3: Flutter Kurulumu

### Adım 3.1: Dependencies Yükle

```bash
cd ..  # Proje kök dizinine dön
flutter pub get
```

### Adım 3.2: Firebase CLI Kurulumu (İsteğe Bağlı)

FlutterFire CLI ile otomatik yapılandırma:

```bash
# Firebase CLI ve FlutterFire CLI yükle
npm install -g firebase-tools
dart pub global activate flutterfire_cli

# Firebase login
firebase login

# Firebase config oluştur
flutterfire configure
```

---

## Faz 4: Platform Konfigürasyonları

### Android (android/app/build.gradle)

`android/app/build.gradle` dosyasının en altına ekleyin:

```gradle
apply plugin: 'com.google.gms.google-services'
```

`android/build.gradle` dosyasına (proje seviyesi):

```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.0'
    }
}
```

### iOS (Minimum Deployment Target)

Xcode'da:
1. Runner → Targets → Runner → General
2. **Minimum Deployments** → **iOS 12.0** veya üstü

### APNS Sertifikası (iOS Production için)

1. [Apple Developer](https://developer.apple.com/account/) → Certificates
2. **APNs Key** oluştur
3. `.p8` dosyasını indirin
4. Firebase Console → Project Settings → Cloud Messaging → **Apple App**
5. APNs Auth Key'i yükleyin

---

## Faz 5: Test Etme

### Test 1: Android Cihazda Test

1. Android cihazı USB ile bağlayın (veya emülatör başlatın)
2. Uygulamayı çalıştırın:
   ```bash
   flutter run
   ```
3. İlk açılışta **bildirim izni** isteyecek → **İzin ver**
4. `flutter` console'da şu log'u göreceksiniz:
   ```
   I/flutter (12345): FCM Token: eF1a...xyz
   ```

### Test 2: Backend'den Manuel Bildirim Gönder

Postman veya cURL ile test:

```bash
curl -X POST https://yourdomain.com/api/admin/notifications/send \
  -H "Authorization: Bearer ADMIN_ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test Bildirimi",
    "body": "Push notification çalışıyor!",
    "target": "all"
  }'
```

### Test 3: Uygulama Kapalıyken Bildirim

1. Uygulamayı kapatın (swipe ile)
2. Admin panelden test bildirimi gönderin
3. Cihazda bildirim gelmelidir ✅

---

## 📁 Dosya Yapısı Özeti

```
DatingTP/
├── backend/
│   ├── Services/
│   │   ├── FCMService.php ✅
│   │   └── NotificationService.php ✅
│   ├── Controllers/Api/V1/
│   │   ├── UserController.php (saveDeviceToken eklendi) ✅
│   │   └── AdminController.php (sendBroadcastNotification eklendi) ✅
│   ├── config/
│   │   ├── app.php (firebase project_id)
│   │   └── firebase-service-account.json (Manuel eklenecek) ⚠️
│   ├── admin/
│   │   └── send_notification.php ✅
│   └── composer.json ✅
├── lib/
│   ├── main.dart (Firebase init eklendi) ✅
│   └── services/
│       └── notification_service.dart ✅
├── android/
│   ├── app/
│   │   ├── google-services.json (Manuel eklenecek) ⚠️
│   │   └── src/main/AndroidManifest.xml ✅
│   └── build.gradle (google-services plugin eklenmeli) ⚠️
├── ios/
│   └── Runner/
│       ├── GoogleService-Info.plist (Manuel eklenecek) ⚠️
│       └── Info.plist ✅
└── database/
    └── migrations/
        ├── create_user_devices_table.sql ✅
        └── alter_notifications_table.sql ✅
```

---

## ⚠️ Sık Karşılaşılan Sorunlar

### Sorun 1: "Firebase service account file not found"
**Çözüm:** `firebase-service-account.json` dosyasını `backend/config/` klasörüne kopyaladığınızdan emin olun.

### Sorun 2: Android'de bildirim gelmiyor
**Çözüm:**
- `google-services.json` doğru klasörde mi kontrol edin
- `android/app/build.gradle` sonunda `apply plugin: 'com.google.gms.google-services'` var mı?
- Android 13+ cihazda `POST_NOTIFICATIONS` izni verilmiş mi?

### Sorun 3: iOS'ta bildirim gelmiyor
**Çözüm:**
- `GoogleService-Info.plist` Xcode projesine eklenmiş mi?
- APNS sertifikası Firebase'e yüklenmiş mi?
- `Info.plist` içinde `UIBackgroundModes` → `remote-notification` var mı?

---

## 🚀 Canlıya Alma Kontrol Listesi

- [ ] Firebase Production projesi oluşturuldu
- [ ] Android ve iOS uygulamaları Firebase'e eklendi
- [ ] Service Account JSON backend'e eklendi
- [ ] Database migration'ları çalıştırıldı
- [ ] Composer dependencies yüklendi
- [ ] Flutter dependencies yüklendi (`flutter pub get`)
- [ ] Android `google-services.json` eklendi
- [ ] iOS `GoogleService-Info.plist` eklendi
- [ ] iOS APNS sertifikası Firebase'e yüklendi
- [ ] Test bildirimi başarıyla gönderildi (Android & iOS)
- [ ] Uygulama kapalıyken bildirim testi yapıldı

---

## 📞 Destek

Sorun yaşarsanız:
1. `backend/logs/fcm_errors.log` dosyasını kontrol edin
2. Flutter console çıktısını inceleyin (`flutter run --verbose`)
3. Firebase Console → Cloud Messaging → Usage Statistics'i kontrol edin

**Başarılar! 🎉**
