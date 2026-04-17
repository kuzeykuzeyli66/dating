# Kilitli Medya Sistemi Entegrasyon Planı 🔒

Kullanıcı, profil fotoğraflarında bulunan "Kilitli/Blurlu Medya" özelliğinin, sohbet (chat) içerisindeki **Fotoğraf**, **Video** ve **Ses** dosyaları için de geçerli olmasını istemektedir.

## 1. Veritabanı Değişiklikleri (`messages` Tablosu)
Mesajın kilitli olup olmadığını ve açma bedelini tutacak sütunlar eklenecek.

- `ALTER TABLE messages ADD COLUMN is_locked TINYINT(1) DEFAULT 0`
- `ALTER TABLE messages ADD COLUMN unlock_price INT DEFAULT 5` (`messages.php`'den dinamik set edilebilir veya sistem ayarı kullanılabilir)

## 2. Backend Geliştirmesi (PHP)

### A. Admin Paneli (`admin/messages.php`)
- Medya yükleme formuna "🔒 Kilitli Gönder (Kredi İste)" checkbox'ı eklenecek.
- Form submit edildiğinde `message_type` ne olursa olsun (photo/video/audio), `is_locked` ve `unlock_price` veritabanına kaydedilecek.

### B. Message Controller (`MessageController.php`)
- `index` (mesaj listeleme) ve `show` metodlarında:
    - Kullanıcının o medyayı daha önce satın alıp almadığı kontrol edilecek (`bot_media_views` tablosu veya benzeri bir `unlocked_messages` tablosu gerekebilir).
    - **Eğer satın almadıysa:** `is_locked: true` ve `media_path`: **MASKELENECEK** (veya frontend path'i alsa bile göstermemeli, güvenlik için backend maskelemesi daha iyi).
    - **Eğer satın aldıysa:** `is_locked: false` ve orijinal `media_path` dönecek.

### C. Unlock API (`MessageController.php`)
- Yeni bir endpoint: `POST /messages/{id}/unlock`
- Kullanıcı kredisini kontrol et -> Düş -> `bot_media_views` (veya yeni tablo) kaydı oluştur -> Başarılı dön.

## 3. Frontend Geliştirmesi (Flutter)

### A. Model Güncellemesi (`message.dart`)
- `isLocked` (bool) ve `unlockPrice` (int) alanları eklenecek.

### B. Chat Ekranı (`chat_screen.dart` & `message_bubble.dart`)
- **Fotoğraf:** `isLocked` ise üzerine `BackdropFilter` (Blur) + Kilit İkonu + "5 Kredi ile Aç" butonu.
- **Video:** `isLocked` ise Thumbnail + Blur + Play butonu yerine Kilit butonu.
- **Ses:** `isLocked` ise Player gizlenecek + "Sesli Mesajı Dinle (5 Kredi)" butonu.

### C. Satın Alma Akışı
- Butona basınca -> "5 Kredi harcanacak, onaylıyor musunuz?" Dialog.
- Onay -> API `unlock` isteği -> Başarılı ise arayüzde kilidi kaldır (veya mesajı reload et).

## 4. Adım Adım Uygulama Sırası
1.  **DB:** SQL komutunu çalıştır (`is_locked`, `unlock_price`).
2.  **Model:** `Message` modelini güncelle.
3.  **Backend:** `messages.php` formunu güncelle.
4.  **API:** `MessageController::send` ve `index` metodlarını güncelle.
5.  **API:** `unlockMessage` endpoint'ini yaz.
6.  **Flutter:** `MessageBubble` widget'ını kilitli duruma göre yeniden tasarla.
