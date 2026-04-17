-- DatingTP - Müşteri Özellikleri Tam Migration
-- Google/Apple Login, Swipe/Match, Ad Rewards, Customer Stories
-- NOT: Tüm ID'ler INT UNSIGNED olarak users.id ile uyumlu

-- =============================================
-- 1. SOSYAL GİRİŞ (Google/Apple)
-- =============================================
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS google_id VARCHAR(100) NULL UNIQUE COMMENT 'Google OAuth ID',
    ADD COLUMN IF NOT EXISTS apple_id VARCHAR(100) NULL UNIQUE COMMENT 'Apple Sign In ID',
    ADD COLUMN IF NOT EXISTS auth_provider ENUM('email', 'google', 'apple') DEFAULT 'email' COMMENT 'Kayıt yöntemi';

CREATE INDEX IF NOT EXISTS idx_users_google ON users(google_id);
CREATE INDEX IF NOT EXISTS idx_users_apple ON users(apple_id);

-- =============================================
-- 2. SWIPE/MATCH SİSTEMİ
-- =============================================

-- Önce varsa tabloları temizle
DROP TABLE IF EXISTS story_views;
DROP TABLE IF EXISTS customer_stories;
DROP TABLE IF EXISTS ad_views;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS user_swipes;

-- Swipe kayıtları (beğeni/geçme)
CREATE TABLE user_swipes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL COMMENT 'Swipe yapan',
    target_id INT UNSIGNED NOT NULL COMMENT 'Swipe yapılan',
    swipe_type ENUM('like', 'dislike', 'super_like') NOT NULL,
    credits_spent INT UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_swipe (user_id, target_id),
    INDEX idx_target (target_id),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (target_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Eşleşmeler (karşılıklı beğeni)
CREATE TABLE matches (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user1_id INT UNSIGNED NOT NULL COMMENT 'İlk beğenen',
    user2_id INT UNSIGNED NOT NULL COMMENT 'İkinci beğenen (eşleşmeyi tamamlayan)',
    matched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active TINYINT(1) DEFAULT 1 COMMENT 'Aktif mi (unmatch yapılabilir)',
    UNIQUE KEY unique_match (user1_id, user2_id),
    INDEX idx_user1 (user1_id),
    INDEX idx_user2 (user2_id),
    FOREIGN KEY (user1_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (user2_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 3. REKLAM İZLEME TAKİBİ
-- =============================================
CREATE TABLE ad_views (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    ad_type ENUM('rewarded', 'interstitial', 'banner') DEFAULT 'rewarded',
    credits_earned INT UNSIGNED DEFAULT 0 COMMENT 'Kazanılan kredi',
    ad_network VARCHAR(50) DEFAULT 'admob' COMMENT 'Reklam ağı',
    view_date DATE NOT NULL COMMENT 'İzleme günü (limit kontrolü için)',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_date (user_id, view_date),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 4. MÜŞTERİ STORY (Admin Onaylı)
-- =============================================
CREATE TABLE customer_stories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL COMMENT 'Story sahibi',
    media_type ENUM('photo', 'video') NOT NULL,
    media_path VARCHAR(255) NOT NULL,
    caption VARCHAR(500) NULL COMMENT 'Açıklama',
    credits_spent INT UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi',
    status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    admin_id INT UNSIGNED NULL COMMENT 'Onaylayan/reddeden admin',
    admin_note VARCHAR(255) NULL COMMENT 'Admin notu',
    reviewed_at TIMESTAMP NULL,
    expires_at TIMESTAMP NULL COMMENT 'Yayın bitiş tarihi (24 saat)',
    view_count INT UNSIGNED DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_expires (expires_at),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Story görüntüleme takibi
CREATE TABLE story_views (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    story_id INT UNSIGNED NOT NULL,
    viewer_id INT UNSIGNED NOT NULL,
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_view (story_id, viewer_id),
    FOREIGN KEY (story_id) REFERENCES customer_stories(id) ON DELETE CASCADE,
    FOREIGN KEY (viewer_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 5. SİSTEM AYARLARINA YENİ DEĞERLER
-- =============================================
INSERT INTO system_settings (setting_key, setting_value, setting_type, category, label, description, min_value, max_value, sort_order) VALUES
('cost_story_upload', '20', 'integer', 'profile_costs', 'Story Yükle', 'Müşteri story yükleme maliyeti (admin onayına tabi)', 0, 100, 7),
('story_duration_hours', '24', 'integer', 'general', 'Story Süresi (saat)', 'Story yayında kalma süresi', 1, 72, 4),
('cost_swipe_like', '1', 'integer', 'social_costs', 'Swipe Beğen', 'Normal beğeni maliyeti', 0, 50, 4),
('cost_swipe_dislike', '0', 'integer', 'social_costs', 'Swipe Geç', 'Geçme işlemi maliyeti (genellikle ücretsiz)', 0, 10, 5),
('daily_free_swipes', '10', 'integer', 'social_costs', 'Günlük Ücretsiz Swipe', 'Günlük ücretsiz swipe hakkı', 0, 100, 6)
ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value);
