-- DatingTP - Kritik Bug Düzeltmeleri Migration
-- 1. sent_gifts tablosu (gönderilen hediyeler)
-- 2. bot_media_views tablosu (story izleme)
-- 3. cost_view_story ayarı

-- =============================================
-- 1. GÖNDERİLEN HEDİYELER TABLOSU
-- =============================================
CREATE TABLE IF NOT EXISTS sent_gifts (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    gift_item_id INT UNSIGNED DEFAULT NULL COMMENT 'Katalogdan seçilen hediye',
    sender_id INT UNSIGNED NOT NULL COMMENT 'Gönderen kullanıcı',
    receiver_id INT UNSIGNED NOT NULL COMMENT 'Alan kullanıcı',
    gift_type ENUM('lottie', 'gif', 'png') DEFAULT 'png' COMMENT 'Animasyon tipi',
    gift_name VARCHAR(100) NOT NULL COMMENT 'Hediye adı',
    gift_emoji VARCHAR(20) DEFAULT '🎁' COMMENT 'Emoji',
    credits_sent INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Harcanan kredi',
    credits_received INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Alıcıya aktarılan',
    commission INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Komisyon',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_sender (sender_id),
    INDEX idx_receiver (receiver_id),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Gönderilen hediyeler';

-- =============================================
-- 2. BOT MEDIA VIEWS TABLOSU (Story izleme)
-- =============================================
CREATE TABLE IF NOT EXISTS bot_media_views (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    media_id INT UNSIGNED NOT NULL COMMENT 'bot_media.id',
    viewer_id INT UNSIGNED NOT NULL COMMENT 'İzleyen kullanıcı',
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_media_viewer (media_id, viewer_id),
    INDEX idx_viewer (viewer_id),
    INDEX idx_media (media_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Bot media izleme kayıtları';

-- =============================================
-- 3. STORY_VIEWS CREDITS_SPENT KOLONU
-- =============================================
ALTER TABLE story_views 
ADD COLUMN IF NOT EXISTS credits_spent INT UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi';

-- =============================================
-- 4. COST_VIEW_STORY AYARI
-- =============================================
INSERT INTO system_settings 
(setting_key, setting_value, setting_type, category, label, description, min_value, max_value, sort_order) 
VALUES 
('cost_view_story', '3', 'integer', 'profile_costs', 'Story İzleme', 'Story izleme maliyeti', 0, 50, 7)
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);

-- =============================================
-- 5. MESSAGES TABLOSUNA gift_id KOLONU (eğer yoksa)
-- =============================================
ALTER TABLE messages
ADD COLUMN IF NOT EXISTS gift_id INT UNSIGNED DEFAULT NULL COMMENT 'Gönderilen hediye ID';
