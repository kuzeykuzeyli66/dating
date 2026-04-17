-- Messages tablosundaki kısıtlamaları gevşet (Hata önleyici)
ALTER TABLE messages MODIFY COLUMN sent_by_admin_id INT UNSIGNED NULL DEFAULT NULL;

-- Eğer gift_id ve credits_spent hala eklenmediyse tekrar dene (Duplicate error verirse sorun yok demektir)
-- ALTER TABLE messages ADD COLUMN IF NOT EXISTS gift_id INT UNSIGNED DEFAULT NULL AFTER content;
-- ALTER TABLE messages ADD COLUMN IF NOT EXISTS credits_spent INT UNSIGNED DEFAULT 0 AFTER gift_id;
