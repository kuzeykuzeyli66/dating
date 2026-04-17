-- Kilitli Mesajlar İçin Eksik Çeviriler (TÜRKÇE)
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'chat.unlock_media', 'Medyayı Aç'),
('tr', 'chat.unlock_confirm', 'Bu medyayı açmak için {price} kredi gerekiyor. Onaylıyor musunuz?'),
('tr', 'chat.unlock_now', 'Şimdi Aç'),
('tr', 'chat.media_unlocked', 'Kilidi başarıyla açtınız!'),
('tr', 'chat.unlock_failed', 'Kilit açma işlemi başarısız'),
('tr', 'chat.locked_photo', 'Kilitli Fotoğraf'),
('tr', 'chat.locked_video', 'Kilitli Video'),
('tr', 'chat.locked_audio', 'Kilitli Ses Mesajı')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- Kilitli Mesajlar İçin Eksik Çeviriler (İNGİLİZCE)
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'chat.unlock_media', 'Unlock Media'),
('en', 'chat.unlock_confirm', 'Unlock this media for {price} credits. Do you confirm?'),
('en', 'chat.unlock_now', 'Unlock Now'),
('en', 'chat.media_unlocked', 'Media unlocked successfully!'),
('en', 'chat.unlock_failed', 'Failed to unlock media'),
('en', 'chat.locked_photo', 'Locked Photo'),
('en', 'chat.locked_video', 'Locked Video'),
('en', 'chat.locked_audio', 'Locked Audio Message')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
