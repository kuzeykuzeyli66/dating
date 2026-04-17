# Profil Güncelleme Maliyet Analizi ve Düzeltme Raporu

**Tespit:** Mevcut sistemde "İlginç Hikaye" (Interesting Story) güncellemesi sunucu tarafında **kod içine gömülü olarak** ücretsiz (0 kredi) yapılmıştır. Biyografi ise Frontend tarafında "ilk sefer ücretsiz" mantığıyla çalışırken, sunucu tarafında ayara bağlıdır.

Bu raporda, her iki işlemin de **Admin Panelinden yönetilebilir** ve **her zaman ücretli** (veya panele göre ücretli) olmasını sağlayacak değişiklikler listelenmiştir.

## 1. Backend (Sunucu) Tarafındaki Düzeltmeler

**Dosya:** `backend/Controllers/Api/V1/UserController.php`

### Sorun: İlginç Hikaye (Interesting Story) Hardcoded Ücretsiz
`updateInterestingStory` metodu (Satır 323 civarı), kredi kontrolü yapmadan ve doğrudan `credits_spent => 0` döndürerek işlemi gerçekleştirmektedir.

**Yapılması Gereken Değişiklik:**
Bu metot, `updateBiography` metodu gibi `getCreditPrice` fonksiyonunu kullanmalı ve bakiyeyi düşmelidir.

```php
// MEVCUT HATALI KOD (Satır 347 civarı):
return Response::success([
    'interesting_story' => $request->input('interesting_story'),
    'credits_spent' => 0, // <--- BURASI 0 OLARAK SABİTLENMİŞ
    'remaining_credits' => $user->credits,
], 'Story updated');

// DÜZELTİLMİŞ HALİ (Önerilen):
// 1. En başa maliyet kontrolü ekleyin:
$creditCost = $this->getCreditPrice('add_story_text'); // Maliyeti çek
if ($user->credits < $creditCost) {
    return Response::error('Yetersiz kredi', 402);
}

// 2. İşlem sonrası krediyi düşün:
$user->spendCredits($creditCost, 'add_story_text');

// 3. Response'u güncelleyin:
'credits_spent' => $creditCost,
```

### Sorun: Biyografi (Biography)
`updateBiography` metodu zaten `getCreditPrice` kullanmaktadır. Eğer bu kısım da ücretsiz çalışıyorsa, Admin Panelindeki -> Ayarlar -> Profil Maliyetleri kısmında `Biyografi Güncelleme` ayarının **0** olmadığından emin olunuz. Kod tarafında bir engel yoktur.

---

## 2. Frontend (Uygulama) Tarafındaki Düzeltmeler

**Dosya:** `lib/screens/profile/edit_profile_screen.dart`

### Sorun: Frontend Kendi Kafasına Göre Fiyat Belirliyor
Uygulama, sunucudaki gerçek fiyatı sormak yerine `final bioCost = 10;` diyerek fiyat uyduruyor ve `if (currentBio.isEmpty)` diyerek "ilk sefer ücretsiz" mantığını zorluyor.

**Yapılması Gereken Değişiklik:**
Uygulama açılışta veya bu ekrana girişte `/settings/costs` veya `/settings/credit-prices` API'sini çağırarak gerçek maliyetleri öğrenmelidir.

Geçici/Hızlı Çözüm (API entegrasyonu uzun sürerse):
`bioCost` değerini sunucudaki değerle (örneğin 3) eşitleyin ve `willCharge` kontrolündeki `currentBio.isNotEmpty` şartını kaldırın (her zaman ücretli olsun istiyorsanız).

```dart
// MEVCUT (Satır 236):
final willCharge = currentBio.isNotEmpty;

// DÜZELTME (Her zaman ücretli olması için):
final willCharge = true; 
```

## Özet
Kullanıcının "Sunucuda ücretsiz" dediği yer, `updateInterestingStory` metodundaki **hardcoded 0** değeridir. Bu satır silinip yerine kredi düşme kodu eklendiğinde sistem düzelecektir.
