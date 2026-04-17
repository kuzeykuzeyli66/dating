-- Chat Ekranında Hediye Gönderme Hatasını Çözen SQL
-- Sorun: GiftController, 'messages' tablosuna kayıt atarken 'gift_id' sütununa yazmaya çalışıyor ancak bu sütun yok.

ALTER TABLE messages 
ADD COLUMN IF NOT EXISTS gift_id INT UNSIGNED DEFAULT NULL AFTER content,
ADD COLUMN IF NOT EXISTS credits_spent INT UNSIGNED DEFAULT 0 AFTER gift_id;

-- İlişki tanımlama (Opsiyonel ama iyi olur)
-- ALTER TABLE messages ADD CONSTRAINT fk_messages_gift FOREIGN KEY (gift_id) REFERENCES sent_gifts(id) ON DELETE SET NULL;
