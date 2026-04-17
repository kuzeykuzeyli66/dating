-- DatingTP - Bot Sistemi Tam Migration
-- Tüm eksik alanlar ve tablolar
-- NOT: Tüm ID'ler INT UNSIGNED olarak users.id ile uyumlu

-- =============================================
-- 1. USERS TABLOSU - LOKASYON ALANLARI
-- =============================================
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS country_id INT UNSIGNED NULL COMMENT 'Ülke ID',
    ADD COLUMN IF NOT EXISTS city_id INT UNSIGNED NULL COMMENT 'Şehir ID',
    ADD COLUMN IF NOT EXISTS district VARCHAR(100) NULL COMMENT 'İlçe adı';

-- =============================================
-- 2. USER_PROFILES - İLGİNÇ HİKAYE
-- =============================================
ALTER TABLE user_profiles 
    ADD COLUMN IF NOT EXISTS interesting_story TEXT NULL COMMENT 'Başından geçen ilginç hikaye',
    ADD COLUMN IF NOT EXISTS story_preview_length INT DEFAULT 350 COMMENT 'Ücretsiz görünen karakter sayısı',
    ADD COLUMN IF NOT EXISTS has_video_call TINYINT(1) DEFAULT 0 COMMENT 'Görüntülü arama dosyası var mı',
    ADD COLUMN IF NOT EXISTS has_audio_call TINYINT(1) DEFAULT 0 COMMENT 'Sesli arama dosyası var mı';

-- =============================================
-- 3. BOT_MEDIA TABLOSU - MESAJ TİPLERİ
-- =============================================
-- media_type artık: video, audio, video_message, audio_message, photo_message, story
ALTER TABLE bot_media 
    MODIFY COLUMN media_type ENUM('video', 'audio', 'video_message', 'audio_message', 'photo_message', 'story') NOT NULL;

-- =============================================
-- 4. BOT GÖNDERİLEN MESAJ TAKİBİ
-- =============================================
DROP TABLE IF EXISTS bot_sent_messages;
CREATE TABLE bot_sent_messages (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bot_id INT UNSIGNED NOT NULL COMMENT 'Bot ID',
    customer_id INT UNSIGNED NOT NULL COMMENT 'Müşteri ID',
    media_id INT UNSIGNED NOT NULL COMMENT 'Gönderilen medya ID',
    message_type ENUM('photo', 'video', 'audio') NOT NULL COMMENT 'Mesaj tipi',
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_bot_customer_media (bot_id, customer_id, media_id),
    INDEX idx_bot_customer (bot_id, customer_id),
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (media_id) REFERENCES bot_media(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Botun müşteriye gönderdiği medyalar (tekrar engeli)';

-- =============================================
-- 5. BOT ARAMA ENGELİ TAKİBİ
-- =============================================
DROP TABLE IF EXISTS bot_call_blocks;
CREATE TABLE bot_call_blocks (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bot_id INT UNSIGNED NOT NULL COMMENT 'Bot ID',
    customer_id INT UNSIGNED NOT NULL COMMENT 'Müşteri ID',
    call_type ENUM('video', 'audio') NOT NULL COMMENT 'Arama tipi',
    first_call_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'İlk arama zamanı',
    is_blocked TINYINT(1) DEFAULT 1 COMMENT 'Engelli mi',
    UNIQUE KEY unique_bot_customer_type (bot_id, customer_id, call_type),
    INDEX idx_customer_bot (customer_id, bot_id),
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Müşterinin botu tekrar aramasını engeller';

-- =============================================
-- 6. ÜLKELER TABLOSU (zaten varsa atla)
-- =============================================
-- Tablo yapısı mevcut veritabanına bağlı, eğer yoksa oluşturur
CREATE TABLE IF NOT EXISTS countries (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    code VARCHAR(3) NOT NULL,
    is_active TINYINT(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Türkiye ekle (yoksa)
INSERT IGNORE INTO countries (id, name, code, is_active) VALUES
(1, 'Türkiye', 'TR', 1);

-- =============================================
-- 7. ŞEHİRLER TABLOSU (Türkiye için)
-- =============================================
-- Tablo zaten varsa bu bölümü atlayın
CREATE TABLE IF NOT EXISTS cities (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    country_id INT UNSIGNED NOT NULL DEFAULT 1,
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_ar VARCHAR(100) NULL,
    latitude DECIMAL(10,8) NOT NULL DEFAULT 0,
    longitude DECIMAL(11,8) NOT NULL DEFAULT 0,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_country (country_id),
    FOREIGN KEY (country_id) REFERENCES countries(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Türkiye şehirleri (mevcut cities tablosuna uygun)
INSERT IGNORE INTO cities (id, country_id, name) VALUES
(1, 1, 'Adana'), (2, 1, 'Adıyaman'), (3, 1, 'Afyonkarahisar'),
(4, 1, 'Ağrı'), (5, 1, 'Amasya'), (6, 1, 'Ankara'),
(7, 1, 'Antalya'), (8, 1, 'Artvin'), (9, 1, 'Aydın'),
(10, 1, 'Balıkesir'), (11, 1, 'Bilecik'), (12, 1, 'Bingöl'),
(13, 1, 'Bitlis'), (14, 1, 'Bolu'), (15, 1, 'Burdur'),
(16, 1, 'Bursa'), (17, 1, 'Çanakkale'), (18, 1, 'Çankırı'),
(19, 1, 'Çorum'), (20, 1, 'Denizli'), (21, 1, 'Diyarbakır'),
(22, 1, 'Edirne'), (23, 1, 'Elazığ'), (24, 1, 'Erzincan'),
(25, 1, 'Erzurum'), (26, 1, 'Eskişehir'), (27, 1, 'Gaziantep'),
(28, 1, 'Giresun'), (29, 1, 'Gümüşhane'), (30, 1, 'Hakkari'),
(31, 1, 'Hatay'), (32, 1, 'Isparta'), (33, 1, 'Mersin'),
(34, 1, 'İstanbul'), (35, 1, 'İzmir'), (36, 1, 'Kars'),
(37, 1, 'Kastamonu'), (38, 1, 'Kayseri'), (39, 1, 'Kırklareli'),
(40, 1, 'Kırşehir'), (41, 1, 'Kocaeli'), (42, 1, 'Konya'),
(43, 1, 'Kütahya'), (44, 1, 'Malatya'), (45, 1, 'Manisa'),
(46, 1, 'Kahramanmaraş'), (47, 1, 'Mardin'), (48, 1, 'Muğla'),
(49, 1, 'Muş'), (50, 1, 'Nevşehir'), (51, 1, 'Niğde'),
(52, 1, 'Ordu'), (53, 1, 'Rize'), (54, 1, 'Sakarya'),
(55, 1, 'Samsun'), (56, 1, 'Siirt'), (57, 1, 'Sinop'),
(58, 1, 'Sivas'), (59, 1, 'Tekirdağ'), (60, 1, 'Tokat'),
(61, 1, 'Trabzon'), (62, 1, 'Tunceli'), (63, 1, 'Şanlıurfa'),
(64, 1, 'Uşak'), (65, 1, 'Van'), (66, 1, 'Yozgat'),
(67, 1, 'Zonguldak'), (68, 1, 'Aksaray'), (69, 1, 'Bayburt'),
(70, 1, 'Karaman'), (71, 1, 'Kırıkkale'), (72, 1, 'Batman'),
(73, 1, 'Şırnak'), (74, 1, 'Bartın'), (75, 1, 'Ardahan'),
(76, 1, 'Iğdır'), (77, 1, 'Yalova'), (78, 1, 'Karabük'),
(79, 1, 'Kilis'), (80, 1, 'Osmaniye'), (81, 1, 'Düzce');

-- Index (zaten varsa hata vermez)
CREATE INDEX IF NOT EXISTS idx_users_location ON users(country_id, city_id);
CREATE INDEX IF NOT EXISTS idx_bot_media_type ON bot_media(bot_id, media_type);
