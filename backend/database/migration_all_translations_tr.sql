-- DatingTP - Kapsamlı Çeviri Güncellemesi
-- HomeScreen, MyProfileScreen, ConversationsScreen Eksikleri

-- =============================================
-- BOOST FEATURE (Öne Çıkarma)
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'boost.title', 'Profilimi Öne Çıkar'),
('tr', 'boost.desc', '5 dakika boyunca profiliniz öne çıkarılacak!'),
('tr', 'boost.benefits_title', 'Bu özellik sayesinde:'),
('tr', 'boost.feature_1', 'Daha fazla profil görüntülenmesi'),
('tr', 'boost.feature_2', 'Daha fazla mesaj alma şansı'),
('tr', 'boost.feature_3', 'Arama sonuçlarında üst sıralarda yer alma'),
('tr', 'boost.cost', 'Bu işlem {{cost}} kredi karşılığında yapılacaktır.'),
('tr', 'boost.button', 'Profilimi Öne Çıkar'),
('tr', 'boost.success', 'Profiliniz başarıyla öne çıkarıldı!'),
('tr', 'boost.error', 'Profil öne çıkarılamadı')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- HOME SCREEN & TABS
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'home.search', 'Ara'),
('tr', 'home.earn_credits', 'Kredi Kazan'),
('tr', 'home.online', 'Online'),
('tr', 'home.favorites', 'Favori'),
('tr', 'home.new_members', 'Yeni Üyeler'),
('tr', 'home.nearby', 'Yakındakiler'),
('tr', 'home.notifications', 'Bildirimler'),
('tr', 'home.all_notifications_read', 'Tüm bildirimler okundu olarak işaretlendi'),
('tr', 'common.mark_all_read', 'Tümünü Okundu İşaretle')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- FILTERS
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'filter.title', 'Filtrele'),
('tr', 'filter.gender', 'Cinsiyet'),
('tr', 'filter.all', 'Hepsi'),
('tr', 'filter.age_range', 'Yaş Aralığı'),
('tr', 'filter.location', 'Konum'),
('tr', 'filter.apply', 'Uygula'),
('tr', 'country.turkey', 'Türkiye'),
('tr', 'country.germany', 'Almanya'),
('tr', 'country.netherlands', 'Hollanda'),
('tr', 'country.france', 'Fransa'),
('tr', 'country.uk', 'İngiltere')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

-- =============================================
-- COMMON & PROFILE
-- =============================================
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('tr', 'common.my_credits', 'Kredilerim'),
('tr', 'common.market', 'Market'),
('tr', 'common.earn', 'Kazan'),
('tr', 'common.male', 'Erkek'),
('tr', 'common.female', 'Kadın'),
('tr', 'profile.credits', 'Kredi'),
('tr', 'profile.favorites', 'Favori'),
('tr', 'profile.matches', 'Eşleşme'),
('tr', 'profile.biography', 'Biyografi'),
('tr', 'profile.no_biography', 'Henüz biyografi eklenmemiş.'),
('tr', 'profile.edit_profile', 'Profili Düzenle'),
('tr', 'profile.highlight_profile', 'Profilimi Öne Çıkar'),
('tr', 'profile.highlight_desc', 'Daha fazla görünürlük kazan'),
('tr', 'profile.interesting_story', 'İlginç Hikaye'),
('tr', 'profile.story_exists', 'Hikaye eklendi'),
('tr', 'profile.not_added_yet', 'Henüz eklenmedi'),
('tr', 'profile.buy_credits', 'Kredi Satın Al'),
('tr', 'profile.my_favorites', 'Favorilerim'),
('tr', 'profile.my_photos', 'Fotoğraflarım'),
('tr', 'profile.manage_photos', 'Fotoğraflarını yönet'),
('tr', 'profile.my_stories', 'Storylerim'),
('tr', 'profile.delete_account', 'Hesabı Sil'),
('tr', 'profile.delete_confirm', 'Hesabınızı silmek istediğinize emin misiniz?'),
('tr', 'profile.delete_warning', 'Bu işlem geri alınamaz ve tüm verileriniz silinir.'),
('tr', 'profile.delete_my_account', 'Hesabımı Sil'),
('tr', 'profile.account_deleted', 'Hesabınız silindi'),
('tr', 'auth.not_logged_in', 'Giriş yapılmadı'),
('tr', 'auth.logout', 'Çıkış Yap'),
('tr', 'common.edit', 'Düzenle')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
