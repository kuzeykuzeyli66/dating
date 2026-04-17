-- Create missing sent_gifts table required by GiftController
CREATE TABLE IF NOT EXISTS sent_gifts (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    gift_item_id INT UNSIGNED NOT NULL COMMENT 'Katalogdaki hediye ID',
    sender_id INT UNSIGNED NOT NULL COMMENT 'Gönderen kullanıcı',
    receiver_id INT UNSIGNED NOT NULL COMMENT 'Alan kullanıcı',
    gift_type VARCHAR(20) DEFAULT 'png' COMMENT 'Hediye tipi (png, lottie)',
    gift_name VARCHAR(100) NULL COMMENT 'Hediye adı (Tarihçe için)',
    gift_emoji VARCHAR(20) NULL COMMENT 'Hediye emojisi',
    credits_sent INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Hediye bedeli',
    credits_received INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Alıcının kazandığı',
    commission INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Sistem komisyonu',
    -- Eski kod uyumluluğu için (Controller force ediyor)
    gift_id INT UNSIGNED NOT NULL COMMENT 'gift_item_id ile aynı', 
    credits_spent INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'credits_sent ile aynı',
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    INDEX idx_sender (sender_id),
    INDEX idx_receiver (receiver_id),
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (gift_item_id) REFERENCES gifts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Gifts tablosuna eksik kolonları ekle (Eğer yoksa)
ALTER TABLE gifts 
ADD COLUMN IF NOT EXISTS name_en VARCHAR(100) NULL AFTER name,
ADD COLUMN IF NOT EXISTS emoji VARCHAR(20) DEFAULT '🎁' AFTER icon_path,
ADD COLUMN IF NOT EXISTS animation_type ENUM('png', 'lottie') DEFAULT 'png' AFTER emoji;
