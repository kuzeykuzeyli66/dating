-- DatingTP - User Media Table: Admin Onay Kolonu Ekleme
-- Upload edilen fotoğraflar superadmin onayına düşecek

ALTER TABLE `user_media`
  ADD COLUMN `is_approved` TINYINT(1) NOT NULL DEFAULT 0 COMMENT 'Superadmin onayı (0=bekliyor, 1=onaylandı)' AFTER `is_active`,
  ADD COLUMN `approved_by` INT(10) UNSIGNED NULL COMMENT 'Onaylayan admin user_id' AFTER `is_approved`,
  ADD COLUMN `approved_at` TIMESTAMP NULL COMMENT 'Onaylanma tarihi' AFTER `approved_by`,
  ADD INDEX `idx_is_approved` (`is_approved`),
  ADD INDEX `idx_user_approved` (`user_id`, `is_approved`);

-- Foreign key constraint
ALTER TABLE `user_media`
  ADD CONSTRAINT `user_media_approved_by_fk` 
  FOREIGN KEY (`approved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL;

-- İlk fotoğrafları (zaten var olanlar) otomatik onayla
UPDATE `user_media` 
SET `is_approved` = 1, `approved_at` = NOW()
WHERE `type` = 'photo' AND `is_approved` = 0;
