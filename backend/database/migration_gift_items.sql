-- DatingTP - Hediye Kataloğu Migration
-- Lottie JSON, GIF, PNG destekli hediye sistemi

-- =============================================
-- HEDİYE ÖĞELERİ TABLOSU
-- =============================================
CREATE TABLE IF NOT EXISTS gift_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL COMMENT 'Hediye adı (TR)',
    name_en VARCHAR(100) DEFAULT NULL COMMENT 'Hediye adı (EN)',
    emoji VARCHAR(20) DEFAULT '🎁' COMMENT 'Fallback emoji',
    animation_type ENUM('lottie', 'gif', 'png') NOT NULL DEFAULT 'png' COMMENT 'Animasyon tipi',
    animation_file VARCHAR(255) DEFAULT NULL COMMENT 'Animasyon dosya yolu (uploads/gifts/)',
    credits_cost INT UNSIGNED NOT NULL DEFAULT 10 COMMENT 'Hediye maliyeti (kredi)',
    category VARCHAR(50) DEFAULT 'general' COMMENT 'Kategori (love, fun, special, etc.)',
    is_active TINYINT(1) DEFAULT 1 COMMENT 'Aktif mi?',
    is_animated TINYINT(1) DEFAULT 1 COMMENT 'Animasyonlu mu?',
    sort_order INT UNSIGNED DEFAULT 0 COMMENT 'Sıralama',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hediye kataloğu';

-- =============================================
-- GÖNDERİLEN HEDİYELER TABLOSU (güncelleme)
-- =============================================
ALTER TABLE gifts 
    ADD COLUMN IF NOT EXISTS gift_item_id INT UNSIGNED DEFAULT NULL COMMENT 'Katalogdan seçilen hediye' AFTER id,
    ADD FOREIGN KEY (gift_item_id) REFERENCES gift_items(id) ON DELETE SET NULL;

-- =============================================
-- DEFAULT HEDİYELER (emoji fallback ile)
-- =============================================
INSERT INTO gift_items (name, name_en, emoji, animation_type, credits_cost, category, sort_order, is_animated) VALUES
-- Aşk Kategorisi
('Kalp', 'Heart', '❤️', 'png', 5, 'love', 1, 0),
('Kırmızı Gül', 'Red Rose', '🌹', 'png', 10, 'love', 2, 0),
('Çikolata', 'Chocolate', '🍫', 'png', 15, 'love', 3, 0),
('Aşk Mektubu', 'Love Letter', '💌', 'png', 20, 'love', 4, 0),
('Gül Buketi', 'Rose Bouquet', '💐', 'png', 50, 'love', 5, 0),
('Elmas Yüzük', 'Diamond Ring', '💍', 'png', 100, 'love', 6, 0),

-- Eğlence Kategorisi
('Kahve', 'Coffee', '☕', 'png', 5, 'fun', 10, 0),
('Pizza', 'Pizza', '🍕', 'png', 10, 'fun', 11, 0),
('Donut', 'Donut', '🍩', 'png', 8, 'fun', 12, 0),
('Kokteyl', 'Cocktail', '🍹', 'png', 15, 'fun', 13, 0),
('Parti Konfeti', 'Party', '🎉', 'png', 20, 'fun', 14, 0),
('Bira', 'Beer', '🍺', 'png', 12, 'fun', 15, 0),

-- Özel Kategorisi
('Taç', 'Crown', '👑', 'png', 75, 'special', 20, 0),
('Yıldız', 'Star', '⭐', 'png', 25, 'special', 21, 0),
('Alev', 'Fire', '🔥', 'png', 30, 'special', 22, 0),
('Gökkuşağı', 'Rainbow', '🌈', 'png', 40, 'special', 23, 0),
('Unicorn', 'Unicorn', '🦄', 'png', 60, 'special', 24, 0),
('Roket', 'Rocket', '🚀', 'png', 80, 'special', 25, 0),

-- Premium Kategorisi
('Lüks Araba', 'Luxury Car', '🏎️', 'png', 200, 'premium', 30, 0),
('Özel Jet', 'Private Jet', '✈️', 'png', 300, 'premium', 31, 0),
('Yat', 'Yacht', '🛳️', 'png', 400, 'premium', 32, 0),
('Kale', 'Castle', '🏰', 'png', 500, 'premium', 33, 0);

-- =============================================
-- MESAJLAR TABLOSUNA HEDİYE REFERANSI
-- =============================================
ALTER TABLE messages
    ADD COLUMN IF NOT EXISTS gift_id INT UNSIGNED DEFAULT NULL COMMENT 'Gönderilen hediye ID' AFTER credits_spent,
    ADD FOREIGN KEY (gift_id) REFERENCES gifts(id) ON DELETE SET NULL;

-- Index for better performance
CREATE INDEX IF NOT EXISTS idx_gift_items_active ON gift_items(is_active, sort_order);
CREATE INDEX IF NOT EXISTS idx_gift_items_category ON gift_items(category, is_active);
