-- Mesaj çeviri desteği
ALTER TABLE messages ADD COLUMN translated_content TEXT DEFAULT NULL AFTER content;
