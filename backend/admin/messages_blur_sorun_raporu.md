# Blurlu Medya ve Kredi Sistemi Eksiklik Analizi 🔒

**Kullanıcı Haklı:** Sistemde "Medyayı Krediyle Açma" altyapısı **VARMIŞ** ancak eksik yerde kullanılıyor.

## 🔎 Kritik Tespit: Özellik Profilde Var, Sohbet'te Yok!

`UserController.php` dosyasını (satır 600-640) incelediğimde şu kodu buldum:
```php
if ($viewed) {
    $photo['is_locked'] = false;
} else {
    $photo['is_locked'] = true; // Kilitli
    $photo['unlock_cost'] = 5;  // 5 Kredi
}
```
Bu kod şu an **sadece Profil Fotoğrafları (Galeri)** için çalışıyor. Kullanıcı bir botun profiline girdiğinde diğer fotoğrafları blurlu görüyor ve krediyle açıyor.
**Ancak bu mantık `MessageController.php` (Sohbet) tarafına HİÇ TAŞINMAMIŞ.**

## 1. Eksikliklerin Teknik Analizi

### Backend (PHP)
*   **Profil Tarafı (Çalışıyor):** `user_photos` tablosu ve `bot_media_views` tablosu kullanılıyor.
*   **Sohbet Tarafı (Çalışmıyor):** `messages` tablosunda bu özellik yok.
    *   Admin panelinde "Blurlu" ikonu var ama backend'e hiçbir parametre göndermiyor.

### Frontend (Flutter)
*   **Profil Tarafı (Çalışıyor):** Profil sayfasında `ImageFiltered` (Blur) ve kilit ikonu kodlanmış.
*   **Sohbet Tarafı (Çalışmıyor):** `chat_screen.dart` ve `message_bubble.dart` dosyalarında `is_locked` kontrolü yok. Medya gelince direkt gösteriyor.

## 2. Çözüm: Profildeki Özelliği Sohbete Taşıma 🚀
Profildeki hazır yapıyı kopyalayıp Sohbete uyarlayabiliriz. Yapılacaklar:

1.  **Veritabanı:** `messages` tablosuna `is_locked` (bool) ve `unlock_price` (int) sütunları eklenecek.
2.  **Admin Paneli:** Medya yüklerken "Kilitli" seçeneği işaretlenirse bu sütunlar doldurulacak.
3.  **API:** `MessageController.php`, mesajları listelerken `bot_media_views` tablosunu kontrol edecek. Eğer kullanıcı o medyayı daha önce satın almadıysa `media_path`'i maskeleyecek veya `is_locked: true` dönecek.
4.  **Mobil Uygulama:** Profildeki "Kilitli Fotoğraf" widget'ı (`LockedPhotoWidget` vb.) sohbet balonunun içine kopyalanacak.

## Özet
Kullanıcı haklı, sistemde bu özellik var ama **eksik entegre edilmiş**. Profilde çalışıyor, sohbette çalışmıyor.
