-- Hediye Tablosunu Sıfırla ve Doğru Şekilde Yeniden Oluştur
-- DİKKAT: Eski hediye kayıtları silinecektir (Zaten çalışmadığı için sorun değil)

DROP TABLE IF EXISTS sent_gifts;

CREATE TABLE sent_gifts (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    
    -- Hediye Bilgileri
    gift_item_id INT UNSIGNED NOT NULL COMMENT 'Katalogdaki hediye ID',
    gift_id INT UNSIGNED NOT NULL COMMENT 'Legacy: gift_item_id kopyası',
    
    -- Kullanıcılar
    sender_id INT UNSIGNED NOT NULL COMMENT 'Gönderen',
    receiver_id INT UNSIGNED NOT NULL COMMENT 'Alan',
    
    -- Detaylar
    gift_type VARCHAR(20) DEFAULT 'png',
    gift_name VARCHAR(100) NULL,
    gift_emoji VARCHAR(20) NULL,
    
    -- Muhasebe
    credits_sent INT UNSIGNED NOT NULL DEFAULT 0,
    credits_spent INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Legacy: credits_sent kopyası',
    credits_received INT UNSIGNED NOT NULL DEFAULT 0,
    commission INT UNSIGNED NOT NULL DEFAULT 0,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- İlişkiler
    INDEX idx_sender (sender_id),
    INDEX idx_receiver (receiver_id),
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (gift_item_id) REFERENCES gifts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
