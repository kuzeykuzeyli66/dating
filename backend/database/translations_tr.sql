-- DatingTP - Varsayılan Türkçe Çeviriler
-- Bu SQL dosyası, uygulamanın tüm kullanıcı arayüzü metinlerini içerir
-- Dil kodu: tr (Türkçe)

-- Önce Türkçe dilini ekle (varsa atla)
INSERT IGNORE INTO languages (code, name, native_name, direction, is_active, is_default, sort_order)
VALUES ('tr', 'Turkish', 'Türkçe', 'ltr', 1, 1, 1);

-- Çevirileri ekle
INSERT INTO translations (language_code, translation_key, translation_value) VALUES
-- =============================================
-- AUTH (Kimlik Doğrulama)
-- =============================================
('tr', 'auth.welcome', 'Hoş Geldin'),
('tr', 'auth.login_subtitle', 'Hesabına giriş yap'),
('tr', 'auth.login', 'Giriş Yap'),
('tr', 'auth.logout', 'Çıkış Yap'),
('tr', 'auth.register', 'Kayıt Ol'),
('tr', 'auth.email', 'E-posta'),
('tr', 'auth.email_hint', 'ornek@mail.com'),
('tr', 'auth.password', 'Şifre'),
('tr', 'auth.password_confirm', 'Şifre Tekrar'),
('tr', 'auth.forgot_password', 'Şifremi Unuttum'),
('tr', 'auth.forgot_password_title', 'Şifreni mi Unuttun?'),
('tr', 'auth.forgot_password_subtitle', 'E-posta adresini gir, şifre sıfırlama bağlantısı gönderelim.'),
('tr', 'auth.no_account', 'Hesabın yok mu? '),
('tr', 'auth.have_account', 'Zaten hesabın var mı? '),
('tr', 'auth.create_account', 'Hesap Oluştur'),
('tr', 'auth.register_subtitle', 'Yeni hesabını oluştur'),
('tr', 'auth.nickname', 'Rumuz'),
('tr', 'auth.nickname_helper', 'Harf, rakam ve alt çizgi kullanabilirsin'),
('tr', 'auth.gender', 'Cinsiyet'),
('tr', 'auth.country', 'Ülke'),
('tr', 'auth.city', 'İl'),
('tr', 'auth.district_optional', 'İlçe (Opsiyonel)'),
('tr', 'auth.back_to_login', 'Giriş Sayfasına Dön'),
('tr', 'auth.email_sent', 'E-posta Gönderildi!'),
('tr', 'auth.reset_link_sent', 'Şifre sıfırlama bağlantısı {{email}} adresine gönderildi.'),
('tr', 'auth.check_email_click_link', 'E-posta kutunu kontrol et ve bağlantıya tıkla.'),
('tr', 'auth.resend', 'Tekrar Gönder'),
('tr', 'auth.login_with', '{{provider}} ile Giriş'),
('tr', 'auth.social_login_dev', '{{provider}} ile giriş özelliği şu anda geliştirme aşamasındadır.'),
('tr', 'auth.quick_login', 'Tek tıkla hızlı giriş'),
('tr', 'auth.account_link_support', 'Hesap bağlama desteği'),
('tr', 'auth.register_with_email', 'E-posta ile Kayıt Ol'),

-- =============================================
-- VALIDATION (Doğrulama Mesajları)
-- =============================================
('tr', 'validation.email_required', 'E-posta gerekli'),
('tr', 'validation.email_invalid', 'Geçerli e-posta adresi girin'),
('tr', 'validation.password_required', 'Şifre gerekli'),
('tr', 'validation.password_min_length', 'Şifre en az 6 karakter olmalı'),
('tr', 'validation.password_confirm_required', 'Şifre tekrarı gerekli'),
('tr', 'validation.passwords_not_match', 'Şifreler eşleşmiyor'),
('tr', 'validation.nickname_required', 'Rumuz gerekli'),
('tr', 'validation.nickname_format', 'Sadece harf, rakam ve alt çizgi'),
('tr', 'validation.min_chars', 'En az {{count}} karakter olmalı'),
('tr', 'validation.location_required', 'Lütfen lokasyon seçin'),
('tr', 'validation.gender_required', 'Lütfen cinsiyet seçin'),
('tr', 'validation.country_required', 'Ülke seçin'),
('tr', 'validation.city_required', 'İl seçin'),

-- =============================================
-- COMMON (Ortak Metinler)
-- =============================================
('tr', 'common.ok', 'Tamam'),
('tr', 'common.cancel', 'İptal'),
('tr', 'common.close', 'Kapat'),
('tr', 'common.send', 'Gönder'),
('tr', 'common.save', 'Kaydet'),
('tr', 'common.delete', 'Sil'),
('tr', 'common.edit', 'Düzenle'),
('tr', 'common.search', 'Ara'),
('tr', 'common.or', 'veya'),
('tr', 'common.info', 'Bilgi'),
('tr', 'common.all', 'Tümü'),
('tr', 'common.male', 'Erkek'),
('tr', 'common.female', 'Kadın'),
('tr', 'common.turkish', 'Türkçe'),
('tr', 'common.english', 'İngilizce'),
('tr', 'common.credit', 'Kredi'),
('tr', 'common.credits', 'Kredi'),
('tr', 'common.popular', 'Popüler'),
('tr', 'common.best_value', 'En İyi Değer'),
('tr', 'common.mark_all_read', 'Tümünü Oku'),
('tr', 'common.insufficient_credit', 'Yetersiz Kredi'),
('tr', 'common.buy_credit', 'Kredi Al'),

-- =============================================
-- HOME (Ana Sayfa)
-- =============================================
('tr', 'home.new_members', 'Yeni Üyeler'),
('tr', 'home.nearby', 'Yakındakiler'),
('tr', 'home.online', 'Online'),
('tr', 'home.favorites', 'Favoriler'),
('tr', 'home.earn_credits', 'Kredi Kazan'),
('tr', 'home.notifications', 'Bildirimler'),
('tr', 'home.all_notifications_read', 'Tüm bildirimler okundu'),
('tr', 'home.new_like', 'Yeni Beğeni'),
('tr', 'home.someone_liked_profile', 'Birisi profilinizi beğendi'),
('tr', 'home.new_message', 'Yeni Mesaj'),
('tr', 'home.you_have_message', 'Size bir mesaj geldi'),
('tr', 'home.gift_received', 'Hediye Aldınız'),
('tr', 'home.someone_sent_gift', 'Birisi size hediye gönderdi'),
('tr', 'home.filters', 'Filtreler'),
('tr', 'home.no_users_found', 'Kullanıcı bulunamadı'),
('tr', 'home.no_results', 'Sonuç bulunamadı'),
('tr', 'home.search_by_nickname', 'Rumuz ile ara...'),
('tr', 'home.story_coming_soon', 'Story özelliği yakında eklenecek'),
('tr', 'home.match_coming_soon', 'Eşleşme özelliği yakında eklenecek'),
('tr', 'home.credit_store', 'Kredi Mağazası'),
('tr', 'home.watch_ad', 'Reklam İzle'),
('tr', 'home.earn_per_ad', 'Her reklam için 5 kredi kazan!'),
('tr', 'home.ad_system_preparing', 'Reklam sistemi hazırlanıyor...'),
('tr', 'home.watch_ad_credits', 'Reklam İzle (+5 Kredi)'),
('tr', 'home.credit_purchase_started', '{{credits}} kredi satın alma işlemi başlatıldı'),
('tr', 'home.my_profile', 'Profilim'),
('tr', 'home.help', 'Yardım'),
('tr', 'home.faq', 'Sıkça Sorulan Sorular'),
('tr', 'home.contact_us', 'Bize Ulaşın'),
('tr', 'home.report_bug', 'Hata Bildir'),
('tr', 'home.story', 'Story'),
('tr', 'home.match', 'Eşleş'),
('tr', 'home.messages', 'Mesajlar'),
('tr', 'home.calls', 'Aramalar'),
('tr', 'home.market', 'Market'),

-- =============================================
-- SETTINGS (Ayarlar)
-- =============================================
('tr', 'settings.title', 'Ayarlar'),
('tr', 'settings.language', 'Dil'),
('tr', 'settings.language_info', 'Dil ayarları güncellendi'),
('tr', 'settings.notifications', 'Bildirimler'),
('tr', 'settings.notifications_on', 'Bildirimler açık'),
('tr', 'settings.notifications_off', 'Bildirimler kapalı'),
('tr', 'settings.theme', 'Tema'),
('tr', 'settings.dark', 'Koyu'),
('tr', 'settings.light', 'Açık'),
('tr', 'settings.privacy_policy', 'Gizlilik Politikası'),
('tr', 'settings.terms', 'Kullanım Koşulları'),
('tr', 'settings.version', 'Uygulama Versiyonu'),

-- =============================================
-- PROFILE (Profil)
-- =============================================
('tr', 'profile.not_found', 'Profil bulunamadı'),
('tr', 'profile.added_to_favorites', 'Favorilere eklendi'),
('tr', 'profile.removed_from_favorites', 'Favorilerden çıkarıldı'),
('tr', 'profile.report', 'Şikayet Et'),
('tr', 'profile.block', 'Engelle'),
('tr', 'profile.block_user', 'Kullanıcıyı Engelle'),
('tr', 'profile.select_reason', 'Şikayet nedeninizi seçin:'),
('tr', 'profile.report_received', 'Şikayetiniz alındı. Teşekkürler.'),
('tr', 'profile.no_video_call', 'Bu kullanıcının görüntülü arama özelliği yok'),
('tr', 'profile.no_audio_call', 'Bu kullanıcının sesli arama özelliği yok'),
('tr', 'profile.about', 'Hakkında'),
('tr', 'profile.interesting_story', 'İlginç Hikaye'),
('tr', 'profile.photos', 'Fotoğraflar'),
('tr', 'profile.message', 'Mesaj'),
('tr', 'profile.video_call', 'Görüntülü'),
('tr', 'profile.audio_call', 'Sesli'),
('tr', 'profile.gift', 'Hediye'),
('tr', 'profile.send_gift', 'Hediye Gönder'),
('tr', 'profile.read_more', 'Devamını Oku'),

-- =============================================
-- CHAT (Sohbet)
-- =============================================
('tr', 'chat.conversations', 'Sohbetler'),
('tr', 'chat.no_conversations', 'Henüz sohbet yok'),
('tr', 'chat.start_conversation', 'Sohbet başlatmak için bir kullanıcı profili ziyaret edin'),
('tr', 'chat.type_message', 'Mesajınızı yazın...'),
('tr', 'chat.send_message', 'Mesaj Gönder'),
('tr', 'chat.message_sent', 'Mesaj gönderildi'),
('tr', 'chat.online', 'Çevrimiçi'),
('tr', 'chat.offline', 'Çevrimdışı'),
('tr', 'chat.last_seen', 'Son görülme'),

-- =============================================
-- CALLS (Aramalar)
-- =============================================
('tr', 'calls.history', 'Arama Geçmişi'),
('tr', 'calls.no_calls', 'Arama geçmişi yok'),
('tr', 'calls.video_call', 'Görüntülü Arama'),
('tr', 'calls.audio_call', 'Sesli Arama'),
('tr', 'calls.incoming', 'Gelen'),
('tr', 'calls.outgoing', 'Giden'),
('tr', 'calls.missed', 'Cevapsız'),
('tr', 'calls.duration', 'Süre'),
('tr', 'calls.calling', 'Aranıyor...'),
('tr', 'calls.call_cancelled', 'Arama iptal edildi'),
('tr', 'calls.call_ended', 'Arama sonlandı'),
('tr', 'calls.insufficient_credit_call', '{{type}} arama için {{cost}} kredi gerekli'),

('tr', 'chat.no_messages', 'Henüz mesajınız yok'),
('tr', 'chat.start_conversation_hint', 'Bir profil ziyaret ederek\nmesajlaşmaya başlayabilirsiniz'),
('tr', 'chat.search_profiles', 'Profil Ara'),
('tr', 'chat.new_conversation', 'Yeni sohbet'),
('tr', 'chat.receiver_not_found', 'Alıcı bulunamadı'),
('tr', 'chat.message_send_failed', 'Mesaj gönderilemedi'),
('tr', 'chat.message_costs', 'Mesaj Ücretleri'),
('tr', 'chat.text_message', 'Metin mesaj'),
('tr', 'chat.photo', 'Fotoğraf'),
('tr', 'chat.voice_message', 'Sesli mesaj'),
('tr', 'chat.send_media', 'Medya Gönder'),
('tr', 'chat.take_photo', 'Fotoğraf Çek'),
('tr', 'chat.from_gallery', 'Galeriden Seç'),
('tr', 'chat.recording', 'Kaydediliyor...'),
('tr', 'chat.recording_failed', 'Ses kaydı başlatılamadı'),
('tr', 'chat.microphone_permission_required', 'Mikrofon izni gerekli'),
('tr', 'chat.start_chatting', 'Sohbete başlayın!'),
('tr', 'chat.send_first_message', 'İlk mesajınızı gönderin'),
('tr', 'chat.type_message_cost', 'Mesaj yazın... (1 kredi)'),
('tr', 'chat.view_profile', 'Profili Görüntüle'),
('tr', 'chat.delete_conversation', 'Sohbeti Sil'),
('tr', 'chat.delete_confirmation', 'Bu sohbet ve tüm mesajlar kalıcı olarak silinecek. Bu işlem geri alınamaz.'),
('tr', 'chat.conversation_deleted', 'Sohbet silindi'),
('tr', 'chat.delete_failed', 'Sohbet silinemedi'),
('tr', 'chat.video', 'Video'),

-- =============================================
-- CALLS (Aramalar) - Extended
-- =============================================
('tr', 'calls.call_failed', 'Arama başlatılamadı'),
('tr', 'calls.connecting', 'Bağlanıyor...'),
('tr', 'calls.end', 'Bitir'),
('tr', 'calls.speaker', 'Hoparlör'),
('tr', 'calls.earphone', 'Kulaklık'),
('tr', 'calls.mute', 'Sessize Al'),
('tr', 'calls.unmute', 'Aç'),
('tr', 'calls.no_calls', 'Henüz arama yok'),
('tr', 'calls.audio', 'Sesli'),

-- =============================================
-- COMMON (Ortak) - Extended
-- =============================================
('tr', 'common.user', 'Kullanıcı'),
('tr', 'common.total', 'Toplam'),
('tr', 'common.free', 'Ücretsiz'),

-- =============================================
-- APP (Uygulama)
-- =============================================
('tr', 'app.tagline', 'Aşkı Bul'),

-- =============================================
-- EDIT PROFILE (Profil Düzenleme)
-- =============================================
('tr', 'edit_profile.title', 'Profili Düzenle'),
('tr', 'edit_profile.select_photo', 'Fotoğraf Seç'),
('tr', 'edit_profile.camera', 'Kamera'),
('tr', 'edit_profile.take_new_photo', 'Yeni fotoğraf çek'),
('tr', 'edit_profile.gallery', 'Galeri'),
('tr', 'edit_profile.select_from_gallery', 'Galeriden seç'),
('tr', 'edit_profile.photo_uploaded', 'Fotoğraf yüklendi!'),
('tr', 'edit_profile.photo_uploaded_pending', 'Fotoğraf yüklendi. Admin onayı bekleniyor.'),
('tr', 'edit_profile.photo_admin_approval_note', 'Yeni fotoğraflar admin onayından sonra görünür olur.'),
('tr', 'edit_profile.change_photo', 'Fotoğrafı Değiştir'),
('tr', 'edit_profile.current_credits', 'Mevcut Krediniz'),
('tr', 'edit_profile.nickname_readonly', 'Rumuz değiştirilemez'),
('tr', 'edit_profile.update_biography', 'Biyografi Güncelle'),
('tr', 'edit_profile.biography_not_changed', 'Biyografi değişmedi'),
('tr', 'edit_profile.biography_updated', 'Biyografi güncellendi'),
('tr', 'edit_profile.bio_hint', 'Kendinizi tanıtın...'),
('tr', 'edit_profile.bio_cost', '10 Kredi'),
('tr', 'edit_profile.save_bio', 'Biyografi Kaydet'),
('tr', 'edit_profile.update_story', 'Hikaye Güncelle'),
('tr', 'edit_profile.story_not_changed', 'Hikaye değişmedi'),
('tr', 'edit_profile.story_updated', 'Hikaye güncellendi'),
('tr', 'edit_profile.story_hint', 'İlginç bir hikayenizi paylaşın...'),
('tr', 'edit_profile.story_cost', '15 Kredi'),
('tr', 'edit_profile.save_story', 'Hikaye Kaydet'),

-- =============================================
-- PROFILE (Profil) - Extended
-- =============================================
('tr', 'profile.read_story', 'Hikayeyi Oku'),
('tr', 'profile.read_more_credits', 'Devamını Oku (5 Kredi)'),

-- =============================================
-- MARKET (Market)
-- =============================================
('tr', 'market.title', 'Market'),
('tr', 'market.buy_credits', 'Kredi Satın Al'),
('tr', 'market.earn_credits', 'Kredi Kazan'),
('tr', 'market.no_packages', 'Mevcut paket bulunamadı'),
('tr', 'market.popular', 'Popüler'),
('tr', 'market.bonus', 'Bonus'),
('tr', 'market.discount', 'İndirim'),
('tr', 'market.buy', 'Satın Al'),
('tr', 'market.watch_ad_earn', 'Reklam İzle, Kredi Kazan'),
('tr', 'market.remaining_today', 'Bugün Kalan'),
('tr', 'market.watch_now', 'Şimdi İzle'),
('tr', 'market.limit_reached', 'Günlük Limit Doldu'),
('tr', 'market.how_it_works', 'Nasıl Çalışır?'),
('tr', 'market.ad_description', 'Kısa bir reklam izleyerek kredi kazanabilirsiniz.'),
('tr', 'market.daily_reset', 'Günlük Sıfırlama'),
('tr', 'market.reset_description', 'Reklam hakkınız her gün gece yarısı sıfırlanır.'),

-- =============================================
-- CREDIT (Kredi Dialog)
-- =============================================
('tr', 'credit.insufficient', 'Yetersiz Kredi'),
('tr', 'credit.required_for', 'için gerekli'),
('tr', 'credit.required', 'Gerekli'),
('tr', 'credit.current', 'Mevcut'),
('tr', 'credit.deficit', 'Eksik'),
('tr', 'credit.watch_ad', 'Reklam İzle'),
('tr', 'credit.buy_credits', 'Kredi Satın Al'),
('tr', 'credit.still_need', 'Hâlâ ihtiyacınız var:'),
('tr', 'credit.ads_needed', 'reklam gerekli'),
('tr', 'credit.daily_limit_reached', 'Günlük reklam limitine ulaştınız'),

-- =============================================
-- TIME (Zaman)
-- =============================================
('tr', 'time.minutes_ago', '{{count}} dk önce'),
('tr', 'time.hour_ago', '{{count}} saat önce'),
('tr', 'time.hours_ago', '{{count}} saat önce'),
('tr', 'time.today', 'Bugün'),
('tr', 'time.yesterday', 'Dün'),
('tr', 'time.just_now', 'Az önce'),

-- =============================================
-- SNACKBAR MESSAGES (Bildirim Mesajları)
-- =============================================
('tr', 'snackbar.video_call_credit_required', 'Görüntülü arama için {{cost}} kredi gerekli'),
('tr', 'snackbar.audio_call_credit_required', 'Sesli arama için {{cost}} kredi gerekli'),
('tr', 'snackbar.call_connected', '{{cost}} kredi harcandı. Arama bağlandı!'),
('tr', 'snackbar.story_credit_required', 'Hikayeyi okumak için {{cost}} kredi gerekli'),
('tr', 'snackbar.photo_credit_required', 'Fotoğrafı açmak için {{cost}} kredi gerekli'),
('tr', 'snackbar.bio_credit_required', 'Biyografi güncellemek için {{cost}} kredi gerekli'),
('tr', 'snackbar.story_update_credit_required', 'Hikaye güncellemek için {{cost}} kredi gerekli'),
('tr', 'snackbar.photo_upload_credit_required', 'Fotoğraf yüklemek için {{cost}} kredi gerekli'),
('tr', 'snackbar.gift_sent', '{{gift}} gönderildi! ({{cost}} kredi)'),
('tr', 'snackbar.credit_purchase_started', '{{credits}} kredi satın alma işlemi başlatıldı'),

-- =============================================
-- DIALOGS (Dialog Metinleri)
-- =============================================
('tr', 'dialog.call_title', '{{type}} Arama'),
('tr', 'dialog.call_message', '{{type}} arama için {{cost}} kredi gerekli.\nMevcut krediniz: {{balance}}'),
('tr', 'dialog.call_button', 'Ara ({{cost}} Kredi)'),
('tr', 'dialog.credits_spent', '{{cost}} kredi harcanacak'),
('tr', 'dialog.bio_update_confirm', 'Biyografinizi güncellemek {{cost}} kredi harcar.\n\nDevam etmek istiyor musunuz?'),
('tr', 'dialog.story_update_confirm', 'Hikayenizi güncellemek {{cost}} kredi harcar.\n\nDevam etmek istiyor musunuz?'),
('tr', 'dialog.story_read_confirm', 'Hikayenin tamamını okumak için {{cost}} kredi harcanacak.'),
('tr', 'dialog.gift_confirm', '{{nickname}} adlı kullanıcıya {{gift}} göndermek istediğinize emin misiniz?'),
('tr', 'dialog.block_confirm', 'Engellediğiniz kullanıcılar size mesaj gönderemez ve profilinizi göremez.'),
('tr', 'dialog.update_button', 'Güncelle ({{cost}} Kredi)'),
('tr', 'dialog.photo_upload_confirm', 'Fotoğraf yüklemek {{cost}} kredi harcar.\n\nDevam etmek istiyor musunuz?'),
('tr', 'dialog.read_button', 'Oku ({{cost}} Kredi)'),

-- =============================================
-- CREDIT INFO (Kredi Bilgileri)
-- =============================================
('tr', 'credit.cost_info', '{{cost}} Kredi'),
('tr', 'credit.balance', '{{balance}} Kredi'),
('tr', 'credit.spent', '{{cost}} kredi harcandı'),

-- =============================================
-- TRANSACTION ACTIONS (İşlem Açıklamaları)
-- =============================================
('tr', 'transaction.message_sent', 'Mesaj gönderildi'),
('tr', 'transaction.video_call', 'Görüntülü arama'),
('tr', 'transaction.audio_call', 'Sesli arama'),
('tr', 'transaction.credits_purchased', 'Kredi satın alındı'),
('tr', 'transaction.ad_watched', 'Reklam izlendi'),
('tr', 'transaction.photo_viewed', 'Fotoğraf görüntülendi'),
('tr', 'transaction.story_read', 'Hikaye okundu'),

-- =============================================
-- ERROR MESSAGES (Hata Mesajları)
-- =============================================
('tr', 'error.insufficient_credit', 'Yetersiz kredi'),
('tr', 'error.language_not_found', 'Dil bulunamadı'),
('tr', 'error.story_not_found', 'Hikaye bulunamadı'),
('tr', 'error.page_not_found', 'Sayfa bulunamadı'),
('tr', 'error.ad_failed', 'Reklam yüklenemedi'),
('tr', 'error.purchase_failed', 'Satın alma başarısız'),
('tr', 'error.update_failed', 'Güncelleme başarısız'),
('tr', 'error.connection_error', 'Bağlantı hatası'),

-- =============================================
-- GIFT (Hediye Sistemi)
-- =============================================
('tr', 'gift.send_gift', 'Hediye Gönder'),
('tr', 'gift.all', 'Tümü'),
('tr', 'gift.no_gifts', 'Hediye bulunamadı'),
('tr', 'gift.send', 'Gönder'),
('tr', 'gift.gift', 'Hediye'),
('tr', 'gift.sent_success', 'Hediye başarıyla gönderildi!'),

-- =============================================
-- PROFILE (Profil Ekranı)
-- =============================================
('tr', 'profile.no_video_call', 'Bu kullanıcının görüntülü arama dosyası yok'),
('tr', 'profile.no_audio_call', 'Bu kullanıcının sesli arama dosyası yok'),
('tr', 'profile.already_video_called', 'Bu kişiyi daha önce görüntülü aradınız'),
('tr', 'profile.already_audio_called', 'Bu kişiyi daha önce sesli aradınız'),
('tr', 'profile.read_full_story', 'Hikayenin tamamını oku'),
('tr', 'profile.story_chars_remaining', '{{chars}} karakter kaldı'),

-- =============================================
-- SWIPE / MATCH (Eşleşme Sistemi)
-- =============================================
('tr', 'match.its_a_match', 'Eşleşme! 🎉'),
('tr', 'match.swipe_recorded', 'Swipe kaydedildi'),
('tr', 'match.already_swiped', 'Bu kullanıcıya zaten swipe yaptınız'),
('tr', 'match.cant_swipe_self', 'Kendinize swipe yapamazsınız'),
('tr', 'match.insufficient_credits', 'Yetersiz kredi. Bu işlem için {{cost}} kredi gerekli.'),
('tr', 'match.free_swipes_remaining', 'Kalan ücretsiz swipe: {{count}}'),
('tr', 'match.no_more_free_swipes', 'Ücretsiz swipe hakkınız bitti'),
('tr', 'match.discover_empty', 'Gösterilecek kullanıcı kalmadı'),
('tr', 'match.unmatched', 'Eşleşme kaldırıldı'),
('tr', 'match.likes_you', 'Sizi beğendi'),
('tr', 'match.super_liked_you', 'Size süper beğeni gönderdi'),
('tr', 'match.you_matched', 'Eşleştiniz!'),

-- =============================================
-- REKLAM ÖDÜL (Ad Rewards)
-- =============================================
('tr', 'ad.watch_to_earn', 'Reklam izle, kredi kazan!'),
('tr', 'ad.reward_earned', 'Tebrikler! {{credits}} kredi kazandınız!'),
('tr', 'ad.daily_limit_reached', 'Günlük reklam limitine ulaştınız. Yarın tekrar deneyin.'),
('tr', 'ad.please_wait', 'Lütfen {{seconds}} saniye bekleyin.'),
('tr', 'ad.remaining_today', 'Bugün izleyebileceğiniz: {{count}} reklam'),
('tr', 'ad.total_earned', 'Toplam kazanılan: {{credits}} kredi'),

-- =============================================
-- STORY (Müşteri Story)
-- =============================================
('tr', 'story.upload', 'Story Yükle'),
('tr', 'story.pending_approval', 'Story admin onayına gönderildi'),
('tr', 'story.approved', 'Onaylandı'),
('tr', 'story.rejected', 'Reddedildi'),
('tr', 'story.max_pending', 'En fazla 3 story onay bekleyebilir'),
('tr', 'story.upload_cost', 'Story yüklemek {{cost}} kredi'),
('tr', 'story.expires_in', '{{hours}} saat içinde sona erecek'),
('tr', 'story.no_stories', 'Henüz story yok'),
('tr', 'story.my_stories', 'Storylerim'),
('tr', 'story.deleted', 'Story silindi'),

-- =============================================
-- SOSYAL GİRİŞ (Social Auth)
-- =============================================
('tr', 'auth.continue_with_google', 'Google ile devam et'),
('tr', 'auth.continue_with_apple', 'Apple ile devam et'),
('tr', 'auth.social_login_failed', 'Giriş başarısız. Lütfen tekrar deneyin.'),
('tr', 'auth.profile_required', 'Kayıt için profil bilgileri gerekli'),
('tr', 'auth.welcome_new_user', 'Hoş geldiniz!'),

-- =============================================
-- FİLTRE (Filter)
-- =============================================
('tr', 'filter.title', 'Filtreler'),
('tr', 'filter.gender', 'Cinsiyet'),
('tr', 'filter.age_range', 'Yaş Aralığı'),
('tr', 'filter.country', 'Ülke'),
('tr', 'filter.apply', 'Filtreleri Uygula'),
('tr', 'filter.clear', 'Temizle'),
('tr', 'filter.all', 'Tümü'),

-- =============================================
-- BOŞ DURUMLAR (Empty States)
-- =============================================
('tr', 'empty.no_notifications', 'Henüz bildiriminiz yok'),
('tr', 'empty.no_stories', 'Henüz story yüklemediniz'),
('tr', 'empty.no_biography', 'Henüz biyografi eklenmemiş.'),
('tr', 'empty.no_photos', 'Henüz fotoğraf yok'),
('tr', 'empty.no_matches', 'Henüz eşleşmeniz yok'),
('tr', 'empty.no_likes', 'Henüz sizi beğenen yok'),
('tr', 'empty.no_calls', 'Henüz arama yapmadınız'),
('tr', 'empty.no_gifts', 'Henüz hediye yok'),

-- =============================================
-- ÜLKELER (Countries)
-- =============================================
('tr', 'country.turkey', '🇹🇷 Türkiye'),
('tr', 'country.germany', '🇩🇪 Almanya'),
('tr', 'country.netherlands', '🇳🇱 Hollanda'),
('tr', 'country.france', '🇫🇷 Fransa'),
('tr', 'country.uk', '🇬🇧 İngiltere'),

-- =============================================
-- ÖNE ÇIKAN (Highlighted)
-- =============================================
('tr', 'home.highlighted', 'ÖNE ÇIKAN'),
('tr', 'home.story_hint', 'İlginç bir story yükleyin')


-- =============================================
-- PASSWORD RESET
-- =============================================
('tr', 'auth.reset_password_title', 'Şifre Sıfırla'),
('tr', 'auth.reset_password_subtitle', 'Lütfen yeni şifrenizi belirleyin.'),
('tr', 'auth.reset_password_btn', 'Şifreyi Güncelle'),
('tr', 'auth.reset_password_success', 'Şifreniz başarıyla değiştirildi!'),
('tr', 'validation.password_required', 'Şifre gerekli'),
('tr', 'validation.password_min_length', 'En az 6 karakter olmalı'),
('tr', 'validation.passwords_match', 'Şifreler eşleşmiyor'),

ON DUPLICATE KEY UPDATE translation_value = VALUES(translation_value);

