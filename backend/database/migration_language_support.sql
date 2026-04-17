-- Dil Desteği Migration
-- Users tablosuna ve Bot mesaj tablolarına dil sütunu ekler

-- 1. Users tablosuna dil kodu ekle
ALTER TABLE users ADD COLUMN language_code VARCHAR(5) DEFAULT 'tr' AFTER type;

-- 2. Welcome Messages tablosuna dil kodu ekle
ALTER TABLE welcome_messages ADD COLUMN language_code VARCHAR(5) DEFAULT 'tr' AFTER gender_target;
-- Mevcut mesajları TR olarak işaretle (zaten default tr ama garanti olsun)
UPDATE welcome_messages SET language_code = 'tr';

-- 3. Reminder Messages tablosuna dil kodu ekle
ALTER TABLE reminder_messages ADD COLUMN language_code VARCHAR(5) DEFAULT 'tr' AFTER gender_target;
UPDATE reminder_messages SET language_code = 'tr';

-- 4. İngilizce Örnek Mesajlar (Welcome)
INSERT INTO welcome_messages (setting_id, gender_target, language_code, message_type, message_text, is_active) VALUES
(1, 'male', 'en', 'text', 'Hey handsome! Nice to see you online 😉', 1),
(1, 'male', 'en', 'text', 'Hi! How are you doing today?', 1),
(1, 'female', 'en', 'text', 'Hello beautiful! Welcome back ✨', 1);

-- 5. İngilizce Örnek Mesajlar (Reminder)
INSERT INTO reminder_messages (setting_id, gender_target, language_code, message_type, message_text, is_active) VALUES
(1, 'male', 'en', 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', 1),
(1, 'male', 'en', 'text', 'Where have you been? Come chat with me!', 1);
