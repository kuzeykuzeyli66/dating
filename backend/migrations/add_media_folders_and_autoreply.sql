-- Migration: Bot Media Folders + Conversation Auto-Reply
-- Date: 2026-02-08

-- 1. Bot Media Folders (klasör yönetimi)
CREATE TABLE IF NOT EXISTS bot_media_folders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bot_id INT NOT NULL,
    media_type ENUM('photo_message', 'video_message', 'audio_message') NOT NULL,
    folder_name VARCHAR(255) NOT NULL,
    sort_order INT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_bot_media_type (bot_id, media_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. bot_media tablosuna folder_id ekle
ALTER TABLE bot_media ADD COLUMN folder_id INT NULL DEFAULT NULL AFTER media_type;
ALTER TABLE bot_media ADD INDEX idx_folder (folder_id);

-- 3. Conversation Auto-Reply (ChatGPT otomatik yanıt)
CREATE TABLE IF NOT EXISTS conversation_auto_reply (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT NOT NULL,
    is_active TINYINT(1) DEFAULT 0,
    activated_by INT NULL,
    activated_at DATETIME NULL,
    deactivated_at DATETIME NULL,
    last_reply_at DATETIME NULL,
    total_replies INT DEFAULT 0,
    UNIQUE KEY uq_conversation (conversation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
