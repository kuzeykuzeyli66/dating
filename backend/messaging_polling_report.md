# Mesajlaşma Polling Analiz Raporu

## Özet
Mesajlaşma ekranında yapılan inceleme sonucunda, uygulamanın yeni mesajları kontrol etme mekanizması (polling) aşağıdadır:

- **Süre (Gecikme):** **15 Saniye**
- **Mekanizma:** `Timer.periodic` kullanılarak her 15 saniyede bir tetikleniyor.
- **Dosya Konumu:** `lib/screens/chat/chat_screen.dart` (Satır 886)

## Detaylar
Uygulama, `_startPolling` metodunu kullanarak periyodik bir zamanlayıcı başlatmaktadır. Bu zamanlayıcı her **15 saniyede bir** çalışarak `_loadMessagesQuietly` fonksiyonunu çağırır ve sunucudan yeni mesaj olup olmadığını kontrol eder.

Bu nedenle, size yeni bir mesaj geldiğinde, bu mesajı ekranınızda görmeniz **0 ile 15 saniye arasında** sürebilir.

**İlgili Kod Parçası:**
```dart
  /// Mesaj polling başlat - 15 saniyede bir yeni mesajları kontrol et (pil tasarrufu)
  void _startPolling() {
    _pollingTimer = Timer.periodic(
      const Duration(seconds: 15), // <--- BURASI
      (_) => _loadMessagesQuietly(),
    );
  }
```
