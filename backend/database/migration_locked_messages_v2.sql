-- Kilitli mesajlar için sütunlar ekle (Zaten eklenmediyse diye IF NOT EXISTS kontrolü eklemek zor, manuel kontrol edilecek)
-- Eğer hata alırsanız bu kısmı atlayıp alttaki tablo oluşturmaya geçin.
ALTER TABLE messages 
ADD COLUMN IF NOT EXISTS is_locked TINYINT(1) DEFAULT 0 AFTER media_path,
ADD COLUMN IF NOT EXISTS unlock_price INT DEFAULT 5 AFTER is_locked;

-- Kilidi açılan mesajları takip eden tablo
-- DÜZELTME: ID'ler INT UNSIGNED yapıldı (users.id ile uyumlu olması için)
CREATE TABLE IF NOT EXISTS unlocked_messages (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,       -- INT -> INT UNSIGNED
    message_id INT UNSIGNED NOT NULL,    -- INT -> INT UNSIGNED (Proje standardı)
    price_paid INT UNSIGNED NOT NULL,    -- Fiyat negatif olamaz
    unlocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (message_id) REFERENCES messages(id) ON DELETE CASCADE,
    UNIQUE KEY unique_unlock (user_id, message_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
