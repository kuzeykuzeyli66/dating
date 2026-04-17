-- DatingTP - Admin Özellikleri Tam Migration
-- Muhasebe, Çekim, Notlar, Online Durum, Mesafe Hesaplama

-- =============================================
-- 1. ŞEHİRLER TABLOSU - KOORDİNAT EKLEMESİ
-- =============================================
ALTER TABLE cities 
    ADD COLUMN IF NOT EXISTS latitude DECIMAL(10, 8) NULL COMMENT 'Enlem',
    ADD COLUMN IF NOT EXISTS longitude DECIMAL(11, 8) NULL COMMENT 'Boylam';

-- Türkiye şehirleri koordinatları (merkez noktalar) - ID = plaka kodu
UPDATE cities SET latitude = 37.0000, longitude = 35.3213 WHERE id = 1; -- Adana
UPDATE cities SET latitude = 37.7648, longitude = 38.2786 WHERE id = 2; -- Adıyaman
UPDATE cities SET latitude = 38.7507, longitude = 30.5567 WHERE id = 3; -- Afyonkarahisar
UPDATE cities SET latitude = 39.7191, longitude = 43.0503 WHERE id = 4; -- Ağrı
UPDATE cities SET latitude = 40.6499, longitude = 35.8353 WHERE id = 5; -- Amasya
UPDATE cities SET latitude = 39.9334, longitude = 32.8597 WHERE id = 6; -- Ankara
UPDATE cities SET latitude = 36.8969, longitude = 30.7133 WHERE id = 7; -- Antalya
UPDATE cities SET latitude = 41.1828, longitude = 41.8183 WHERE id = 8; -- Artvin
UPDATE cities SET latitude = 37.8560, longitude = 27.8416 WHERE id = 9; -- Aydın
UPDATE cities SET latitude = 39.6484, longitude = 27.8826 WHERE id = 10; -- Balıkesir
UPDATE cities SET latitude = 40.0567, longitude = 30.0665 WHERE id = 11; -- Bilecik
UPDATE cities SET latitude = 38.8855, longitude = 40.4966 WHERE id = 12; -- Bingöl
UPDATE cities SET latitude = 38.4006, longitude = 42.1095 WHERE id = 13; -- Bitlis
UPDATE cities SET latitude = 40.7392, longitude = 31.6089 WHERE id = 14; -- Bolu
UPDATE cities SET latitude = 37.4613, longitude = 30.0665 WHERE id = 15; -- Burdur
UPDATE cities SET latitude = 40.1885, longitude = 29.0610 WHERE id = 16; -- Bursa
UPDATE cities SET latitude = 40.1553, longitude = 26.4142 WHERE id = 17; -- Çanakkale
UPDATE cities SET latitude = 40.6013, longitude = 33.6134 WHERE id = 18; -- Çankırı
UPDATE cities SET latitude = 40.5506, longitude = 34.9556 WHERE id = 19; -- Çorum
UPDATE cities SET latitude = 37.7765, longitude = 29.0864 WHERE id = 20; -- Denizli
UPDATE cities SET latitude = 37.9144, longitude = 40.2306 WHERE id = 21; -- Diyarbakır
UPDATE cities SET latitude = 41.6818, longitude = 26.5623 WHERE id = 22; -- Edirne
UPDATE cities SET latitude = 38.6810, longitude = 39.2264 WHERE id = 23; -- Elazığ
UPDATE cities SET latitude = 39.7500, longitude = 39.5000 WHERE id = 24; -- Erzincan
UPDATE cities SET latitude = 39.9000, longitude = 41.2700 WHERE id = 25; -- Erzurum
UPDATE cities SET latitude = 39.7767, longitude = 30.5206 WHERE id = 26; -- Eskişehir
UPDATE cities SET latitude = 37.0662, longitude = 37.3833 WHERE id = 27; -- Gaziantep
UPDATE cities SET latitude = 40.9128, longitude = 38.3895 WHERE id = 28; -- Giresun
UPDATE cities SET latitude = 40.4386, longitude = 39.5086 WHERE id = 29; -- Gümüşhane
UPDATE cities SET latitude = 37.5833, longitude = 43.7333 WHERE id = 30; -- Hakkari
UPDATE cities SET latitude = 36.2000, longitude = 36.1500 WHERE id = 31; -- Hatay
UPDATE cities SET latitude = 37.7648, longitude = 30.5566 WHERE id = 32; -- Isparta
UPDATE cities SET latitude = 36.8000, longitude = 34.6333 WHERE id = 33; -- Mersin
UPDATE cities SET latitude = 41.0082, longitude = 28.9784 WHERE id = 34; -- İstanbul
UPDATE cities SET latitude = 38.4189, longitude = 27.1287 WHERE id = 35; -- İzmir
UPDATE cities SET latitude = 40.6167, longitude = 43.1000 WHERE id = 36; -- Kars
UPDATE cities SET latitude = 41.3887, longitude = 33.7827 WHERE id = 37; -- Kastamonu
UPDATE cities SET latitude = 38.7312, longitude = 35.4787 WHERE id = 38; -- Kayseri
UPDATE cities SET latitude = 41.7333, longitude = 27.2167 WHERE id = 39; -- Kırklareli
UPDATE cities SET latitude = 39.1425, longitude = 34.1709 WHERE id = 40; -- Kırşehir
UPDATE cities SET latitude = 40.8533, longitude = 29.8815 WHERE id = 41; -- Kocaeli
UPDATE cities SET latitude = 37.8667, longitude = 32.4833 WHERE id = 42; -- Konya
UPDATE cities SET latitude = 39.4167, longitude = 29.9833 WHERE id = 43; -- Kütahya
UPDATE cities SET latitude = 38.3552, longitude = 38.3095 WHERE id = 44; -- Malatya
UPDATE cities SET latitude = 38.6191, longitude = 27.4289 WHERE id = 45; -- Manisa
UPDATE cities SET latitude = 37.5858, longitude = 36.9371 WHERE id = 46; -- Kahramanmaraş
UPDATE cities SET latitude = 37.3212, longitude = 40.7245 WHERE id = 47; -- Mardin
UPDATE cities SET latitude = 37.2153, longitude = 28.3636 WHERE id = 48; -- Muğla
UPDATE cities SET latitude = 38.7432, longitude = 41.5064 WHERE id = 49; -- Muş
UPDATE cities SET latitude = 38.6939, longitude = 34.6857 WHERE id = 50; -- Nevşehir
UPDATE cities SET latitude = 37.9667, longitude = 34.6833 WHERE id = 51; -- Niğde
UPDATE cities SET latitude = 40.9839, longitude = 37.8764 WHERE id = 52; -- Ordu
UPDATE cities SET latitude = 41.0201, longitude = 40.5234 WHERE id = 53; -- Rize
UPDATE cities SET latitude = 40.6940, longitude = 30.4358 WHERE id = 54; -- Sakarya
UPDATE cities SET latitude = 41.2928, longitude = 36.3313 WHERE id = 55; -- Samsun
UPDATE cities SET latitude = 37.9333, longitude = 41.9500 WHERE id = 56; -- Siirt
UPDATE cities SET latitude = 42.0231, longitude = 35.1531 WHERE id = 57; -- Sinop
UPDATE cities SET latitude = 39.7477, longitude = 37.0179 WHERE id = 58; -- Sivas
UPDATE cities SET latitude = 41.1172, longitude = 27.7761 WHERE id = 59; -- Tekirdağ
UPDATE cities SET latitude = 40.3167, longitude = 36.5500 WHERE id = 60; -- Tokat
UPDATE cities SET latitude = 41.0027, longitude = 39.7168 WHERE id = 61; -- Trabzon
UPDATE cities SET latitude = 39.1079, longitude = 39.5401 WHERE id = 62; -- Tunceli
UPDATE cities SET latitude = 37.1591, longitude = 38.7969 WHERE id = 63; -- Şanlıurfa
UPDATE cities SET latitude = 38.6823, longitude = 29.4082 WHERE id = 64; -- Uşak
UPDATE cities SET latitude = 38.4891, longitude = 43.4089 WHERE id = 65; -- Van
UPDATE cities SET latitude = 39.8181, longitude = 34.8147 WHERE id = 66; -- Yozgat
UPDATE cities SET latitude = 41.4564, longitude = 31.7987 WHERE id = 67; -- Zonguldak
UPDATE cities SET latitude = 38.3687, longitude = 34.0370 WHERE id = 68; -- Aksaray
UPDATE cities SET latitude = 40.2552, longitude = 40.2249 WHERE id = 69; -- Bayburt
UPDATE cities SET latitude = 37.1759, longitude = 33.2287 WHERE id = 70; -- Karaman
UPDATE cities SET latitude = 39.8468, longitude = 33.5153 WHERE id = 71; -- Kırıkkale
UPDATE cities SET latitude = 37.8812, longitude = 41.1351 WHERE id = 72; -- Batman
UPDATE cities SET latitude = 37.5164, longitude = 42.4611 WHERE id = 73; -- Şırnak
UPDATE cities SET latitude = 41.6344, longitude = 32.3375 WHERE id = 74; -- Bartın
UPDATE cities SET latitude = 41.1105, longitude = 42.7022 WHERE id = 75; -- Ardahan
UPDATE cities SET latitude = 39.9237, longitude = 44.0450 WHERE id = 76; -- Iğdır
UPDATE cities SET latitude = 40.6560, longitude = 29.2756 WHERE id = 77; -- Yalova
UPDATE cities SET latitude = 41.2061, longitude = 32.6204 WHERE id = 78; -- Karabük
UPDATE cities SET latitude = 36.7184, longitude = 37.1212 WHERE id = 79; -- Kilis
UPDATE cities SET latitude = 37.0742, longitude = 36.2463 WHERE id = 80; -- Osmaniye
UPDATE cities SET latitude = 40.8438, longitude = 31.1565 WHERE id = 81; -- Düzce

-- =============================================
-- 2. ADMİN KREDİ HARCATMA İSTATİSTİKLERİ
-- =============================================
DROP TABLE IF EXISTS admin_credit_stats;
CREATE TABLE admin_credit_stats (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    admin_id INT UNSIGNED NOT NULL COMMENT 'İşlemi yapan admin',
    customer_id INT UNSIGNED NOT NULL COMMENT 'Kredi harcayan müşteri',
    bot_id INT UNSIGNED NULL COMMENT 'Bot hesap (varsa)',
    action_type ENUM('message_text', 'message_photo', 'message_video', 'message_audio', 
                     'call_video', 'call_audio', 'gift', 'story_read', 'photo_view',
                     'swipe_like', 'swipe_super_like', 'other') NOT NULL,
    credits_spent INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Harcanan kredi',
    description VARCHAR(255) NULL COMMENT 'Açıklama',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_admin (admin_id),
    INDEX idx_customer (customer_id),
    INDEX idx_date (created_at),
    INDEX idx_admin_date (admin_id, created_at),
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin başına kredi harcatma takibi';

-- =============================================
-- 3. ADMİN ONLİNE DURUMU
-- =============================================
DROP TABLE IF EXISTS admin_online_status;
CREATE TABLE admin_online_status (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    admin_id INT UNSIGNED NOT NULL UNIQUE COMMENT 'Admin ID',
    is_accepting_messages TINYINT(1) DEFAULT 0 COMMENT 'Mesaj alıyor mu',
    last_activity_at TIMESTAMP NULL COMMENT 'Son aktivite',
    current_conversation_id INT UNSIGNED NULL COMMENT 'Şu an üzerinde çalıştığı sohbet',
    messages_handled_today INT UNSIGNED DEFAULT 0 COMMENT 'Bugün işlenen mesaj sayısı',
    session_started_at TIMESTAMP NULL COMMENT 'Oturum başlangıcı',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (current_conversation_id) REFERENCES conversations(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 4. MÜŞTERİ NOTLARI
-- =============================================
DROP TABLE IF EXISTS customer_notes;
CREATE TABLE customer_notes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL COMMENT 'Müşteri ID',
    admin_id INT UNSIGNED NOT NULL COMMENT 'Notu ekleyen admin',
    note TEXT NOT NULL COMMENT 'Not içeriği',
    is_important TINYINT(1) DEFAULT 0 COMMENT 'Önemli mi',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_customer (customer_id),
    INDEX idx_admin (admin_id),
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin müşteri notları';

-- =============================================
-- 5. ÇEKİM TALEPLERİ (schema.sql'de zaten var, güncelleme)
-- =============================================
-- Eğer tablo yoksa oluştur
CREATE TABLE IF NOT EXISTS withdrawal_requests (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    admin_id INT UNSIGNED NOT NULL COMMENT 'Talep eden admin',
    credits_amount INT UNSIGNED NOT NULL COMMENT 'Çekilmek istenen kredi',
    currency_amount DECIMAL(10, 2) NULL COMMENT 'TL karşılığı',
    payment_method ENUM('iban', 'crypto') NOT NULL,
    payment_details JSON NOT NULL COMMENT 'IBAN veya Kripto adresi bilgileri',
    status ENUM('pending', 'approved', 'rejected', 'paid') DEFAULT 'pending',
    admin_note VARCHAR(255) NULL COMMENT 'Talep notu',
    superadmin_id INT UNSIGNED NULL COMMENT 'İşleyen superadmin',
    superadmin_note VARCHAR(255) NULL COMMENT 'Superadmin notu',
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_admin (admin_id),
    INDEX idx_status (status),
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (superadmin_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin çekim talepleri';

-- =============================================
-- 6. ADMİN ÇEKİM LİMİTLERİ (Her admin için farklı)
-- =============================================
DROP TABLE IF EXISTS admin_withdrawal_limits;
CREATE TABLE admin_withdrawal_limits (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    admin_id INT UNSIGNED NOT NULL UNIQUE COMMENT 'Admin ID',
    min_credits_to_withdraw INT UNSIGNED DEFAULT 1000 COMMENT 'Minimum çekim limiti (kredi)',
    current_earned_credits INT UNSIGNED DEFAULT 0 COMMENT 'Şu anki kazanılmış kredi',
    total_withdrawn_credits INT UNSIGNED DEFAULT 0 COMMENT 'Toplam çekilen kredi',
    iban VARCHAR(34) NULL COMMENT 'IBAN numarası',
    crypto_address VARCHAR(100) NULL COMMENT 'Kripto cüzdan adresi',
    crypto_network VARCHAR(20) NULL COMMENT 'Kripto ağı (TRC20, ERC20, vs)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 7. SOHBET KİLİTLERİ (Çift atama engeli)
-- =============================================
DROP TABLE IF EXISTS conversation_locks;
CREATE TABLE conversation_locks (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT UNSIGNED NOT NULL UNIQUE COMMENT 'Kilitli sohbet',
    admin_id INT UNSIGNED NOT NULL COMMENT 'Kilitleyen admin',
    locked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NULL COMMENT 'Kilit süresi (5 dk)',
    FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Sohbet kilitleri (çift atama engeli)';

-- =============================================
-- 8. KREDİ İŞLEM GEÇMİŞİ (Muhasebe için genişletilmiş)
-- =============================================
ALTER TABLE credit_transactions 
    ADD COLUMN IF NOT EXISTS admin_id INT UNSIGNED NULL COMMENT 'İşlemi tetikleyen admin (varsa)',
    ADD COLUMN IF NOT EXISTS package_id INT UNSIGNED NULL COMMENT 'Satın alınan paket ID (varsa)';

-- Index ekle
CREATE INDEX IF NOT EXISTS idx_credit_tx_admin ON credit_transactions(admin_id);
CREATE INDEX IF NOT EXISTS idx_credit_tx_package ON credit_transactions(package_id);

-- =============================================
-- 9. SİSTEM AYARLARINA YENİ DEĞERLER
-- =============================================
INSERT INTO system_settings (setting_key, setting_value, setting_type, category, label, description, min_value, max_value, sort_order) VALUES
-- Admin mesaj limiti
('admin_min_message_length', '20', 'integer', 'admin_settings', 'Minimum Mesaj Uzunluğu', 'Adminin atabileceği minimum karakter sayısı', 5, 200, 1),

-- Admin komisyon oranı (harcattığı krediden pay)
('admin_commission_percent', '30', 'integer', 'admin_settings', 'Admin Komisyon Oranı (%)', 'Admin harcattığı krediden alacağı pay yüzdesi', 0, 100, 2),

-- Varsayılan çekim limiti
('default_withdrawal_limit', '1000', 'integer', 'admin_settings', 'Varsayılan Çekim Limiti', 'Yeni adminlerin varsayılan çekim limiti', 100, 10000, 3),

-- Sohbet kilit süresi (dakika)
('conversation_lock_minutes', '5', 'integer', 'admin_settings', 'Sohbet Kilit Süresi (dk)', 'Bir adminin sohbeti ne kadar kilitleyebileceği', 1, 30, 4),

-- Admin offline timeout (dakika)
('admin_offline_timeout', '10', 'integer', 'admin_settings', 'Admin Offline Süresi (dk)', 'Bu süre aktivite olmazsa admin offline sayılır', 5, 60, 5)

ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- =============================================
-- 10. USERS TABLOSUNA ADMIN ALANLAR
-- =============================================
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS admin_created_by INT UNSIGNED NULL COMMENT 'Admini oluşturan superadmin',
    ADD COLUMN IF NOT EXISTS admin_can_withdraw TINYINT(1) DEFAULT 1 COMMENT 'Çekim yapabilir mi';

-- =============================================
-- 11. MESAFE HESAPLAMA FONKSİYONU (MySQL)
-- =============================================
DROP FUNCTION IF EXISTS haversine_distance;

DELIMITER //
CREATE FUNCTION haversine_distance(
    lat1 DECIMAL(10, 8),
    lng1 DECIMAL(11, 8),
    lat2 DECIMAL(10, 8),
    lng2 DECIMAL(11, 8)
) RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE R DECIMAL(10, 2) DEFAULT 6371; -- Dünya yarıçapı (km)
    DECLARE dLat DECIMAL(20, 10);
    DECLARE dLng DECIMAL(20, 10);
    DECLARE a DECIMAL(20, 10);
    DECLARE c DECIMAL(20, 10);
    DECLARE d DECIMAL(10, 2);
    
    SET dLat = RADIANS(lat2 - lat1);
    SET dLng = RADIANS(lng2 - lng1);
    
    SET a = SIN(dLat / 2) * SIN(dLat / 2) + 
            COS(RADIANS(lat1)) * COS(RADIANS(lat2)) * 
            SIN(dLng / 2) * SIN(dLng / 2);
    
    SET c = 2 * ATAN2(SQRT(a), SQRT(1 - a));
    SET d = R * c;
    
    RETURN d;
END //
DELIMITER ;
