-- DatingTP - Sistem Ayarları ve Kredi Paketleri Migration
-- Bu migration superadmin tarafından kontrol edilebilir kredi maliyetlerini ve reklam ödüllerini sağlar

-- =============================================
-- 1. SYSTEM SETTINGS TABLOSU
-- =============================================
CREATE TABLE IF NOT EXISTS system_settings (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value VARCHAR(255) NOT NULL,
    setting_type ENUM('integer', 'decimal', 'string', 'boolean', 'json') DEFAULT 'integer',
    category VARCHAR(50) NOT NULL,
    label VARCHAR(100) NOT NULL COMMENT 'Admin panelde gösterilecek etiket',
    description VARCHAR(255),
    min_value INT DEFAULT NULL COMMENT 'Minimum değer (integer tipi için)',
    max_value INT DEFAULT NULL COMMENT 'Maximum değer (integer tipi için)',
    is_editable TINYINT(1) DEFAULT 1 COMMENT 'Admin tarafından düzenlenebilir mi',
    sort_order INT UNSIGNED DEFAULT 0,
    updated_by INT UNSIGNED DEFAULT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_category (category),
    INDEX idx_setting_key (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 2. VARSAYILAN KREDİ MALİYETLERİ
-- =============================================
INSERT INTO system_settings (setting_key, setting_value, setting_type, category, label, description, min_value, max_value, sort_order) VALUES
-- =============================================
-- MESAJ GÖNDERİM MALİYETLERİ
-- =============================================
('cost_message_text', '1', 'integer', 'message_send_costs', 'Metin Mesaj Gönder', 'Metin mesaj gönderme maliyeti (max 160 karakter)', 0, 100, 1),
('cost_message_photo', '3', 'integer', 'message_send_costs', 'Fotoğraf Mesaj Gönder', 'Fotoğraflı mesaj gönderme maliyeti', 0, 100, 2),
('cost_message_audio', '5', 'integer', 'message_send_costs', 'Sesli Mesaj Gönder', 'Sesli mesaj gönderme maliyeti', 0, 100, 3),
('cost_message_video', '8', 'integer', 'message_send_costs', 'Görüntülü Mesaj Gönder', 'Görüntülü/Video mesaj gönderme maliyeti', 0, 100, 4),

-- =============================================
-- MESAJ OKUMA MALİYETLERİ
-- =============================================
('cost_read_message_photo', '1', 'integer', 'message_read_costs', 'Fotoğraf Mesaj Oku', 'Gelen fotoğraflı mesajı görüntüleme maliyeti', 0, 50, 1),
('cost_read_message_audio', '2', 'integer', 'message_read_costs', 'Sesli Mesaj Oku', 'Gelen sesli mesajı dinleme maliyeti', 0, 50, 2),
('cost_read_message_video', '3', 'integer', 'message_read_costs', 'Görüntülü Mesaj Oku', 'Gelen görüntülü mesajı izleme maliyeti', 0, 50, 3),

-- =============================================
-- ARAMA MALİYETLERİ (Başlatma + Dakika Başı)
-- =============================================
('cost_call_video_start', '10', 'integer', 'call_costs', 'Görüntülü Arama Başlatma', 'Görüntülü arama başlatma ücreti (tek seferlik)', 0, 500, 1),
('cost_call_video_per_minute', '5', 'integer', 'call_costs', 'Görüntülü Arama (dk)', 'Görüntülü arama dakika başı maliyeti', 0, 100, 2),
('cost_call_audio_start', '5', 'integer', 'call_costs', 'Sesli Arama Başlatma', 'Sesli arama başlatma ücreti (tek seferlik)', 0, 500, 3),
('cost_call_audio_per_minute', '3', 'integer', 'call_costs', 'Sesli Arama (dk)', 'Sesli arama dakika başı maliyeti', 0, 100, 4),

-- =============================================
-- PROFİL MALİYETLERİ
-- =============================================
('cost_update_biography', '10', 'integer', 'profile_costs', 'Biyografi Ekle/Güncelle', 'Biyografi ekleme/güncelleme maliyeti (ilk ücretsiz)', 0, 100, 1),
('cost_read_biography', '3', 'integer', 'profile_costs', 'Biyografi Oku', 'Başka kullanıcının biyografisini okuma maliyeti', 0, 50, 2),
('cost_update_story', '15', 'integer', 'profile_costs', 'İlginç Olay Ekle', 'Başından geçen ilginç olay ekleme maliyeti (ilk ücretsiz)', 0, 100, 3),
('cost_read_story', '5', 'integer', 'profile_costs', 'İlginç Olay Oku', 'Başkasının ilginç olayını okuma maliyeti', 0, 50, 4),
('cost_view_photo', '2', 'integer', 'profile_costs', 'Ek Fotoğraf Görüntüle', 'Bot/kullanıcı ek fotoğraflarını görme maliyeti (ilk ücretsiz)', 0, 50, 5),
('cost_add_profile_photo', '5', 'integer', 'profile_costs', 'Profil Fotoğrafı Ekle', 'Yeni profil fotoğrafı ekleme maliyeti', 0, 100, 6),

-- =============================================
-- SOSYAL ETKİLEŞİM MALİYETLERİ
-- =============================================
('cost_like_profile', '1', 'integer', 'social_costs', 'Profil Beğen', 'Bir profili beğenme maliyeti', 0, 50, 1),
('cost_match_search', '5', 'integer', 'social_costs', 'Eşleşme Araması', 'Eşleşme araması yapma maliyeti', 0, 100, 2),
('cost_super_like', '10', 'integer', 'social_costs', 'Süper Beğeni', 'Süper beğeni gönderme maliyeti', 0, 100, 3),

-- =============================================
-- HEDİYE MALİYETLERİ
-- =============================================
('gift_min_credits', '10', 'integer', 'gift_costs', 'Minimum Hediye', 'En düşük hediye kredi tutarı', 1, 1000, 1),
('gift_max_credits', '500', 'integer', 'gift_costs', 'Maksimum Hediye', 'En yüksek hediye kredi tutarı', 10, 10000, 2),
('gift_commission_percent', '20', 'integer', 'gift_costs', 'Hediye Komisyonu (%)', 'Hediye göndermede platform komisyon yüzdesi', 0, 50, 3),

-- =============================================
-- REKLAM AYARLARI
-- =============================================
('reward_watch_ad', '5', 'integer', 'ad_settings', 'Reklam Ödülü', 'Her reklam izleme başına kazanılan kredi', 1, 50, 1),
('daily_ad_limit', '10', 'integer', 'ad_settings', 'Günlük Reklam Limiti', 'Günde izlenebilecek maksimum reklam sayısı', 1, 100, 2),
('ad_cooldown_seconds', '60', 'integer', 'ad_settings', 'Reklam Bekleme Süresi', 'İki reklam arası minimum bekleme (saniye)', 0, 600, 3),

-- =============================================
-- BONUS AYARLARI
-- =============================================
('bonus_tier_100', '10', 'integer', 'bonus_settings', 'Bonus: 100+ Kredi', '100+ kredi alımlarında bonus %', 0, 100, 1),
('bonus_tier_250', '20', 'integer', 'bonus_settings', 'Bonus: 250+ Kredi', '250+ kredi alımlarında bonus %', 0, 100, 2),
('bonus_tier_500', '30', 'integer', 'bonus_settings', 'Bonus: 500+ Kredi', '500+ kredi alımlarında bonus %', 0, 100, 3),
('bonus_tier_1000', '40', 'integer', 'bonus_settings', 'Bonus: 1000+ Kredi', '1000+ kredi alımlarında bonus %', 0, 100, 4),
('welcome_credits', '50', 'integer', 'bonus_settings', 'Hoşgeldin Kredisi', 'Yeni üyelere verilen başlangıç kredisi', 0, 500, 5),
('referral_bonus', '25', 'integer', 'bonus_settings', 'Referans Bonusu', 'Arkadaş davet ettiğinde kazanılan kredi', 0, 200, 6),

-- =============================================
-- GENEL AYARLAR
-- =============================================
('min_withdrawal_credits', '1000', 'integer', 'general', 'Minimum Çekim', 'Bot sahiplerinin para çekebileceği minimum kredi', 100, 10000, 1),
('credit_to_currency_rate', '0.10', 'decimal', 'general', 'Kredi-TL Oranı', '1 kredinin TL karşılığı', NULL, NULL, 2),
('max_message_length', '160', 'integer', 'general', 'Maks Mesaj Uzunluğu', 'Metin mesajı maksimum karakter sayısı', 50, 500, 3)

ON DUPLICATE KEY UPDATE 
    setting_value = VALUES(setting_value),
    updated_at = CURRENT_TIMESTAMP;

-- =============================================
-- 3. KREDİ PAKETLERİ TABLOSU GÜNCELLEMESİ
-- =============================================
ALTER TABLE credit_packages 
ADD COLUMN IF NOT EXISTS android_sku VARCHAR(100) DEFAULT NULL COMMENT 'Google Play Store SKU',
ADD COLUMN IF NOT EXISTS ios_sku VARCHAR(100) DEFAULT NULL COMMENT 'Apple App Store SKU',
ADD COLUMN IF NOT EXISTS badge_text VARCHAR(50) DEFAULT NULL COMMENT 'Rozet metni (ör: En Popüler)',
ADD COLUMN IF NOT EXISTS badge_color VARCHAR(20) DEFAULT NULL COMMENT 'Rozet rengi (hex kod)',
ADD COLUMN IF NOT EXISTS min_purchase_count INT UNSIGNED DEFAULT 0 COMMENT 'Bu paketin gösterilmesi için minimum satın alma sayısı',
ADD COLUMN IF NOT EXISTS max_purchase_per_user INT UNSIGNED DEFAULT NULL COMMENT 'Kullanıcı başına maksimum satın alma (NULL = sınırsız)';

-- =============================================
-- 4. VARSAYILAN KREDİ PAKETLERİ (Eğer yoksa)
-- =============================================
INSERT IGNORE INTO credit_packages (name, name_en, credits, price, currency, is_active, is_popular, discount_percent, sort_order, android_sku, ios_sku, badge_text, badge_color) VALUES
('Başlangıç', 'Starter', 50, 4.99, 'TRY', 1, 0, 0, 1, 'credits_50', 'credits_50', NULL, NULL),
('Ekonomik', 'Economy', 100, 8.99, 'TRY', 1, 0, 10, 2, 'credits_100', 'credits_100', NULL, NULL),
('Popüler', 'Popular', 250, 19.99, 'TRY', 1, 1, 15, 3, 'credits_250', 'credits_250', 'En Popüler', '#FF6B6B'),
('Avantajlı', 'Value', 500, 34.99, 'TRY', 1, 0, 20, 4, 'credits_500', 'credits_500', 'Avantajlı', '#4ECDC4'),
('Premium', 'Premium', 1000, 59.99, 'TRY', 1, 0, 30, 5, 'credits_1000', 'credits_1000', 'En İyi Değer', '#FFD93D'),
('VIP', 'VIP', 2500, 129.99, 'TRY', 1, 0, 40, 6, 'credits_2500', 'credits_2500', 'VIP', '#9B59B6');

-- =============================================
-- 5. ARAMA GEÇMİŞİ TABLOSU GÜNCELLEMESİ (Dakika bazlı ücretlendirme)
-- =============================================
ALTER TABLE bot_call_history 
ADD COLUMN IF NOT EXISTS start_cost INT UNSIGNED DEFAULT NULL COMMENT 'Arama başlatma maliyeti',
ADD COLUMN IF NOT EXISTS per_minute_cost INT UNSIGNED DEFAULT NULL COMMENT 'Dakika başı maliyet';

-- =============================================
-- 6. AYAR DEĞİŞİKLİK LOGLARI
-- =============================================
CREATE TABLE IF NOT EXISTS settings_audit_log (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL,
    old_value VARCHAR(255),
    new_value VARCHAR(255) NOT NULL,
    changed_by INT UNSIGNED NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    
    INDEX idx_setting_key (setting_key),
    INDEX idx_changed_by (changed_by),
    INDEX idx_changed_at (changed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 6. AYAR KATEGORİLERİ (Yardımcı görünüm)
-- =============================================
CREATE OR REPLACE VIEW v_settings_categories AS
SELECT DISTINCT 
    category,
    CASE category
        WHEN 'message_send_costs' THEN 'Mesaj Gönderim Maliyetleri'
        WHEN 'message_read_costs' THEN 'Mesaj Okuma Maliyetleri'
        WHEN 'call_costs' THEN 'Arama Maliyetleri'
        WHEN 'profile_costs' THEN 'Profil Maliyetleri'
        WHEN 'social_costs' THEN 'Sosyal Etkileşim Maliyetleri'
        WHEN 'gift_costs' THEN 'Hediye Ayarları'
        WHEN 'ad_settings' THEN 'Reklam Ayarları'
        WHEN 'bonus_settings' THEN 'Bonus Ayarları'
        WHEN 'general' THEN 'Genel Ayarlar'
        ELSE category
    END as category_label,
    CASE category
        WHEN 'message_send_costs' THEN 1
        WHEN 'message_read_costs' THEN 2
        WHEN 'call_costs' THEN 3
        WHEN 'profile_costs' THEN 4
        WHEN 'social_costs' THEN 5
        WHEN 'gift_costs' THEN 6
        WHEN 'ad_settings' THEN 7
        WHEN 'bonus_settings' THEN 8
        WHEN 'general' THEN 9
        ELSE 99
    END as display_order
FROM system_settings
ORDER BY display_order;
