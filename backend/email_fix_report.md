# Şifre Sıfırlama E-postası Sorun Analizi ve Çözüm Raporu

## Sorun Tespiti
Yapılan incelemeler sonucunda, "Şifremi Unuttum" e-postalarının gitmemesinin sebepleri aşağıdadır:

1.  **Güvenilmez Yöntem:** `EmailService.php` dosyası, e-posta gönderimi için sunucunun yerel `mail()` fonksiyonunu kullanmaktadır. Bu fonksiyon, SMTP ayarları yapılmamış sunucularda (localhost, Windows, modern bulut sunucuları) çalışmaz veya gönderilen mailler direkt SPAM'a düşer/bloklanır.
2.  **Eksik Kütüphane:** Projede profesyonel mail gönderimi için standart olan `PHPMailer` kütüphanesi yüklü değildir.
3.  **Eksik Yapılandırma:** `config/app.php` dosyasında mail sunucusu (SMTP) ayarları (Gmail, Yandex, özel hosting vb.) bulunmamaktadır.

---

## Çözüm Planı (Adım Adım)

Bu sorunu kalıcı olarak çözmek için aşağıdaki teknik adımların uygulanması gerekmektedir:

### 1. PHPMailer Kurulumu
Backend klasöründe şu komut çalıştırılarak kütüphane dahil edilmeli:
```bash
composer require phpmailer/phpmailer
```

### 2. Yapılandırma Güncellemesi
`backend/config/app.php` dosyasına SMTP ayarları eklenmeli:

```php
'mail' => [
    'driver' => 'smtp',
    'host' => 'smtp.gmail.com', // veya hosting mail sunucunuz
    'port' => 587,
    'username' => 'sizin_email@gmail.com',
    'password' => 'uygulama_sifresi', // E-posta şifresi değil, App Password
    'encryption' => 'tls',
    'from_email' => 'no-reply@datingtp.com',
    'from_name' => 'DatingTP',
],
```

### 3. EmailService Kodunun Güncellenmesi
`backend/Services/EmailService.php` dosyası, `mail()` fonksiyonu yerine `PHPMailer` kullanacak şekilde yeniden yazılmalı.

**Örnek Kod Yapısı:**
```php
use PHPMailer\PHPMailer\PHPMailer;

public function send($to, $subject, $body) {
    $mail = new PHPMailer(true);
    $mail->isSMTP();
    $mail->Host = $this->config['host'];
    $mail->SMTPAuth = true;
    $mail->Username = $this->config['username'];
    $mail->Password = $this->config['password'];
    $mail->SMTPSecure = $this->config['encryption'];
    $mail->Port = $this->config['port'];
    
    $mail->setFrom($this->config['from_email'], $this->config['from_name']);
    $mail->addAddress($to);
    $mail->isHTML(true);
    $mail->Subject = $subject;
    $mail->Body = $body;
    
    $mail->send();
}
```

## Öneri
Eğer onaylarsanız, bu kurulumu ve kod değişikliklerini hemen yapabilirim. Sadece kullanmak istediğiniz e-posta hizmetinin (Gmail, Hosting vb.) bilgilerini daha sonra `config/app.php` dosyasına girmeniz gerekecektir.
