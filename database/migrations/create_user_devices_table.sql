-- DatingTP - User Devices Table Migration
-- Stores FCM tokens for push notifications

CREATE TABLE IF NOT EXISTS `user_devices` (
  `id` INT(10) UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT(10) UNSIGNED NOT NULL,
  `fcm_token` VARCHAR(255) NOT NULL UNIQUE,
  `device_type` ENUM('android', 'ios') NOT NULL,
  `device_model` VARCHAR(100) DEFAULT NULL,
  `app_version` VARCHAR(20) DEFAULT NULL,
  `is_active` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  INDEX `idx_user_id` (`user_id`),
  INDEX `idx_fcm_token` (`fcm_token`),
  INDEX `idx_is_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
