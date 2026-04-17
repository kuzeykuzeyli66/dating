-- DatingTP - Eksik Türkçe Çeviriler
-- Bu SQL dosyası, eksik olan çeviri key'lerini içerir
-- Dil kodu: tr (Türkçe)

-- =============================================
-- FİLTRE (Filter)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'filter.title', 'Filtreler'),
('tr', 'filter.gender', 'Cinsiyet'),
('tr', 'filter.age_range', 'Yaş Aralığı'),
('tr', 'filter.country', 'Ülke'),
('tr', 'filter.apply', 'Filtreleri Uygula'),
('tr', 'filter.clear', 'Temizle'),
('tr', 'filter.all', 'Tümü')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- BOŞ DURUMLAR (Empty States)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'empty.no_notifications', 'Henüz bildiriminiz yok'),
('tr', 'empty.no_stories', 'Henüz story yüklemediniz'),
('tr', 'empty.no_biography', 'Henüz biyografi eklenmemiş.'),
('tr', 'empty.no_photos', 'Henüz fotoğraf yok'),
('tr', 'empty.no_matches', 'Henüz eşleşmeniz yok'),
('tr', 'empty.no_likes', 'Henüz sizi beğenen yok'),
('tr', 'empty.no_calls', 'Henüz arama yapmadınız'),
('tr', 'empty.no_gifts', 'Henüz hediye yok')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- ÜLKELER (Countries)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'country.turkey', '🇹🇷 Türkiye'),
('tr', 'country.germany', '🇩🇪 Almanya'),
('tr', 'country.netherlands', '🇳🇱 Hollanda'),
('tr', 'country.france', '🇫🇷 Fransa'),
('tr', 'country.uk', '🇬🇧 İngiltere')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- ÖNE ÇIKAN (Highlighted)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'home.highlighted', 'ÖNE ÇIKAN'),
('tr', 'home.story_hint', 'İlginç bir story yükleyin')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
