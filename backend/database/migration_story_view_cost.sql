-- Story İzleme Kredi Düşürme Migration
-- cost_view_story ayarını ekle

INSERT INTO system_settings 
(setting_key, setting_value, setting_type, category, label, description, min_value, max_value, sort_order) 
VALUES 
('cost_view_story', '3', 'integer', 'profile_costs', 'Story İzleme', 'Başka birinin story\'sini izleme maliyeti (ilk izleme)', 0, 50, 7)
ON DUPLICATE KEY UPDATE 
    setting_value = VALUES(setting_value),
    updated_at = CURRENT_TIMESTAMP;

-- story_views tablosuna credits_spent sütunu ekle
ALTER TABLE story_views 
ADD COLUMN IF NOT EXISTS credits_spent INT UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi';

-- bot_media_views tablosu (bot story görüntülenme kayıtları)
CREATE TABLE IF NOT EXISTS bot_media_views (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    media_id INT UNSIGNED NOT NULL COMMENT 'bot_media.id',
    viewer_id INT UNSIGNED NOT NULL COMMENT 'İzleyen kullanıcı users.id',
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_media_viewer (media_id, viewer_id),
    INDEX idx_viewer (viewer_id),
    INDEX idx_media (media_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
