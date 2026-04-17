-- DatingTP - Admin Panel için veritabanı güncellemeleri
-- Bu dosyayı çalıştırarak eksik tabloları ve sütunları ekleyin
-- NOT: Tüm foreign key'ler users.id tipine (INT UNSIGNED) uyumludur

-- Önce varsa tabloları kaldır (bağımlılık sırasına göre)
DROP TABLE IF EXISTS user_media_views;
DROP TABLE IF EXISTS message_queue;
DROP TABLE IF EXISTS bot_media;

-- Bot medya tablosu (çoklu video/audio desteği)
CREATE TABLE bot_media (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bot_id INT UNSIGNED NOT NULL,
    media_type ENUM('video', 'audio') NOT NULL,
    file_path VARCHAR(255) NOT NULL,
    play_count INT UNSIGNED DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_bot_media_type (bot_id, media_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Her kullanıcıya gösterilen medyaları takip et (aynı medya tekrar gösterilmez)
CREATE TABLE user_media_views (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    bot_id INT UNSIGNED NOT NULL,
    media_id INT UNSIGNED NOT NULL,
    view_type ENUM('video', 'audio') NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (media_id) REFERENCES bot_media(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_media (user_id, media_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mesaj kuyruğu tablosu
CREATE TABLE message_queue (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bot_id INT UNSIGNED NOT NULL,
    customer_id INT UNSIGNED NOT NULL,
    message_id INT UNSIGNED NULL,
    content TEXT NOT NULL,
    status ENUM('pending', 'sent', 'failed') DEFAULT 'pending',
    error_message VARCHAR(255) NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    sent_at DATETIME NULL,
    FOREIGN KEY (bot_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_queue_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mesajlara admin atama sütunu ekle (IF NOT EXISTS MySQL 8.0.16+ için)
-- Eğer sütun zaten varsa hata verecektir, o zaman bu satırı atlayın
ALTER TABLE messages ADD COLUMN admin_assigned_id INT UNSIGNED NULL;
ALTER TABLE messages ADD INDEX idx_admin_assigned (admin_assigned_id);
