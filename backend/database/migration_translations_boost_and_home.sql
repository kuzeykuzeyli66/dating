-- DatingTP - Yeni Çeviri Güncellemesi (Boost ve Home)
-- Boost, Home Screen, ve Profil eksikleri
-- DUPLICATE KEY FIX EKLENDİ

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

INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'boost.title', 'Boost Profile'),
('en', 'boost.desc', 'Your profile will be boosted for 5 minutes!'),
('en', 'boost.benefits_title', 'Benefits of this feature:'),
('en', 'boost.feature_1', 'More profile views'),
('en', 'boost.feature_2', 'Higher chance of getting messages'),
('en', 'boost.feature_3', 'Top placement in search results'),
('en', 'boost.cost', 'This will cost {{cost}} credits.'),
('en', 'boost.button', 'Boost Profile'),
('en', 'boost.success', 'Profile boosted successfully!'),
('en', 'boost.error', 'Failed to boost profile')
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

INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'home.search', 'Search'),
('en', 'home.earn_credits', 'Earn Credits'),
('en', 'home.online', 'Online'),
('en', 'home.favorites', 'Favorite'),
('en', 'home.new_members', 'New Members'),
('en', 'home.nearby', 'Nearby'),
('en', 'home.notifications', 'Notifications'),
('en', 'home.all_notifications_read', 'All notifications marked as read'),
('en', 'common.mark_all_read', 'Mark All Read')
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
('tr', 'filter.select_location', 'Konum seçin'),
('tr', 'country.turkey', 'Türkiye'),
('tr', 'country.germany', 'Almanya'),
('tr', 'country.netherlands', 'Hollanda'),
('tr', 'country.france', 'Fransa'),
('tr', 'country.uk', 'İngiltere')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'filter.title', 'Filter'),
('en', 'filter.gender', 'Gender'),
('en', 'filter.all', 'All'),
('en', 'filter.age_range', 'Age Range'),
('en', 'filter.location', 'Location'),
('en', 'filter.apply', 'Apply'),
('en', 'filter.select_location', 'Select location'),
('en', 'country.turkey', 'Turkey'),
('en', 'country.germany', 'Germany'),
('en', 'country.netherlands', 'Netherlands'),
('en', 'country.france', 'France'),
('en', 'country.uk', 'United Kingdom')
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
('tr', 'common.edit', 'Düzenle'),
('tr', 'common.cancel', 'İptal'),
('tr', 'common.error_occurred', 'Hata oluştu: {{error}}'),
('tr', 'profile.highlight_button', 'Öne Çıkar (50 Kredi)'),
('tr', 'support.title', 'Canlı Destek'),
('tr', 'support.subtitle', 'Size yardımcı olmaktan mutluluk duyarız'),
('tr', 'support.connection_error', 'Canlı destek bağlantısı kurulamadı'),
('tr', 'common.free', 'Ücretsiz')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

INSERT INTO translations (language_code, translation_key, translation_value) VALUES
('en', 'common.my_credits', 'My Credits'),
('en', 'common.market', 'Market'),
('en', 'common.earn', 'Earn'),
('en', 'common.male', 'Male'),
('en', 'common.female', 'Female'),
('en', 'profile.credits', 'Credits'),
('en', 'profile.favorites', 'Favorites'),
('en', 'profile.matches', 'Matches'),
('en', 'profile.biography', 'Biography'),
('en', 'profile.no_biography', 'No biography added yet.'),
('en', 'profile.edit_profile', 'Edit Profile'),
('en', 'profile.highlight_profile', 'Boost Profile'),
('en', 'profile.highlight_desc', 'Get more visibility'),
('en', 'profile.interesting_story', 'Interesting Story'),
('en', 'profile.story_exists', 'Story added'),
('en', 'profile.not_added_yet', 'Not added yet'),
('en', 'profile.buy_credits', 'Buy Credits'),
('en', 'profile.my_favorites', 'My Favorites'),
('en', 'profile.my_photos', 'My Photos'),
('en', 'profile.manage_photos', 'Manage your photos'),
('en', 'profile.my_stories', 'My Stories'),
('en', 'profile.delete_account', 'Delete Account'),
('en', 'profile.delete_confirm', 'Are you sure you want to delete your account?'),
('en', 'profile.delete_warning', 'This action cannot be undone and all your data will be deleted.'),
('en', 'profile.delete_my_account', 'Delete My Account'),
('en', 'profile.account_deleted', 'Your account has been deleted'),
('en', 'auth.not_logged_in', 'Not logged in'),
('en', 'auth.logout', 'Logout'),
('en', 'common.edit', 'Edit'),
('en', 'common.cancel', 'Cancel'),
('en', 'common.error_occurred', 'Error occurred: {{error}}'),
('en', 'profile.highlight_button', 'Boost (50 Credits)'),
('en', 'support.title', 'Live Support'),
('en', 'support.subtitle', 'Happy to help you'),
('en', 'support.connection_error', 'Could not connect to live support'),
('en', 'common.free', 'Free')
ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);
