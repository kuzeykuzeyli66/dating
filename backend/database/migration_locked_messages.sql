-- Kilitli mesajlar için sütunlar ekle
ALTER TABLE messages 
ADD COLUMN is_locked TINYINT(1) DEFAULT 0 AFTER media_path,
ADD COLUMN unlock_price INT DEFAULT 0 AFTER is_locked;

-- Mesaj kilidini açanları takip etmek için tablo (Eğer yoksa)
-- bot_media_views daha önce varmış ama messages için ayrı bir tablo daha temiz olabilir veya
-- bot_media_views tablosunu genişletip 'type' sütunu ekleyebiliriz (photo, message_media, etc.)
-- Şimdilik 'unlocked_messages' tablosu oluşturalım, daha temiz.

CREATE TABLE IF NOT EXISTS unlocked_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL, -- Kilidi açan müşteri
    message_id INT NOT NULL, -- Açılan mesaj
    price_paid INT NOT NULL, -- Ödenen miktar
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (message_id) REFERENCES messages(id) ON DELETE CASCADE,
    UNIQUE KEY unique_unlock (user_id, message_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
