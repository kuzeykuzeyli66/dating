-- Unlocked Content Table
-- Kullanıcıların kredi harcayarak açtığı içerikleri takip eder (fotoğraf, video, ses vb.)

CREATE TABLE IF NOT EXISTS `unlocked_content` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT 'Içeriği açan kullanıcı',
  `content_type` enum('photo','video','audio','story') NOT NULL DEFAULT 'photo',
  `content_id` int(11) NOT NULL COMMENT 'Açılan içeriğin ID si (user_media.id vb.)',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_unlock` (`user_id`, `content_type`, `content_id`),
  KEY `idx_user_content` (`user_id`, `content_type`),
  KEY `idx_content` (`content_type`, `content_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
