<?php
/**
 * DatingTP - Email Service
 * E-posta gönderimi için servis
 */

namespace App\Services;

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\SMTP;
use PHPMailer\PHPMailer\Exception;

class EmailService
{
    /** @var array */
    private $config;
    /** @var string */
    private $fromEmail;
    /** @var string */
    private $fromName;

    public function __construct()
    {
        $appConfig = require __DIR__ . '/../config/app.php';
        $this->config = $appConfig['mail'] ?? [];
        $this->fromEmail = $this->config['from_email'] ?? 'noreply@datingtp.com';
        $this->fromName = $this->config['from_name'] ?? 'DatingTP';
    }

    /**
     * Doğrulama e-postası gönder
     */
    public function sendVerificationEmail(string $email, string $token, string $nickname): bool
    {
        // Doğrulama linki
        // Örn: https://datingtp.com/verify-email?token=XYZ
        $link = $this->getBaseUrl() . '/verify-email?token=' . $token;

        $subject = 'DatingTP - E-posta Doğrulama';
        $title = 'Hoş Geldin, ' . $nickname . '!';
        $greeting = 'DatingTP ailesine katıldığın için çok mutluyuz.';
        $message = 'Hesabını aktifleştirmek ve eşleşmelere başlamak için lütfen aşağıdaki butona tıkla ve e-posta adresini doğrula.';
        $actionText = 'Hesabımı Doğrula';
        $footer = 'Bu e-postayı sen istemediysen, görmezden gelebilirsin.';

        $htmlBody = $this->getEmailTemplate($title, $greeting, $message, $link, $actionText, $footer);

        return $this->send($email, $subject, $htmlBody);
    }

    /**
     * Şifre sıfırlama e-postası gönder
     */
    public function sendPasswordResetEmail(string $email, string $token, string $nickname): bool
    {
        // Şifre sıfırlama linki (backend handle eder, frontend redirect yapar)
        // Frontend deep link şeması kullanılmalı: datingtp://auth/reset-password?token=XYZ
        // Veya web linki: https://datingtp.com/auth/reset-password?token=XYZ
        $link = $this->getBaseUrl() . '/auth/reset-password?token=' . $token;

        $subject = 'DatingTP - Şifre Sıfırlama İsteği';
        $title = 'Şifreni mi Unuttun?';
        $greeting = 'Merhaba ' . $nickname . ',';
        $message = 'Hesabın için şifre sıfırlama talebinde bulundun. Şifreni yenilemek için aşağıdaki butona tıkla.';
        $actionText = 'Şifremi Sıfırla';
        $footer = 'Bu işlemi sen yapmadıysan, güvenliğin için şifreni değiştirmene gerek yoktur.';

        $htmlBody = $this->getEmailTemplate($title, $greeting, $message, $link, $actionText, $footer);

        return $this->send($email, $subject, $htmlBody);
    }

    /**
     * Genel e-posta gönder (PHPMailer ile SMTP)
     */
    public function send(string $to, string $subject, string $htmlBody): bool
    {
        // 1. PHPMailer kütüphanesi yüklü mü kontrol et
        if (!class_exists('PHPMailer\PHPMailer\PHPMailer')) {
            // Autoloader çalışmıyor olabilir, elle yüklemeyi dene
            $vendorDir = __DIR__ . '/../vendor/phpmailer/phpmailer/src';
            if (file_exists($vendorDir . '/PHPMailer.php')) {
                require_once $vendorDir . '/Exception.php';
                require_once $vendorDir . '/PHPMailer.php';
                require_once $vendorDir . '/SMTP.php';
            }
        }

        // Tekrar kontrol et
        if (!class_exists('PHPMailer\PHPMailer\PHPMailer')) {
            $this->logError("KRİTİK HATA: PHPMailer dosyaları ne autoload ile ne de manuel olarak yüklenemedi. Fallback kullanılıyor.");
            return $this->sendFallback($to, $subject, $htmlBody);
        }

        $mail = new PHPMailer(true);

        try {
            // Server settings
            //$mail->SMTPDebug = SMTP::DEBUG_SERVER; // Debug için açılabilir
            $mail->isSMTP();
            $mail->Host = $this->config['host'];
            $mail->SMTPAuth = true;
            $mail->Username = $this->config['username'];
            $mail->Password = $this->config['password'];
            $mail->SMTPSecure = $this->config['encryption']; // tls veya ssl
            $mail->Port = $this->config['port'];
            $mail->CharSet = 'UTF-8';

            // Recipients
            $mail->setFrom($this->fromEmail, $this->fromName);
            $mail->addAddress($to);
            $mail->addReplyTo($this->fromEmail, $this->fromName);

            // Content
            $mail->isHTML(true);
            $mail->Subject = $subject;
            $mail->Body = $htmlBody;
            $mail->AltBody = strip_tags($htmlBody);

            $mail->send();
            return true;
        } catch (Exception $e) {
            $this->logError("Mail gönderilemedi. Hata: {$mail->ErrorInfo}");
            return false;
        }
    }

    /**
     * E-posta şablonu oluştur
     */
    private function getEmailTemplate(
        string $title,
        string $greeting,
        string $message,
        string $actionUrl,
        string $actionText,
        string $footer
    ): string {
        return <<<HTML
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{$title}</title>
</head>
<body style="margin: 0; padding: 0; font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif; background-color: #121212;">
    <table role="presentation" style="width: 100%; border-collapse: collapse;">
        <tr>
            <td align="center" style="padding: 40px 0;">
                <table role="presentation" style="width: 600px; border-collapse: collapse; background-color: #1E1E1E; border-radius: 16px; overflow: hidden;">
                    <!-- Header -->
                    <tr>
                        <td align="center" style="padding: 40px 40px 20px; background: linear-gradient(135deg, #E91E63, #9C27B0);">
                            <h1 style="margin: 0; color: #ffffff; font-size: 28px; font-weight: bold;">DatingTP</h1>
                            <p style="margin: 10px 0 0; color: rgba(255,255,255,0.8); font-size: 14px;">Aşkı Bul</p>
                        </td>
                    </tr>
                    
                    <!-- Content -->
                    <tr>
                        <td style="padding: 40px;">
                            <h2 style="margin: 0 0 20px; color: #ffffff; font-size: 24px;">{$title}</h2>
                            <p style="margin: 0 0 10px; color: #ffffff; font-size: 16px;">{$greeting}</p>
                            <p style="margin: 0 0 30px; color: #B3B3B3; font-size: 14px; line-height: 1.6;">{$message}</p>
                            
                            <!-- Button -->
                            <table role="presentation" style="width: 100%;">
                                <tr>
                                    <td align="center">
                                        <a href="{$actionUrl}" style="display: inline-block; padding: 16px 40px; background: linear-gradient(135deg, #E91E63, #9C27B0); color: #ffffff; text-decoration: none; font-size: 16px; font-weight: bold; border-radius: 12px;">{$actionText}</a>
                                    </td>
                                </tr>
                            </table>
                            
                            <p style="margin: 30px 0 0; color: #757575; font-size: 12px; text-align: center;">{$footer}</p>
                        </td>
                    </tr>
                    
                    <!-- Footer -->
                    <tr>
                        <td style="padding: 20px 40px; background-color: #2C2C2C; text-align: center;">
                            <p style="margin: 0; color: #757575; font-size: 12px;">© 2024 DatingTP. Tüm hakları saklıdır.</p>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
HTML;
    }

    /**
     * Base URL al
     */
    private function getBaseUrl(): string
    {
        $appConfig = require __DIR__ . '/../config/app.php';
        return $appConfig['app_url'] ?? 'http://localhost';
    }

    /**
     * Hata logla
     */
    private function logError(string $message): void
    {
        $logFile = __DIR__ . '/../logs/email_errors.log';
        $logDir = dirname($logFile);

        if (!is_dir($logDir)) {
            mkdir($logDir, 0755, true);
        }

        $logMessage = '[' . date('Y-m-d H:i:s') . '] ' . $message . PHP_EOL;
        file_put_contents($logFile, $logMessage, FILE_APPEND);
    }

    /**
     * Fallback: PHP mail() fonksiyonu
     */
    private function sendFallback(string $to, string $subject, string $htmlBody): bool
    {
        $headers = [
            'MIME-Version: 1.0',
            'Content-type: text/html; charset=UTF-8',
            'From: ' . $this->fromName . ' <' . $this->fromEmail . '>',
            'Reply-To: ' . $this->fromEmail,
            'X-Mailer: PHP/' . phpversion(),
        ];

        // HTML formatında gönder
        return mail($to, $subject, $htmlBody, implode("\r\n", $headers));
    }
}
