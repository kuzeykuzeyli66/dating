-- =============================================
-- Users tablosuna age sütunu ekleme
-- =============================================

-- Age sütunu ekle (yaş hesaplaması için)
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS age INT UNSIGNED NULL COMMENT 'Kullanıcı yaşı';

-- District sütunu ekle (ilçe adı - text olarak)
ALTER TABLE users 
    ADD COLUMN IF NOT EXISTS district VARCHAR(100) NULL COMMENT 'İlçe adı';

-- user_profiles'a birth_date ekle (opsiyonel)
ALTER TABLE user_profiles 
    ADD COLUMN IF NOT EXISTS birth_date DATE NULL COMMENT 'Doğum tarihi';

-- Index ekle
CREATE INDEX IF NOT EXISTS idx_users_age ON users(age);
