# Story İzleme - Kredi Düşme Analizi

**Dosya:** `backend/Controllers/Api/V1/StoryController.php`
**Metot:** `view` (Satır 232)

Bu rapor, kodda herhangi bir değişiklik yapılmadan, mevcut sistemin nasıl çalıştığını açıklamaktadır.

## 1. Maliyet Ne Kadar ve Nereden Geliyor?
Sistem, story izleme maliyetini şu kod satırı ile belirler:
```php
$storyCost = (int) SettingsService::get('cost_view_story', 3);
```
*   **Ayar Anahtarı:** `cost_view_story`
*   **Varsayılan Değer:** Eğer ayarlarda bu anahtar yoksa **3 Kredi**.
*   **Yönetim:** Admin panelindeki ayarlardan bu değeri değiştirebilirsiniz. Eğer panelde yoksa veritabanında `system_settings` tablosundan eklemeniz gerekir.

## 2. Kredi Ne Zaman Düşüyor?
Kredi düşme işlemi **sadece aşağıdaki şartların hepsi** sağlandığında gerçekleşir:

1.  **Daha Önce İzlenmemişse:**
    Sistem veritabanına sorar ("Bu kullanıcı bu story'yi daha önce izledi mi?"). Eğer izlediyse, ikinci kez kredi **DÜŞMEZ**.
    
2.  **Kendi Story'niz Değilse:**
    Kendi yüklediğiniz story'leri izlerken kredi **DÜŞMEZ**.

## 3. İşlem Akışı (Logic Flow)
1.  Kullanıcı bir story'ye "İzle" isteği atar.
2.  Sistem `cost_view_story` ayarına bakar (Bulamazsa 3 kabul eder).
3.  Veritabanından daha önce izlenip izlenmediğine bakar.
4.  Eğer ilk kez izleniyorsa:
    *   Kullanıcının bakiyesini kontrol eder (`Bakiye < Maliyet` ise hata verir).
    *   Bakiyeden maliyeti düşer (`spendCredits`).
    *   "İzlendi" kaydını veritabanına işler (ki bir daha düşmesin).

## Özet
Kullanıcı story izlediğinde kredi düşüyorsa; bu işlem **ilk kez izlediği** bir story olduğu içindir. Düşen miktar `cost_view_story` ayarıdır (varsayılan 3).
