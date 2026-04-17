-- DatingTP - Notifications Table: SADECE Eksik Index'leri Ekle
-- 
-- CANLI DATABASE DURUMU:
-- - priority kolonu ZATEN VAR (duplicate column hatası alındı)
-- - idx_type ZATEN VAR (schema.sql satır 1946)
-- - idx_read ZATEN VAR (schema.sql satır 1947)
-- - idx_created ZATEN VAR (schema.sql satır 1948)
--
-- SADECE BUNLARI EKLE:
-- - idx_user_read (user_id, is_read) composite index
-- - idx_priority (priority) index
--
-- NOT: Diğer hiçbir şey ekleme, hepsi zaten var!

-- Sadece eksik 2 index'i ekle
ALTER TABLE `notifications`
  ADD INDEX `idx_user_read` (`user_id`, `is_read`),
  ADD INDEX `idx_priority` (`priority`);
