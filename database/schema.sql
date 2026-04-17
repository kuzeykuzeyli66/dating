-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Anamakine: localhost:3306
-- Üretim Zamanı: 22 Ara 2025, 13:01:44
-- Sunucu sürümü: 11.4.9-MariaDB
-- PHP Sürümü: 8.4.16

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Veritabanı: `kuzeyazi_dating`
--

DELIMITER $$
--
-- İşlevler
--
CREATE DEFINER=`cpses_ku7k1pfivv`@`localhost` FUNCTION `haversine_distance` (`lat1` DECIMAL(10,8), `lng1` DECIMAL(11,8), `lat2` DECIMAL(10,8), `lng2` DECIMAL(11,8)) RETURNS DECIMAL(10,2) DETERMINISTIC BEGIN
    DECLARE R DECIMAL(10, 2) DEFAULT 6371; -- Dünya yarıçapı (km)
    DECLARE dLat DECIMAL(20, 10);
    DECLARE dLng DECIMAL(20, 10);
    DECLARE a DECIMAL(20, 10);
    DECLARE c DECIMAL(20, 10);
    DECLARE d DECIMAL(10, 2);
    
    SET dLat = RADIANS(lat2 - lat1);
    SET dLng = RADIANS(lng2 - lng1);
    
    SET a = SIN(dLat / 2) * SIN(dLat / 2) + 
            COS(RADIANS(lat1)) * COS(RADIANS(lat2)) * 
            SIN(dLng / 2) * SIN(dLng / 2);
    
    SET c = 2 * ATAN2(SQRT(a), SQRT(1 - a));
    SET d = R * c;
    
    RETURN d;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `activity_logs`
--

CREATE TABLE `activity_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `activity_logs`
--

INSERT INTO `activity_logs` (`id`, `user_id`, `action`, `description`, `ip_address`, `user_agent`, `created_at`) VALUES
(1, 6, 'register', 'User registered via email', '88.242.134.42', 'Dart/3.9 (dart:io)', '2025-12-22 09:44:18');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `admin_credit_stats`
--

CREATE TABLE `admin_credit_stats` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL COMMENT 'İşlemi yapan admin',
  `customer_id` int(10) UNSIGNED NOT NULL COMMENT 'Kredi harcayan müşteri',
  `bot_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Bot hesap (varsa)',
  `action_type` enum('message_text','message_photo','message_video','message_audio','call_video','call_audio','gift','story_read','photo_view','swipe_like','swipe_super_like','other') NOT NULL,
  `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Harcanan kredi',
  `description` varchar(255) DEFAULT NULL COMMENT 'Açıklama',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin başına kredi harcatma takibi';

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `admin_notes`
--

CREATE TABLE `admin_notes` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `note` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `admin_online_status`
--

CREATE TABLE `admin_online_status` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL COMMENT 'Admin ID',
  `is_accepting_messages` tinyint(1) DEFAULT 0 COMMENT 'Mesaj alıyor mu',
  `last_activity_at` timestamp NULL DEFAULT NULL COMMENT 'Son aktivite',
  `current_conversation_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Şu an üzerinde çalıştığı sohbet',
  `messages_handled_today` int(10) UNSIGNED DEFAULT 0 COMMENT 'Bugün işlenen mesaj sayısı',
  `session_started_at` timestamp NULL DEFAULT NULL COMMENT 'Oturum başlangıcı',
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `admin_online_status`
--

INSERT INTO `admin_online_status` (`id`, `admin_id`, `is_accepting_messages`, `last_activity_at`, `current_conversation_id`, `messages_handled_today`, `session_started_at`, `updated_at`) VALUES
(1, 1, 0, '2025-12-21 18:28:34', NULL, 0, NULL, '2025-12-21 18:28:34'),
(2, 2, 0, NULL, NULL, 0, NULL, '2025-12-21 18:30:56');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `admin_performance`
--

CREATE TABLE `admin_performance` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL,
  `credits_earned` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `messages_sent` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `likes_sent` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `admin_withdrawal_limits`
--

CREATE TABLE `admin_withdrawal_limits` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL COMMENT 'Admin ID',
  `min_credits_to_withdraw` int(10) UNSIGNED DEFAULT 1000 COMMENT 'Minimum çekim limiti (kredi)',
  `current_earned_credits` int(10) UNSIGNED DEFAULT 0 COMMENT 'Şu anki kazanılmış kredi',
  `total_withdrawn_credits` int(10) UNSIGNED DEFAULT 0 COMMENT 'Toplam çekilen kredi',
  `iban` varchar(34) DEFAULT NULL COMMENT 'IBAN numarası',
  `crypto_address` varchar(100) DEFAULT NULL COMMENT 'Kripto cüzdan adresi',
  `crypto_network` varchar(20) DEFAULT NULL COMMENT 'Kripto ağı (TRC20, ERC20, vs)',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `admin_withdrawal_limits`
--

INSERT INTO `admin_withdrawal_limits` (`id`, `admin_id`, `min_credits_to_withdraw`, `current_earned_credits`, `total_withdrawn_credits`, `iban`, `crypto_address`, `crypto_network`, `created_at`, `updated_at`) VALUES
(1, 2, 1000, 0, 0, 'TR120006248121314553277185', NULL, NULL, '2025-12-21 18:30:45', '2025-12-22 08:02:51');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `ad_views`
--

CREATE TABLE `ad_views` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `ad_type` enum('rewarded','interstitial','banner') DEFAULT 'rewarded',
  `credits_earned` int(10) UNSIGNED DEFAULT 0 COMMENT 'Kazanılan kredi',
  `ad_network` varchar(50) DEFAULT 'admob' COMMENT 'Reklam ağı',
  `view_date` date NOT NULL COMMENT 'İzleme günü (limit kontrolü için)',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_call_blocks`
--

CREATE TABLE `bot_call_blocks` (
  `id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL COMMENT 'Bot ID',
  `customer_id` int(10) UNSIGNED NOT NULL COMMENT 'Müşteri ID',
  `call_type` enum('video','audio') NOT NULL COMMENT 'Arama tipi',
  `first_call_at` timestamp NULL DEFAULT current_timestamp() COMMENT 'İlk arama zamanı',
  `is_blocked` tinyint(1) DEFAULT 1 COMMENT 'Engelli mi'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Müşterinin botu tekrar aramasını engeller';

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_call_history`
--

CREATE TABLE `bot_call_history` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `call_type` enum('video','audio') NOT NULL,
  `duration_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `start_cost` int(11) DEFAULT NULL COMMENT 'Arama başlatma maliyeti',
  `per_minute_cost` int(11) DEFAULT NULL COMMENT 'Dakika başı maliyet'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_media`
--

CREATE TABLE `bot_media` (
  `id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `media_type` enum('video','audio','video_message','audio_message','photo_message','story') NOT NULL,
  `file_path` varchar(255) NOT NULL,
  `play_count` int(10) UNSIGNED DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `bot_media`
--

INSERT INTO `bot_media` (`id`, `bot_id`, `media_type`, `file_path`, `play_count`, `created_at`) VALUES
(1, 1, 'story', 'bots/1/story/story_1766330492_147.png', 0, '2025-12-21 18:21:32'),
(3, 3, 'story', 'bots/3/story/story_1766334888_562.png', 0, '2025-12-21 19:34:48'),
(4, 3, 'story', 'bots/3/story/story_1766339368_778.mp4', 0, '2025-12-21 20:49:28'),
(5, 3, 'photo_message', 'bots/3/photo_message/photo_message_1766339396_874.png', 0, '2025-12-21 20:49:56'),
(6, 3, 'video_message', 'bots/3/video_message/video_message_1766339421_163.mp4', 0, '2025-12-21 20:50:21');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_media_views`
--

CREATE TABLE `bot_media_views` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `media_id` int(10) UNSIGNED NOT NULL,
  `view_type` enum('photo','video','audio','video_message','audio_message') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_sent_messages`
--

CREATE TABLE `bot_sent_messages` (
  `id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL COMMENT 'Bot ID',
  `customer_id` int(10) UNSIGNED NOT NULL COMMENT 'Müşteri ID',
  `media_id` int(10) UNSIGNED NOT NULL COMMENT 'Gönderilen medya ID',
  `message_type` enum('photo','video','audio') NOT NULL COMMENT 'Mesaj tipi',
  `sent_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Botun müşteriye gönderdiği medyalar (tekrar engeli)';

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `cities`
--

CREATE TABLE `cities` (
  `id` int(10) UNSIGNED NOT NULL,
  `country_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `name_en` varchar(100) DEFAULT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `latitude` decimal(10,8) NOT NULL DEFAULT 0.00000000,
  `longitude` decimal(11,8) NOT NULL DEFAULT 0.00000000,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `cities`
--

INSERT INTO `cities` (`id`, `country_id`, `name`, `name_en`, `name_ar`, `latitude`, `longitude`, `is_active`, `created_at`) VALUES
(1, 1, 'Adana', NULL, NULL, 37.00000000, 35.32130000, 1, '2025-12-21 12:18:08'),
(2, 1, 'Adıyaman', NULL, NULL, 37.76480000, 38.27860000, 1, '2025-12-21 12:18:08'),
(3, 1, 'Afyonkarahisar', NULL, NULL, 38.75070000, 30.55670000, 1, '2025-12-21 12:18:08'),
(4, 1, 'Ağrı', NULL, NULL, 39.71910000, 43.05030000, 1, '2025-12-21 12:18:08'),
(5, 1, 'Amasya', NULL, NULL, 40.64990000, 35.83530000, 1, '2025-12-21 12:18:08'),
(6, 1, 'Ankara', NULL, NULL, 39.93340000, 32.85970000, 1, '2025-12-21 12:18:08'),
(7, 1, 'Antalya', NULL, NULL, 36.89690000, 30.71330000, 1, '2025-12-21 12:18:08'),
(8, 1, 'Artvin', NULL, NULL, 41.18280000, 41.81830000, 1, '2025-12-21 12:18:08'),
(9, 1, 'Aydın', NULL, NULL, 37.85600000, 27.84160000, 1, '2025-12-21 12:18:08'),
(10, 1, 'Balıkesir', NULL, NULL, 39.64840000, 27.88260000, 1, '2025-12-21 12:18:08'),
(11, 1, 'Bilecik', NULL, NULL, 40.05670000, 30.06650000, 1, '2025-12-21 12:18:08'),
(12, 1, 'Bingöl', NULL, NULL, 38.88550000, 40.49660000, 1, '2025-12-21 12:18:08'),
(13, 1, 'Bitlis', NULL, NULL, 38.40060000, 42.10950000, 1, '2025-12-21 12:18:08'),
(14, 1, 'Bolu', NULL, NULL, 40.73920000, 31.60890000, 1, '2025-12-21 12:18:08'),
(15, 1, 'Burdur', NULL, NULL, 37.46130000, 30.06650000, 1, '2025-12-21 12:18:08'),
(16, 1, 'Bursa', NULL, NULL, 40.18850000, 29.06100000, 1, '2025-12-21 12:18:08'),
(17, 1, 'Çanakkale', NULL, NULL, 40.15530000, 26.41420000, 1, '2025-12-21 12:18:08'),
(18, 1, 'Çankırı', NULL, NULL, 40.60130000, 33.61340000, 1, '2025-12-21 12:18:08'),
(19, 1, 'Çorum', NULL, NULL, 40.55060000, 34.95560000, 1, '2025-12-21 12:18:08'),
(20, 1, 'Denizli', NULL, NULL, 37.77650000, 29.08640000, 1, '2025-12-21 12:18:08'),
(21, 1, 'Diyarbakır', NULL, NULL, 37.91440000, 40.23060000, 1, '2025-12-21 12:18:08'),
(22, 1, 'Edirne', NULL, NULL, 41.68180000, 26.56230000, 1, '2025-12-21 12:18:08'),
(23, 1, 'Elazığ', NULL, NULL, 38.68100000, 39.22640000, 1, '2025-12-21 12:18:08'),
(24, 1, 'Erzincan', NULL, NULL, 39.75000000, 39.50000000, 1, '2025-12-21 12:18:08'),
(25, 1, 'Erzurum', NULL, NULL, 39.90000000, 41.27000000, 1, '2025-12-21 12:18:08'),
(26, 1, 'Eskişehir', NULL, NULL, 39.77670000, 30.52060000, 1, '2025-12-21 12:18:08'),
(27, 1, 'Gaziantep', NULL, NULL, 37.06620000, 37.38330000, 1, '2025-12-21 12:18:08'),
(28, 1, 'Giresun', NULL, NULL, 40.91280000, 38.38950000, 1, '2025-12-21 12:18:08'),
(29, 1, 'Gümüşhane', NULL, NULL, 40.43860000, 39.50860000, 1, '2025-12-21 12:18:08'),
(30, 1, 'Hakkari', NULL, NULL, 37.58330000, 43.73330000, 1, '2025-12-21 12:18:08'),
(31, 1, 'Hatay', NULL, NULL, 36.20000000, 36.15000000, 1, '2025-12-21 12:18:08'),
(32, 1, 'Isparta', NULL, NULL, 37.76480000, 30.55660000, 1, '2025-12-21 12:18:08'),
(33, 1, 'Mersin', NULL, NULL, 36.80000000, 34.63330000, 1, '2025-12-21 12:18:08'),
(34, 1, 'İstanbul', NULL, NULL, 41.00820000, 28.97840000, 1, '2025-12-21 12:18:08'),
(35, 1, 'İzmir', NULL, NULL, 38.41890000, 27.12870000, 1, '2025-12-21 12:18:08'),
(36, 1, 'Kars', NULL, NULL, 40.61670000, 43.10000000, 1, '2025-12-21 12:18:08'),
(37, 1, 'Kastamonu', NULL, NULL, 41.38870000, 33.78270000, 1, '2025-12-21 12:18:08'),
(38, 1, 'Kayseri', NULL, NULL, 38.73120000, 35.47870000, 1, '2025-12-21 12:18:08'),
(39, 1, 'Kırklareli', NULL, NULL, 41.73330000, 27.21670000, 1, '2025-12-21 12:18:08'),
(40, 1, 'Kırşehir', NULL, NULL, 39.14250000, 34.17090000, 1, '2025-12-21 12:18:08'),
(41, 1, 'Kocaeli', NULL, NULL, 40.85330000, 29.88150000, 1, '2025-12-21 12:18:08'),
(42, 1, 'Konya', NULL, NULL, 37.86670000, 32.48330000, 1, '2025-12-21 12:18:08'),
(43, 1, 'Kütahya', NULL, NULL, 39.41670000, 29.98330000, 1, '2025-12-21 12:18:08'),
(44, 1, 'Malatya', NULL, NULL, 38.35520000, 38.30950000, 1, '2025-12-21 12:18:08'),
(45, 1, 'Manisa', NULL, NULL, 38.61910000, 27.42890000, 1, '2025-12-21 12:18:08'),
(46, 1, 'Kahramanmaraş', NULL, NULL, 37.58580000, 36.93710000, 1, '2025-12-21 12:18:08'),
(47, 1, 'Mardin', NULL, NULL, 37.32120000, 40.72450000, 1, '2025-12-21 12:18:08'),
(48, 1, 'Muğla', NULL, NULL, 37.21530000, 28.36360000, 1, '2025-12-21 12:18:08'),
(49, 1, 'Muş', NULL, NULL, 38.74320000, 41.50640000, 1, '2025-12-21 12:18:08'),
(50, 1, 'Nevşehir', NULL, NULL, 38.69390000, 34.68570000, 1, '2025-12-21 12:18:08'),
(51, 1, 'Niğde', NULL, NULL, 37.96670000, 34.68330000, 1, '2025-12-21 12:18:08'),
(52, 1, 'Ordu', NULL, NULL, 40.98390000, 37.87640000, 1, '2025-12-21 12:18:08'),
(53, 1, 'Rize', NULL, NULL, 41.02010000, 40.52340000, 1, '2025-12-21 12:18:08'),
(54, 1, 'Sakarya', NULL, NULL, 40.69400000, 30.43580000, 1, '2025-12-21 12:18:08'),
(55, 1, 'Samsun', NULL, NULL, 41.29280000, 36.33130000, 1, '2025-12-21 12:18:08'),
(56, 1, 'Siirt', NULL, NULL, 37.93330000, 41.95000000, 1, '2025-12-21 12:18:08'),
(57, 1, 'Sinop', NULL, NULL, 42.02310000, 35.15310000, 1, '2025-12-21 12:18:08'),
(58, 1, 'Sivas', NULL, NULL, 39.74770000, 37.01790000, 1, '2025-12-21 12:18:08'),
(59, 1, 'Tekirdağ', NULL, NULL, 41.11720000, 27.77610000, 1, '2025-12-21 12:18:08'),
(60, 1, 'Tokat', NULL, NULL, 40.31670000, 36.55000000, 1, '2025-12-21 12:18:08'),
(61, 1, 'Trabzon', NULL, NULL, 41.00270000, 39.71680000, 1, '2025-12-21 12:18:08'),
(62, 1, 'Tunceli', NULL, NULL, 39.10790000, 39.54010000, 1, '2025-12-21 12:18:08'),
(63, 1, 'Şanlıurfa', NULL, NULL, 37.15910000, 38.79690000, 1, '2025-12-21 12:18:08'),
(64, 1, 'Uşak', NULL, NULL, 38.68230000, 29.40820000, 1, '2025-12-21 12:18:08'),
(65, 1, 'Van', NULL, NULL, 38.48910000, 43.40890000, 1, '2025-12-21 12:18:08'),
(66, 1, 'Yozgat', NULL, NULL, 39.81810000, 34.81470000, 1, '2025-12-21 12:18:08'),
(67, 1, 'Zonguldak', NULL, NULL, 41.45640000, 31.79870000, 1, '2025-12-21 12:18:08'),
(68, 1, 'Aksaray', NULL, NULL, 38.36870000, 34.03700000, 1, '2025-12-21 12:18:08'),
(69, 1, 'Bayburt', NULL, NULL, 40.25520000, 40.22490000, 1, '2025-12-21 12:18:08'),
(70, 1, 'Karaman', NULL, NULL, 37.17590000, 33.22870000, 1, '2025-12-21 12:18:08'),
(71, 1, 'Kırıkkale', NULL, NULL, 39.84680000, 33.51530000, 1, '2025-12-21 12:18:08'),
(72, 1, 'Batman', NULL, NULL, 37.88120000, 41.13510000, 1, '2025-12-21 12:18:08'),
(73, 1, 'Şırnak', NULL, NULL, 37.51640000, 42.46110000, 1, '2025-12-21 12:18:08'),
(74, 1, 'Bartın', NULL, NULL, 41.63440000, 32.33750000, 1, '2025-12-21 12:18:08'),
(75, 1, 'Ardahan', NULL, NULL, 41.11050000, 42.70220000, 1, '2025-12-21 12:18:08'),
(76, 1, 'Iğdır', NULL, NULL, 39.92370000, 44.04500000, 1, '2025-12-21 12:18:08'),
(77, 1, 'Yalova', NULL, NULL, 40.65600000, 29.27560000, 1, '2025-12-21 12:18:08'),
(78, 1, 'Karabük', NULL, NULL, 41.20610000, 32.62040000, 1, '2025-12-21 12:18:08'),
(79, 1, 'Kilis', NULL, NULL, 36.71840000, 37.12120000, 1, '2025-12-21 12:18:08'),
(80, 1, 'Osmaniye', NULL, NULL, 37.07420000, 36.24630000, 1, '2025-12-21 12:18:08'),
(81, 1, 'Düzce', NULL, NULL, 40.84380000, 31.15650000, 1, '2025-12-21 12:18:08');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `conversations`
--

CREATE TABLE `conversations` (
  `id` int(10) UNSIGNED NOT NULL,
  `user1_id` int(10) UNSIGNED NOT NULL,
  `user2_id` int(10) UNSIGNED NOT NULL,
  `last_message_id` int(10) UNSIGNED DEFAULT NULL,
  `last_message_at` timestamp NULL DEFAULT NULL,
  `last_message_preview` varchar(160) DEFAULT NULL,
  `user1_unread_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `user2_unread_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `conversation_locks`
--

CREATE TABLE `conversation_locks` (
  `id` int(10) UNSIGNED NOT NULL,
  `conversation_id` int(10) UNSIGNED NOT NULL COMMENT 'Kilitli sohbet',
  `admin_id` int(10) UNSIGNED NOT NULL COMMENT 'Kilitleyen admin',
  `locked_at` timestamp NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL COMMENT 'Kilit süresi (5 dk)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Sohbet kilitleri (çift atama engeli)';

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `countries`
--

CREATE TABLE `countries` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `name_en` varchar(100) NOT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `code` varchar(3) NOT NULL COMMENT 'ISO 3166-1 alpha-3',
  `phone_code` varchar(10) DEFAULT NULL,
  `latitude` decimal(10,8) NOT NULL DEFAULT 0.00000000,
  `longitude` decimal(11,8) NOT NULL DEFAULT 0.00000000,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `countries`
--

INSERT INTO `countries` (`id`, `name`, `name_en`, `name_ar`, `code`, `phone_code`, `latitude`, `longitude`, `is_active`, `created_at`) VALUES
(1, 'Türkiye', 'Turkey', NULL, 'TUR', '+90', 39.00000000, 35.00000000, 1, '2025-12-21 10:18:53');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `credit_packages`
--

CREATE TABLE `credit_packages` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `name_en` varchar(100) DEFAULT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `credits` int(10) UNSIGNED NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `currency` varchar(3) NOT NULL DEFAULT 'TRY',
  `google_play_id` varchar(100) DEFAULT NULL,
  `app_store_id` varchar(100) DEFAULT NULL,
  `is_popular` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Öne çıkan paket',
  `discount_percent` int(10) UNSIGNED DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `android_sku` varchar(100) DEFAULT NULL COMMENT 'Google Play Store SKU',
  `ios_sku` varchar(100) DEFAULT NULL COMMENT 'Apple App Store SKU',
  `badge_text` varchar(50) DEFAULT NULL COMMENT 'Rozet metni (ör: En Popüler)',
  `badge_color` varchar(20) DEFAULT NULL COMMENT 'Rozet rengi (hex kod)',
  `min_purchase_count` int(11) DEFAULT 0 COMMENT 'Bu paketin gösterilmesi için minimum satın alma sayısı',
  `max_purchase_per_user` int(11) DEFAULT NULL COMMENT 'Kullanıcı başına maksimum satın alma (NULL = sınırsız)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `credit_packages`
--

INSERT INTO `credit_packages` (`id`, `name`, `name_en`, `name_ar`, `description`, `credits`, `price`, `currency`, `google_play_id`, `app_store_id`, `is_popular`, `discount_percent`, `is_active`, `sort_order`, `created_at`, `updated_at`, `android_sku`, `ios_sku`, `badge_text`, `badge_color`, `min_purchase_count`, `max_purchase_per_user`) VALUES
(1, 'Başlangıç', 'Starter', NULL, NULL, 52, 29.99, 'TRY', NULL, NULL, 1, 0, 1, 1, '2025-12-21 10:18:53', '2025-12-21 14:18:58', NULL, NULL, NULL, '#667eea', 0, NULL),
(2, 'Popüler', 'Popular', NULL, NULL, 150, 79.99, 'TRY', NULL, NULL, 1, 10, 1, 2, '2025-12-21 10:18:53', '2025-12-21 10:18:53', NULL, NULL, NULL, NULL, 0, NULL),
(3, 'Premium', 'Premium', NULL, NULL, 350, 149.99, 'TRY', NULL, NULL, 0, 15, 1, 3, '2025-12-21 10:18:53', '2025-12-21 10:18:53', NULL, NULL, NULL, NULL, 0, NULL),
(4, 'Mega', 'Mega', NULL, NULL, 750, 299.99, 'TRY', NULL, NULL, 0, 20, 1, 4, '2025-12-21 10:18:53', '2025-12-21 10:18:53', NULL, NULL, NULL, NULL, 0, NULL),
(5, 'Ultimate', 'Ultimate', NULL, NULL, 2000, 699.99, 'TRY', NULL, NULL, 0, 25, 1, 5, '2025-12-21 10:18:53', '2025-12-21 10:18:53', NULL, NULL, NULL, NULL, 0, NULL),
(6, 'Başlangıç', 'Starter', NULL, NULL, 50, 4.99, 'TRY', NULL, NULL, 0, 0, 1, 1, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_50', 'credits_50', NULL, NULL, 0, NULL),
(7, 'Ekonomik', 'Economy', NULL, NULL, 100, 8.99, 'TRY', NULL, NULL, 0, 10, 1, 2, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_100', 'credits_100', NULL, NULL, 0, NULL),
(8, 'Popüler', 'Popular', NULL, NULL, 250, 19.99, 'TRY', NULL, NULL, 1, 15, 1, 3, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_250', 'credits_250', 'En Popüler', '#FF6B6B', 0, NULL),
(9, 'Avantajlı', 'Value', NULL, NULL, 500, 34.99, 'TRY', NULL, NULL, 0, 20, 1, 4, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_500', 'credits_500', 'Avantajlı', '#4ECDC4', 0, NULL),
(10, 'Premium', 'Premium', NULL, NULL, 1000, 59.99, 'TRY', NULL, NULL, 0, 30, 1, 5, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_1000', 'credits_1000', 'En İyi Değer', '#FFD93D', 0, NULL),
(11, 'VIP', 'VIP', NULL, NULL, 2500, 129.99, 'TRY', NULL, NULL, 0, 40, 1, 6, '2025-12-21 10:22:07', '2025-12-21 10:22:07', 'credits_2500', 'credits_2500', 'VIP', '#9B59B6', 0, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `credit_prices`
--

CREATE TABLE `credit_prices` (
  `id` int(10) UNSIGNED NOT NULL,
  `action_key` varchar(50) NOT NULL,
  `credit_amount` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `description` varchar(255) DEFAULT NULL,
  `description_en` varchar(255) DEFAULT NULL,
  `description_ar` varchar(255) DEFAULT NULL,
  `is_per_minute` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Dakika başı mı?',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `credit_prices`
--

INSERT INTO `credit_prices` (`id`, `action_key`, `credit_amount`, `description`, `description_en`, `description_ar`, `is_per_minute`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'send_message', 1, 'Mesaj gönderme', 'Send message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(2, 'send_photo_message', 2, 'Fotoğraflı mesaj gönderme', 'Send photo message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(3, 'send_video_message', 3, 'Görüntülü mesaj gönderme', 'Send video message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(4, 'send_audio_message', 2, 'Sesli mesaj gönderme', 'Send audio message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(5, 'open_photo_message', 1, 'Fotoğraflı mesaj açma', 'Open photo message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(6, 'open_video_message', 2, 'Görüntülü mesaj açma', 'Open video message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(7, 'open_audio_message', 1, 'Sesli mesaj açma', 'Open audio message', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(8, 'video_call', 5, 'Görüntülü arama (dk başı)', 'Video call (per minute)', NULL, 1, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(9, 'audio_call', 3, 'Sesli arama (dk başı)', 'Audio call (per minute)', NULL, 1, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(10, 'add_photo', 2, 'Fotoğraf yükleme', 'Upload photo', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(11, 'add_biography', 3, 'Biyografi ekleme', 'Add biography', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(12, 'add_story_text', 3, 'İlginç hikaye ekleme', 'Add interesting story', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(13, 'view_biography', 1, 'Biyografi okuma', 'View biography', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(14, 'view_story_text', 2, 'İlginç hikaye okuma (350+ karakter)', 'View interesting story (350+ chars)', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(15, 'view_extra_photos', 1, 'Ekstra fotoğraf görme', 'View extra photos', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(16, 'add_story', 5, 'Story ekleme', 'Add story', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(17, 'view_story', 1, 'Story izleme', 'View story', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(18, 'like_profile', 1, 'Profil beğenme', 'Like profile', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(19, 'superlike_profile', 3, 'Süper beğeni', 'Super like profile', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(20, 'random_search', 1, 'Rastgele arama', 'Random search', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(21, 'swipe_match', 1, 'Kaydırarak eşleşme', 'Swipe match', NULL, 0, 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `credit_transactions`
--

CREATE TABLE `credit_transactions` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `amount` int(11) NOT NULL COMMENT 'Pozitif: kazanç, Negatif: harcama',
  `balance_after` int(10) UNSIGNED NOT NULL COMMENT 'İşlem sonrası bakiye',
  `type` enum('earn','spend','purchase','bonus','refund','admin_add','admin_remove') NOT NULL,
  `action` varchar(50) NOT NULL COMMENT 'send_message, view_photo, watch_ad vb.',
  `action_description` varchar(255) DEFAULT NULL,
  `reference_type` varchar(50) DEFAULT NULL COMMENT 'message, like, story vb.',
  `reference_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `admin_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'İşlemi tetikleyen admin (varsa)',
  `package_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Satın alınan paket ID (varsa)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `credit_transactions`
--

INSERT INTO `credit_transactions` (`id`, `user_id`, `amount`, `balance_after`, `type`, `action`, `action_description`, `reference_type`, `reference_id`, `created_at`, `admin_id`, `package_id`) VALUES
(1, 1, 1123, 1123, 'earn', 'admin_gift', 'asdasdasd', NULL, NULL, '2025-12-21 14:18:06', NULL, NULL),
(2, 6, 10, 20, 'bonus', 'welcome_bonus', NULL, NULL, NULL, '2025-12-22 09:44:18', NULL, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `customer_notes`
--

CREATE TABLE `customer_notes` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL COMMENT 'Müşteri ID',
  `admin_id` int(10) UNSIGNED NOT NULL COMMENT 'Notu ekleyen admin',
  `note` text NOT NULL COMMENT 'Not içeriği',
  `is_important` tinyint(1) DEFAULT 0 COMMENT 'Önemli mi',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Admin müşteri notları';

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `customer_stories`
--

CREATE TABLE `customer_stories` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL COMMENT 'Story sahibi',
  `media_type` enum('photo','video') NOT NULL,
  `media_path` varchar(255) NOT NULL,
  `caption` varchar(500) DEFAULT NULL COMMENT 'Açıklama',
  `credits_spent` int(10) UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi',
  `status` enum('pending','approved','rejected') DEFAULT 'pending',
  `admin_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Onaylayan/reddeden admin',
  `admin_note` varchar(255) DEFAULT NULL COMMENT 'Admin notu',
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL COMMENT 'Yayın bitiş tarihi (24 saat)',
  `view_count` int(10) UNSIGNED DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `districts`
--

CREATE TABLE `districts` (
  `id` int(10) UNSIGNED NOT NULL,
  `city_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `name_en` varchar(100) DEFAULT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `latitude` decimal(10,8) NOT NULL DEFAULT 0.00000000,
  `longitude` decimal(11,8) NOT NULL DEFAULT 0.00000000,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `error_logs`
--

CREATE TABLE `error_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `level` enum('debug','info','warning','error','critical') NOT NULL DEFAULT 'error',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `file` varchar(255) DEFAULT NULL,
  `line` int(10) UNSIGNED DEFAULT NULL,
  `trace` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `error_logs`
--

INSERT INTO `error_logs` (`id`, `level`, `message`, `context`, `file`, `line`, `trace`, `created_at`) VALUES
(1, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::show(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 68, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->show(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:45:05'),
(2, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::markAsRead(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 190, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->markAsRead(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:45:06'),
(3, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::show(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 68, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->show(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:45:22'),
(4, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::markAsRead(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 190, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->markAsRead(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:45:22'),
(5, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::show(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 68, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->show(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:55:33'),
(6, 'error', 'Too few arguments to function App\\Controllers\\Api\\V1\\ConversationController::markAsRead(), 1 passed in /home/kuzeyazi/public_html/datingtp/Core/Router.php on line 150 and exactly 2 expected', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/ConversationController.php', 190, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(150): App\\Controllers\\Api\\V1\\ConversationController->markAsRead(Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(131): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#3 {main}', '2025-12-22 09:55:33');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `favorites`
--

CREATE TABLE `favorites` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `favorite_user_id` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `gifts`
--

CREATE TABLE `gifts` (
  `id` int(10) UNSIGNED NOT NULL,
  `gift_item_id` int(11) DEFAULT NULL COMMENT 'Katalogdan seçilen hediye',
  `name` varchar(100) NOT NULL,
  `name_en` varchar(100) DEFAULT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `icon_path` varchar(500) NOT NULL,
  `animation_path` varchar(500) DEFAULT NULL COMMENT 'Lottie animasyon',
  `credit_cost` int(10) UNSIGNED NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `gifts`
--

INSERT INTO `gifts` (`id`, `gift_item_id`, `name`, `name_en`, `name_ar`, `icon_path`, `animation_path`, `credit_cost`, `is_active`, `sort_order`, `created_at`) VALUES
(2, NULL, 'kalp', 'kalp', NULL, 'gift_69483c147db23.png', 'gift_69483c147db23.png', 105, 1, 1, '2025-12-21 18:27:32');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `gift_items`
--

CREATE TABLE `gift_items` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL COMMENT 'Hediye adı (TR)',
  `name_en` varchar(100) DEFAULT NULL COMMENT 'Hediye adı (EN)',
  `emoji` varchar(20) DEFAULT '?' COMMENT 'Fallback emoji',
  `animation_type` enum('lottie','gif','png') NOT NULL DEFAULT 'png' COMMENT 'Animasyon tipi',
  `animation_file` varchar(255) DEFAULT NULL COMMENT 'Animasyon dosya yolu (uploads/gifts/)',
  `credits_cost` int(11) NOT NULL DEFAULT 10 COMMENT 'Hediye maliyeti (kredi)',
  `category` varchar(50) DEFAULT 'general' COMMENT 'Kategori (love, fun, special, etc.)',
  `is_active` tinyint(1) DEFAULT 1 COMMENT 'Aktif mi?',
  `is_animated` tinyint(1) DEFAULT 1 COMMENT 'Animasyonlu mu?',
  `sort_order` int(11) DEFAULT 0 COMMENT 'Sıralama',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hediye kataloğu';

--
-- Tablo döküm verisi `gift_items`
--

INSERT INTO `gift_items` (`id`, `name`, `name_en`, `emoji`, `animation_type`, `animation_file`, `credits_cost`, `category`, `is_active`, `is_animated`, `sort_order`, `created_at`, `updated_at`) VALUES
(1, 'Kalp', 'Heart', '❤️', 'png', NULL, 5, 'love', 1, 0, 1, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(2, 'Kırmızı Gül', 'Red Rose', '🌹', 'png', NULL, 10, 'love', 1, 0, 2, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(3, 'Çikolata', 'Chocolate', '🍫', 'png', NULL, 15, 'love', 1, 0, 3, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(4, 'Aşk Mektubu', 'Love Letter', '💌', 'png', NULL, 20, 'love', 1, 0, 4, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(5, 'Gül Buketi', 'Rose Bouquet', '💐', 'png', NULL, 50, 'love', 1, 0, 5, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(6, 'Elmas Yüzük', 'Diamond Ring', '💍', 'png', NULL, 100, 'love', 1, 0, 6, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(7, 'Kahve', 'Coffee', '☕', 'png', NULL, 5, 'fun', 1, 0, 10, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(8, 'Pizza', 'Pizza', '🍕', 'png', NULL, 10, 'fun', 1, 0, 11, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(9, 'Donut', 'Donut', '🍩', 'png', NULL, 8, 'fun', 1, 0, 12, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(10, 'Kokteyl', 'Cocktail', '🍹', 'png', NULL, 15, 'fun', 1, 0, 13, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(11, 'Parti Konfeti', 'Party', '🎉', 'png', NULL, 20, 'fun', 1, 0, 14, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(12, 'Bira', 'Beer', '🍺', 'png', NULL, 12, 'fun', 1, 0, 15, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(13, 'Taç', 'Crown', '👑', 'png', NULL, 75, 'special', 1, 0, 20, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(14, 'Yıldız', 'Star', '⭐', 'png', NULL, 25, 'special', 1, 0, 21, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(15, 'Alev', 'Fire', '🔥', 'png', NULL, 30, 'special', 1, 0, 22, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(16, 'Gökkuşağı', 'Rainbow', '🌈', 'png', NULL, 40, 'special', 1, 0, 23, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(17, 'Unicorn', 'Unicorn', '🦄', 'png', NULL, 60, 'special', 1, 0, 24, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(18, 'Roket', 'Rocket', '🚀', 'png', NULL, 80, 'special', 1, 0, 25, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(19, 'Lüks Araba', 'Luxury Car', '🏎️', 'png', NULL, 200, 'premium', 1, 0, 30, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(20, 'Özel Jet', 'Private Jet', '✈️', 'png', NULL, 300, 'premium', 1, 0, 31, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(21, 'Yat', 'Yacht', '🛳️', 'png', NULL, 400, 'premium', 1, 0, 32, '2025-12-21 10:22:52', '2025-12-21 10:22:52'),
(22, 'Kale', 'Castle', '🏰', 'png', NULL, 500, 'premium', 1, 0, 33, '2025-12-21 10:22:52', '2025-12-21 10:22:52');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `languages`
--

CREATE TABLE `languages` (
  `id` int(10) UNSIGNED NOT NULL,
  `code` varchar(5) NOT NULL COMMENT 'tr, en, ar vb.',
  `name` varchar(50) NOT NULL,
  `native_name` varchar(50) NOT NULL,
  `direction` enum('ltr','rtl') NOT NULL DEFAULT 'ltr',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `languages`
--

INSERT INTO `languages` (`id`, `code`, `name`, `native_name`, `direction`, `is_active`, `is_default`, `sort_order`, `created_at`) VALUES
(1, 'tr', 'Türkçe', 'Türkçe', 'ltr', 1, 1, 1, '2025-12-21 10:18:53'),
(2, 'en', 'English', 'English', 'ltr', 1, 0, 2, '2025-12-21 10:18:53'),
(3, 'ar', 'Arabic', 'العربية', 'rtl', 1, 0, 3, '2025-12-21 10:18:53');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `likes`
--

CREATE TABLE `likes` (
  `id` int(10) UNSIGNED NOT NULL,
  `liker_id` int(10) UNSIGNED NOT NULL,
  `liked_id` int(10) UNSIGNED NOT NULL,
  `type` enum('like','superlike') NOT NULL DEFAULT 'like',
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL,
  `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `matches`
--

CREATE TABLE `matches` (
  `id` int(10) UNSIGNED NOT NULL,
  `user1_id` int(10) UNSIGNED NOT NULL COMMENT 'İlk beğenen',
  `user2_id` int(10) UNSIGNED NOT NULL COMMENT 'İkinci beğenen (eşleşmeyi tamamlayan)',
  `matched_at` timestamp NULL DEFAULT current_timestamp(),
  `is_active` tinyint(1) DEFAULT 1 COMMENT 'Aktif mi (unmatch yapılabilir)'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `messages`
--

CREATE TABLE `messages` (
  `id` int(10) UNSIGNED NOT NULL,
  `conversation_id` int(10) UNSIGNED NOT NULL,
  `sender_id` int(10) UNSIGNED NOT NULL,
  `receiver_id` int(10) UNSIGNED NOT NULL,
  `message_type` enum('text','photo','video','audio','gift') NOT NULL DEFAULT 'text',
  `content` text DEFAULT NULL COMMENT 'Metin mesajı (maks 160 karakter)',
  `media_path` varchar(500) DEFAULT NULL,
  `gift_id` int(10) UNSIGNED DEFAULT NULL,
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Hangi admin gönderdi',
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `read_at` timestamp NULL DEFAULT NULL,
  `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Harcanan kredi',
  `credits_earned` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Admin kazancı',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `admin_assigned_id` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `message_queue`
--

CREATE TABLE `message_queue` (
  `id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `message_id` int(10) UNSIGNED DEFAULT NULL,
  `content` text NOT NULL,
  `status` enum('pending','sent','failed') DEFAULT 'pending',
  `error_message` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `sent_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `notifications`
--

CREATE TABLE `notifications` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `type` varchar(50) NOT NULL COMMENT 'message, like, match, gift, story vb.',
  `title` varchar(255) NOT NULL,
  `body` text NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Ek veri' CHECK (json_valid(`data`)),
  `reference_type` varchar(50) DEFAULT NULL,
  `reference_id` int(10) UNSIGNED DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `read_at` timestamp NULL DEFAULT NULL,
  `push_sent` tinyint(1) NOT NULL DEFAULT 0,
  `push_sent_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `purchases`
--

CREATE TABLE `purchases` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `package_id` int(10) UNSIGNED NOT NULL,
  `credits_purchased` int(10) UNSIGNED NOT NULL,
  `amount_paid` decimal(10,2) NOT NULL,
  `currency` varchar(3) NOT NULL,
  `platform` enum('google_play','app_store','web') NOT NULL,
  `transaction_id` varchar(255) DEFAULT NULL,
  `receipt_data` text DEFAULT NULL,
  `status` enum('pending','completed','failed','refunded') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `completed_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `push_tokens`
--

CREATE TABLE `push_tokens` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `token` varchar(500) NOT NULL,
  `platform` enum('android','ios','web') NOT NULL,
  `device_info` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `refresh_tokens`
--

CREATE TABLE `refresh_tokens` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `token` varchar(500) NOT NULL,
  `device_info` varchar(255) DEFAULT NULL COMMENT 'Cihaz bilgisi',
  `ip_address` varchar(45) DEFAULT NULL,
  `expires_at` timestamp NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `refresh_tokens`
--

INSERT INTO `refresh_tokens` (`id`, `user_id`, `token`, `device_info`, `ip_address`, `expires_at`, `created_at`) VALUES
(1, 6, 'f7024b14e2ee77530d11e3426bf535051e002eed1823e9d5101310b4d7f88c55', 'Dart/3.9 (dart:io)', '88.242.134.42', '2026-01-21 09:44:18', '2025-12-22 09:44:18');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `sent_gifts`
--

CREATE TABLE `sent_gifts` (
  `id` int(10) UNSIGNED NOT NULL,
  `sender_id` int(10) UNSIGNED NOT NULL,
  `receiver_id` int(10) UNSIGNED NOT NULL,
  `gift_id` int(10) UNSIGNED NOT NULL,
  `message_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Mesaj içinde gönderildi ise',
  `credits_spent` int(10) UNSIGNED NOT NULL,
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `settings`
--

CREATE TABLE `settings` (
  `id` int(10) UNSIGNED NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `setting_type` enum('string','integer','boolean','json') NOT NULL DEFAULT 'string',
  `description` text DEFAULT NULL,
  `is_public` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Müşteriye gösterilebilir mi?',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `settings`
--

INSERT INTO `settings` (`id`, `setting_key`, `setting_value`, `setting_type`, `description`, `is_public`, `created_at`, `updated_at`) VALUES
(1, 'welcome_credits', '10', 'integer', 'Yeni kullanıcılara verilen hoşgeldin kredisi', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(2, 'ad_reward_credits', '1', 'integer', 'Reklam izleme başına kazanılan kredi', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(3, 'max_message_length', '160', 'integer', 'Maksimum mesaj karakter sayısı', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(4, 'admin_min_message_length', '10', 'integer', 'Admin minimum mesaj karakter sayısı', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(5, 'story_expiry_hours', '24', 'integer', 'Story geçerlilik süresi (saat)', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(6, 'story_requires_approval', 'true', 'boolean', 'Story admin onayı gerekli mi?', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(7, 'default_story_preview_limit', '350', 'integer', 'Varsayılan hikaye önizleme karakter limiti', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(8, 'default_withdrawal_limit', '1000', 'integer', 'Varsayılan admin çekim limiti (kredi)', 0, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(9, 'app_name', 'kuzeyazi_dating', 'string', 'Uygulama adı', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(10, 'support_email', 'support@kuzeyazi_dating.com', 'string', 'Destek e-posta adresi', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(11, 'terms_url', '', 'string', 'Kullanım koşulları URL', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53'),
(12, 'privacy_url', '', 'string', 'Gizlilik politikası URL', 1, '2025-12-21 10:18:53', '2025-12-21 10:18:53');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `settings_audit_log`
--

CREATE TABLE `settings_audit_log` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `old_value` varchar(255) DEFAULT NULL,
  `new_value` varchar(255) NOT NULL,
  `changed_by` int(11) NOT NULL,
  `changed_at` timestamp NULL DEFAULT current_timestamp(),
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `stories`
--

CREATE TABLE `stories` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `media_path` varchar(500) NOT NULL,
  `media_type` enum('photo','video') NOT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `rejection_reason` text DEFAULT NULL,
  `reviewed_by` int(10) UNSIGNED DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `view_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `expires_at` timestamp NOT NULL COMMENT '24 saat sonra',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `story_views`
--

CREATE TABLE `story_views` (
  `id` int(10) UNSIGNED NOT NULL,
  `story_id` int(10) UNSIGNED NOT NULL,
  `viewer_id` int(10) UNSIGNED NOT NULL,
  `viewed_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `system_settings`
--

CREATE TABLE `system_settings` (
  `id` int(11) NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` varchar(255) NOT NULL,
  `setting_type` enum('integer','decimal','string','boolean','json') DEFAULT 'integer',
  `category` varchar(50) NOT NULL,
  `label` varchar(100) NOT NULL COMMENT 'Admin panelde gösterilecek etiket',
  `description` varchar(255) DEFAULT NULL,
  `min_value` int(11) DEFAULT NULL COMMENT 'Minimum değer (integer tipi için)',
  `max_value` int(11) DEFAULT NULL COMMENT 'Maximum değer (integer tipi için)',
  `is_editable` tinyint(1) DEFAULT 1 COMMENT 'Admin tarafından düzenlenebilir mi',
  `sort_order` int(11) DEFAULT 0,
  `updated_by` int(11) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `system_settings`
--

INSERT INTO `system_settings` (`id`, `setting_key`, `setting_value`, `setting_type`, `category`, `label`, `description`, `min_value`, `max_value`, `is_editable`, `sort_order`, `updated_by`, `updated_at`, `created_at`) VALUES
(1, 'cost_message_text', '1', 'integer', 'message_send_costs', 'Metin Mesaj Gönder', 'Metin mesaj gönderme maliyeti (max 160 karakter)', 0, 100, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(2, 'cost_message_photo', '3', 'integer', 'message_send_costs', 'Fotoğraf Mesaj Gönder', 'Fotoğraflı mesaj gönderme maliyeti', 0, 100, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(3, 'cost_message_audio', '5', 'integer', 'message_send_costs', 'Sesli Mesaj Gönder', 'Sesli mesaj gönderme maliyeti', 0, 100, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(4, 'cost_message_video', '8', 'integer', 'message_send_costs', 'Görüntülü Mesaj Gönder', 'Görüntülü/Video mesaj gönderme maliyeti', 0, 100, 1, 4, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(5, 'cost_read_message_photo', '1', 'integer', 'message_read_costs', 'Fotoğraf Mesaj Oku', 'Gelen fotoğraflı mesajı görüntüleme maliyeti', 0, 50, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(6, 'cost_read_message_audio', '2', 'integer', 'message_read_costs', 'Sesli Mesaj Oku', 'Gelen sesli mesajı dinleme maliyeti', 0, 50, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(7, 'cost_read_message_video', '3', 'integer', 'message_read_costs', 'Görüntülü Mesaj Oku', 'Gelen görüntülü mesajı izleme maliyeti', 0, 50, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(8, 'cost_call_video_start', '10', 'integer', 'call_costs', 'Görüntülü Arama Başlatma', 'Görüntülü arama başlatma ücreti (tek seferlik)', 0, 500, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(9, 'cost_call_video_per_minute', '5', 'integer', 'call_costs', 'Görüntülü Arama (dk)', 'Görüntülü arama dakika başı maliyeti', 0, 100, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(10, 'cost_call_audio_start', '5', 'integer', 'call_costs', 'Sesli Arama Başlatma', 'Sesli arama başlatma ücreti (tek seferlik)', 0, 500, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(11, 'cost_call_audio_per_minute', '3', 'integer', 'call_costs', 'Sesli Arama (dk)', 'Sesli arama dakika başı maliyeti', 0, 100, 1, 4, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(12, 'cost_update_biography', '10', 'integer', 'profile_costs', 'Biyografi Ekle/Güncelle', 'Biyografi ekleme/güncelleme maliyeti (ilk ücretsiz)', 0, 100, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(13, 'cost_read_biography', '3', 'integer', 'profile_costs', 'Biyografi Oku', 'Başka kullanıcının biyografisini okuma maliyeti', 0, 50, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(14, 'cost_update_story', '15', 'integer', 'profile_costs', 'İlginç Olay Ekle', 'Başından geçen ilginç olay ekleme maliyeti (ilk ücretsiz)', 0, 100, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(15, 'cost_read_story', '5', 'integer', 'profile_costs', 'İlginç Olay Oku', 'Başkasının ilginç olayını okuma maliyeti', 0, 50, 1, 4, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(16, 'cost_view_photo', '2', 'integer', 'profile_costs', 'Ek Fotoğraf Görüntüle', 'Bot/kullanıcı ek fotoğraflarını görme maliyeti (ilk ücretsiz)', 0, 50, 1, 5, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(17, 'cost_add_profile_photo', '5', 'integer', 'profile_costs', 'Profil Fotoğrafı Ekle', 'Yeni profil fotoğrafı ekleme maliyeti', 0, 100, 1, 6, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(18, 'cost_like_profile', '1', 'integer', 'social_costs', 'Profil Beğen', 'Bir profili beğenme maliyeti', 0, 50, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(19, 'cost_match_search', '5', 'integer', 'social_costs', 'Eşleşme Araması', 'Eşleşme araması yapma maliyeti', 0, 100, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(20, 'cost_super_like', '10', 'integer', 'social_costs', 'Süper Beğeni', 'Süper beğeni gönderme maliyeti', 0, 100, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(21, 'gift_min_credits', '10', 'integer', 'gift_costs', 'Minimum Hediye', 'En düşük hediye kredi tutarı', 1, 1000, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(22, 'gift_max_credits', '500', 'integer', 'gift_costs', 'Maksimum Hediye', 'En yüksek hediye kredi tutarı', 10, 10000, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(23, 'gift_commission_percent', '20', 'integer', 'gift_costs', 'Hediye Komisyonu (%)', 'Hediye göndermede platform komisyon yüzdesi', 0, 50, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(24, 'reward_watch_ad', '5', 'integer', 'ad_settings', 'Reklam Ödülü', 'Her reklam izleme başına kazanılan kredi', 1, 50, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(25, 'daily_ad_limit', '10', 'integer', 'ad_settings', 'Günlük Reklam Limiti', 'Günde izlenebilecek maksimum reklam sayısı', 1, 100, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(26, 'ad_cooldown_seconds', '60', 'integer', 'ad_settings', 'Reklam Bekleme Süresi', 'İki reklam arası minimum bekleme (saniye)', 0, 600, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(27, 'bonus_tier_100', '10', 'integer', 'bonus_settings', 'Bonus: 100+ Kredi', '100+ kredi alımlarında bonus %', 0, 100, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(28, 'bonus_tier_250', '20', 'integer', 'bonus_settings', 'Bonus: 250+ Kredi', '250+ kredi alımlarında bonus %', 0, 100, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(29, 'bonus_tier_500', '30', 'integer', 'bonus_settings', 'Bonus: 500+ Kredi', '500+ kredi alımlarında bonus %', 0, 100, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(30, 'bonus_tier_1000', '40', 'integer', 'bonus_settings', 'Bonus: 1000+ Kredi', '1000+ kredi alımlarında bonus %', 0, 100, 1, 4, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(31, 'welcome_credits', '50', 'integer', 'bonus_settings', 'Hoşgeldin Kredisi', 'Yeni üyelere verilen başlangıç kredisi', 0, 500, 1, 5, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(32, 'referral_bonus', '25', 'integer', 'bonus_settings', 'Referans Bonusu', 'Arkadaş davet ettiğinde kazanılan kredi', 0, 200, 1, 6, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(33, 'min_withdrawal_credits', '1000', 'integer', 'general', 'Minimum Çekim', 'Bot sahiplerinin para çekebileceği minimum kredi', 100, 10000, 1, 1, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(34, 'credit_to_currency_rate', '0.10', 'decimal', 'general', 'Kredi-TL Oranı', '1 kredinin TL karşılığı', NULL, NULL, 1, 2, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(35, 'max_message_length', '160', 'integer', 'general', 'Maks Mesaj Uzunluğu', 'Metin mesajı maksimum karakter sayısı', 50, 500, 1, 3, NULL, '2025-12-21 10:22:07', '2025-12-21 10:22:07'),
(36, 'cost_story_upload', '20', 'integer', 'profile_costs', 'Story Yükle', 'Müşteri story yükleme maliyeti (admin onayına tabi)', 0, 100, 1, 7, NULL, '2025-12-21 12:20:35', '2025-12-21 12:20:35'),
(37, 'story_duration_hours', '24', 'integer', 'general', 'Story Süresi (saat)', 'Story yayında kalma süresi', 1, 72, 1, 4, NULL, '2025-12-21 12:20:35', '2025-12-21 12:20:35'),
(38, 'cost_swipe_like', '1', 'integer', 'social_costs', 'Swipe Beğen', 'Normal beğeni maliyeti', 0, 50, 1, 4, NULL, '2025-12-21 12:20:35', '2025-12-21 12:20:35'),
(39, 'cost_swipe_dislike', '0', 'integer', 'social_costs', 'Swipe Geç', 'Geçme işlemi maliyeti (genellikle ücretsiz)', 0, 10, 1, 5, NULL, '2025-12-21 12:20:35', '2025-12-21 12:20:35'),
(40, 'daily_free_swipes', '10', 'integer', 'social_costs', 'Günlük Ücretsiz Swipe', 'Günlük ücretsiz swipe hakkı', 0, 100, 1, 6, NULL, '2025-12-21 12:20:35', '2025-12-21 12:20:35'),
(41, 'admin_min_message_length', '20', 'integer', 'admin_settings', 'Minimum Mesaj Uzunluğu', 'Adminin atabileceği minimum karakter sayısı', 5, 200, 1, 1, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49'),
(42, 'admin_commission_percent', '30', 'integer', 'admin_settings', 'Admin Komisyon Oranı (%)', 'Admin harcattığı krediden alacağı pay yüzdesi', 0, 100, 1, 2, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49'),
(43, 'default_withdrawal_limit', '1000', 'integer', 'admin_settings', 'Varsayılan Çekim Limiti', 'Yeni adminlerin varsayılan çekim limiti', 100, 10000, 1, 3, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49'),
(44, 'conversation_lock_minutes', '5', 'integer', 'admin_settings', 'Sohbet Kilit Süresi (dk)', 'Bir adminin sohbeti ne kadar kilitleyebileceği', 1, 30, 1, 4, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49'),
(45, 'admin_offline_timeout', '10', 'integer', 'admin_settings', 'Admin Offline Süresi (dk)', 'Bu süre aktivite olmazsa admin offline sayılır', 5, 60, 1, 5, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `translations`
--

CREATE TABLE `translations` (
  `id` int(10) UNSIGNED NOT NULL,
  `language_code` varchar(5) NOT NULL,
  `translation_key` varchar(255) NOT NULL,
  `translation_value` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `translations`
--

INSERT INTO `translations` (`id`, `language_code`, `translation_key`, `translation_value`, `created_at`, `updated_at`) VALUES
(1, 'tr', 'auth.welcome', 'Hoş Geldin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(2, 'tr', 'auth.login_subtitle', 'Hesabına giriş yap', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(3, 'tr', 'auth.login', 'Giriş Yap', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(4, 'tr', 'auth.logout', 'Çıkış Yap', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(5, 'tr', 'auth.register', 'Kayıt Ol', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(6, 'tr', 'auth.email', 'E-posta', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(7, 'tr', 'auth.email_hint', 'ornek@mail.com', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(8, 'tr', 'auth.password', 'Şifre', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(9, 'tr', 'auth.password_confirm', 'Şifre Tekrar', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(10, 'tr', 'auth.forgot_password', 'Şifremi Unuttum', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(11, 'tr', 'auth.forgot_password_title', 'Şifreni mi Unuttun?', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(12, 'tr', 'auth.forgot_password_subtitle', 'E-posta adresini gir, şifre sıfırlama bağlantısı gönderelim.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(13, 'tr', 'auth.no_account', 'Hesabın yok mu? ', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(14, 'tr', 'auth.have_account', 'Zaten hesabın var mı? ', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(15, 'tr', 'auth.create_account', 'Hesap Oluştur', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(16, 'tr', 'auth.register_subtitle', 'Yeni hesabını oluştur', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(17, 'tr', 'auth.nickname', 'Rumuz', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(18, 'tr', 'auth.nickname_helper', 'Harf, rakam ve alt çizgi kullanabilirsin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(19, 'tr', 'auth.gender', 'Cinsiyet', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(20, 'tr', 'auth.country', 'Ülke', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(21, 'tr', 'auth.city', 'İl', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(22, 'tr', 'auth.district_optional', 'İlçe (Opsiyonel)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(23, 'tr', 'auth.back_to_login', 'Giriş Sayfasına Dön', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(24, 'tr', 'auth.email_sent', 'E-posta Gönderildi!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(25, 'tr', 'auth.reset_link_sent', 'Şifre sıfırlama bağlantısı {{email}} adresine gönderildi.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(26, 'tr', 'auth.check_email_click_link', 'E-posta kutunu kontrol et ve bağlantıya tıkla.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(27, 'tr', 'auth.resend', 'Tekrar Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(28, 'tr', 'auth.login_with', '{{provider}} ile Giriş', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(29, 'tr', 'auth.social_login_dev', '{{provider}} ile giriş özelliği şu anda geliştirme aşamasındadır.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(30, 'tr', 'auth.quick_login', 'Tek tıkla hızlı giriş', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(31, 'tr', 'auth.account_link_support', 'Hesap bağlama desteği', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(32, 'tr', 'auth.register_with_email', 'E-posta ile Kayıt Ol', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(33, 'tr', 'validation.email_required', 'E-posta gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(34, 'tr', 'validation.email_invalid', 'Geçerli e-posta adresi girin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(35, 'tr', 'validation.password_required', 'Şifre gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(36, 'tr', 'validation.password_min_length', 'Şifre en az 6 karakter olmalı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(37, 'tr', 'validation.password_confirm_required', 'Şifre tekrarı gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(38, 'tr', 'validation.passwords_not_match', 'Şifreler eşleşmiyor', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(39, 'tr', 'validation.nickname_required', 'Rumuz gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(40, 'tr', 'validation.nickname_format', 'Sadece harf, rakam ve alt çizgi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(41, 'tr', 'validation.min_chars', 'En az {{count}} karakter olmalı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(42, 'tr', 'validation.location_required', 'Lütfen lokasyon seçin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(43, 'tr', 'validation.gender_required', 'Lütfen cinsiyet seçin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(44, 'tr', 'validation.country_required', 'Ülke seçin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(45, 'tr', 'validation.city_required', 'İl seçin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(46, 'tr', 'common.ok', 'Tamam', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(47, 'tr', 'common.cancel', 'İptal', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(48, 'tr', 'common.close', 'Kapat', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(49, 'tr', 'common.send', 'Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(50, 'tr', 'common.save', 'Kaydet', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(51, 'tr', 'common.delete', 'Sil', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(52, 'tr', 'common.edit', 'Düzenle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(53, 'tr', 'common.search', 'Ara', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(54, 'tr', 'common.or', 'veya', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(55, 'tr', 'common.info', 'Bilgi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(56, 'tr', 'common.all', 'Tümü', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(57, 'tr', 'common.male', 'Erkek', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(58, 'tr', 'common.female', 'Kadın', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(59, 'tr', 'common.turkish', 'Türkçe', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(60, 'tr', 'common.english', 'İngilizce', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(61, 'tr', 'common.credit', 'Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(62, 'tr', 'common.credits', 'Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(63, 'tr', 'common.popular', 'Popüler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(64, 'tr', 'common.best_value', 'En İyi Değer', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(65, 'tr', 'common.mark_all_read', 'Tümünü Oku', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(66, 'tr', 'common.insufficient_credit', 'Yetersiz Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(67, 'tr', 'common.buy_credit', 'Kredi Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(68, 'tr', 'home.new_members', 'Yeni Üyeler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(69, 'tr', 'home.nearby', 'Yakındakiler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(70, 'tr', 'home.online', 'Online', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(71, 'tr', 'home.favorites', 'Favoriler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(72, 'tr', 'home.earn_credits', 'Kredi Kazan', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(73, 'tr', 'home.notifications', 'Bildirimler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(74, 'tr', 'home.all_notifications_read', 'Tüm bildirimler okundu', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(75, 'tr', 'home.new_like', 'Yeni Beğeni', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(76, 'tr', 'home.someone_liked_profile', 'Birisi profilinizi beğendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(77, 'tr', 'home.new_message', 'Yeni Mesaj', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(78, 'tr', 'home.you_have_message', 'Size bir mesaj geldi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(79, 'tr', 'home.gift_received', 'Hediye Aldınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(80, 'tr', 'home.someone_sent_gift', 'Birisi size hediye gönderdi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(81, 'tr', 'home.filters', 'Filtreler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(82, 'tr', 'home.no_users_found', 'Kullanıcı bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(83, 'tr', 'home.no_results', 'Sonuç bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(84, 'tr', 'home.search_by_nickname', 'Rumuz ile ara...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(85, 'tr', 'home.story_coming_soon', 'Story özelliği yakında eklenecek', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(86, 'tr', 'home.match_coming_soon', 'Eşleşme özelliği yakında eklenecek', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(87, 'tr', 'home.credit_store', 'Kredi Mağazası', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(88, 'tr', 'home.watch_ad', 'Reklam İzle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(89, 'tr', 'home.earn_per_ad', 'Her reklam için 5 kredi kazan!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(90, 'tr', 'home.ad_system_preparing', 'Reklam sistemi hazırlanıyor...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(91, 'tr', 'home.watch_ad_credits', 'Reklam İzle (+5 Kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(92, 'tr', 'home.credit_purchase_started', '{{credits}} kredi satın alma işlemi başlatıldı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(93, 'tr', 'home.my_profile', 'Profilim', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(94, 'tr', 'home.help', 'Yardım', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(95, 'tr', 'home.faq', 'Sıkça Sorulan Sorular', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(96, 'tr', 'home.contact_us', 'Bize Ulaşın', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(97, 'tr', 'home.report_bug', 'Hata Bildir', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(98, 'tr', 'home.story', 'Story', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(99, 'tr', 'home.match', 'Eşleş', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(100, 'tr', 'home.messages', 'Mesajlar', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(101, 'tr', 'home.calls', 'Aramalar', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(102, 'tr', 'home.market', 'Market', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(103, 'tr', 'settings.title', 'Ayarlar', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(104, 'tr', 'settings.language', 'Dil', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(105, 'tr', 'settings.language_info', 'Dil ayarları güncellendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(106, 'tr', 'settings.notifications', 'Bildirimler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(107, 'tr', 'settings.notifications_on', 'Bildirimler açık', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(108, 'tr', 'settings.notifications_off', 'Bildirimler kapalı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(109, 'tr', 'settings.theme', 'Tema', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(110, 'tr', 'settings.dark', 'Koyu', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(111, 'tr', 'settings.light', 'Açık', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(112, 'tr', 'settings.privacy_policy', 'Gizlilik Politikası', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(113, 'tr', 'settings.terms', 'Kullanım Koşulları', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(114, 'tr', 'settings.version', 'Uygulama Versiyonu', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(115, 'tr', 'profile.not_found', 'Profil bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(116, 'tr', 'profile.added_to_favorites', 'Favorilere eklendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(117, 'tr', 'profile.removed_from_favorites', 'Favorilerden çıkarıldı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(118, 'tr', 'profile.report', 'Şikayet Et', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(119, 'tr', 'profile.block', 'Engelle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(120, 'tr', 'profile.block_user', 'Kullanıcıyı Engelle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(121, 'tr', 'profile.select_reason', 'Şikayet nedeninizi seçin:', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(122, 'tr', 'profile.report_received', 'Şikayetiniz alındı. Teşekkürler.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(123, 'tr', 'profile.no_video_call', 'Bu kullanıcının görüntülü arama dosyası yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(124, 'tr', 'profile.no_audio_call', 'Bu kullanıcının sesli arama dosyası yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(125, 'tr', 'profile.about', 'Hakkında', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(126, 'tr', 'profile.interesting_story', 'İlginç Hikaye', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(127, 'tr', 'profile.photos', 'Fotoğraflar', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(128, 'tr', 'profile.message', 'Mesaj', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(129, 'tr', 'profile.video_call', 'Görüntülü', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(130, 'tr', 'profile.audio_call', 'Sesli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(131, 'tr', 'profile.gift', 'Hediye', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(132, 'tr', 'profile.send_gift', 'Hediye Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(133, 'tr', 'profile.read_more', 'Devamını Oku', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(134, 'tr', 'chat.conversations', 'Sohbetler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(135, 'tr', 'chat.no_conversations', 'Henüz sohbet yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(136, 'tr', 'chat.start_conversation', 'Sohbet başlatmak için bir kullanıcı profili ziyaret edin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(137, 'tr', 'chat.type_message', 'Mesajınızı yazın...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(138, 'tr', 'chat.send_message', 'Mesaj Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(139, 'tr', 'chat.message_sent', 'Mesaj gönderildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(140, 'tr', 'chat.online', 'Çevrimiçi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(141, 'tr', 'chat.offline', 'Çevrimdışı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(142, 'tr', 'chat.last_seen', 'Son görülme', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(143, 'tr', 'calls.history', 'Arama Geçmişi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(144, 'tr', 'calls.no_calls', 'Henüz arama yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(145, 'tr', 'calls.video_call', 'Görüntülü Arama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(146, 'tr', 'calls.audio_call', 'Sesli Arama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(147, 'tr', 'calls.incoming', 'Gelen', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(148, 'tr', 'calls.outgoing', 'Giden', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(149, 'tr', 'calls.missed', 'Cevapsız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(150, 'tr', 'calls.duration', 'Süre', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(151, 'tr', 'calls.calling', 'Aranıyor...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(152, 'tr', 'calls.call_cancelled', 'Arama iptal edildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(153, 'tr', 'calls.call_ended', 'Arama sonlandı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(154, 'tr', 'calls.insufficient_credit_call', '{{type}} arama için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(155, 'tr', 'chat.no_messages', 'Henüz mesajınız yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(156, 'tr', 'chat.start_conversation_hint', 'Bir profil ziyaret ederek\nmesajlaşmaya başlayabilirsiniz', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(157, 'tr', 'chat.search_profiles', 'Profil Ara', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(158, 'tr', 'chat.new_conversation', 'Yeni sohbet', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(159, 'tr', 'chat.receiver_not_found', 'Alıcı bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(160, 'tr', 'chat.message_send_failed', 'Mesaj gönderilemedi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(161, 'tr', 'chat.message_costs', 'Mesaj Ücretleri', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(162, 'tr', 'chat.text_message', 'Metin mesaj', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(163, 'tr', 'chat.photo', 'Fotoğraf', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(164, 'tr', 'chat.voice_message', 'Sesli mesaj', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(165, 'tr', 'chat.start_chatting', 'Sohbete başlayın!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(166, 'tr', 'chat.send_first_message', 'İlk mesajınızı gönderin', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(167, 'tr', 'chat.type_message_cost', 'Mesaj yazın... (1 kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(168, 'tr', 'chat.view_profile', 'Profili Görüntüle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(169, 'tr', 'chat.delete_conversation', 'Sohbeti Sil', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(170, 'tr', 'chat.delete_confirmation', 'Bu sohbet ve tüm mesajlar kalıcı olarak silinecek. Bu işlem geri alınamaz.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(171, 'tr', 'chat.conversation_deleted', 'Sohbet silindi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(172, 'tr', 'chat.delete_failed', 'Sohbet silinemedi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(173, 'tr', 'calls.call_failed', 'Arama başlatılamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(174, 'tr', 'calls.connecting', 'Bağlanıyor...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(175, 'tr', 'calls.end', 'Bitir', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(176, 'tr', 'calls.speaker', 'Hoparlör', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(177, 'tr', 'calls.earphone', 'Kulaklık', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(178, 'tr', 'calls.mute', 'Sessize Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(179, 'tr', 'calls.unmute', 'Aç', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(180, 'tr', 'calls.audio', 'Sesli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(181, 'tr', 'common.user', 'Kullanıcı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(182, 'tr', 'common.total', 'Toplam', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(183, 'tr', 'common.free', 'Ücretsiz', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(184, 'tr', 'app.tagline', 'Aşkı Bul', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(185, 'tr', 'edit_profile.title', 'Profili Düzenle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(186, 'tr', 'edit_profile.select_photo', 'Fotoğraf Seç', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(187, 'tr', 'edit_profile.camera', 'Kamera', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(188, 'tr', 'edit_profile.take_new_photo', 'Yeni fotoğraf çek', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(189, 'tr', 'edit_profile.gallery', 'Galeri', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(190, 'tr', 'edit_profile.select_from_gallery', 'Galeriden seç', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(191, 'tr', 'edit_profile.photo_uploaded', 'Fotoğraf yüklendi!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(192, 'tr', 'edit_profile.change_photo', 'Fotoğrafı Değiştir', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(193, 'tr', 'edit_profile.current_credits', 'Mevcut Krediniz', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(194, 'tr', 'edit_profile.nickname_readonly', 'Rumuz değiştirilemez', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(195, 'tr', 'edit_profile.update_biography', 'Biyografi Güncelle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(196, 'tr', 'edit_profile.biography_not_changed', 'Biyografi değişmedi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(197, 'tr', 'edit_profile.biography_updated', 'Biyografi güncellendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(198, 'tr', 'edit_profile.bio_hint', 'Kendinizi tanıtın...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(199, 'tr', 'edit_profile.bio_cost', '10 Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(200, 'tr', 'edit_profile.save_bio', 'Biyografi Kaydet', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(201, 'tr', 'edit_profile.update_story', 'Hikaye Güncelle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(202, 'tr', 'edit_profile.story_not_changed', 'Hikaye değişmedi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(203, 'tr', 'edit_profile.story_updated', 'Hikaye güncellendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(204, 'tr', 'edit_profile.story_hint', 'İlginç bir hikayenizi paylaşın...', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(205, 'tr', 'edit_profile.story_cost', '15 Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(206, 'tr', 'edit_profile.save_story', 'Hikaye Kaydet', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(207, 'tr', 'profile.read_story', 'Hikayeyi Oku', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(208, 'tr', 'profile.read_more_credits', 'Devamını Oku (5 Kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(209, 'tr', 'market.title', 'Market', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(210, 'tr', 'market.buy_credits', 'Kredi Satın Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(211, 'tr', 'market.earn_credits', 'Kredi Kazan', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(212, 'tr', 'market.no_packages', 'Mevcut paket bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(213, 'tr', 'market.popular', 'Popüler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(214, 'tr', 'market.bonus', 'Bonus', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(215, 'tr', 'market.discount', 'İndirim', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(216, 'tr', 'market.buy', 'Satın Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(217, 'tr', 'market.watch_ad_earn', 'Reklam İzle, Kredi Kazan', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(218, 'tr', 'market.remaining_today', 'Bugün Kalan', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(219, 'tr', 'market.watch_now', 'Şimdi İzle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(220, 'tr', 'market.limit_reached', 'Günlük Limit Doldu', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(221, 'tr', 'market.how_it_works', 'Nasıl Çalışır?', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(222, 'tr', 'market.ad_description', 'Kısa bir reklam izleyerek kredi kazanabilirsiniz.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(223, 'tr', 'market.daily_reset', 'Günlük Sıfırlama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(224, 'tr', 'market.reset_description', 'Reklam hakkınız her gün gece yarısı sıfırlanır.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(225, 'tr', 'credit.insufficient', 'Yetersiz Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(226, 'tr', 'credit.required_for', 'için gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(227, 'tr', 'credit.required', 'Gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(228, 'tr', 'credit.current', 'Mevcut', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(229, 'tr', 'credit.deficit', 'Eksik', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(230, 'tr', 'credit.watch_ad', 'Reklam İzle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(231, 'tr', 'credit.buy_credits', 'Kredi Satın Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(232, 'tr', 'credit.still_need', 'Hâlâ ihtiyacınız var:', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(233, 'tr', 'credit.ads_needed', 'reklam gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(234, 'tr', 'credit.daily_limit_reached', 'Günlük reklam limitine ulaştınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(235, 'tr', 'time.minutes_ago', '{{count}} dk önce', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(236, 'tr', 'time.hour_ago', '{{count}} saat önce', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(237, 'tr', 'time.hours_ago', '{{count}} saat önce', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(238, 'tr', 'time.today', 'Bugün', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(239, 'tr', 'time.yesterday', 'Dün', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(240, 'tr', 'time.just_now', 'Az önce', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(241, 'tr', 'snackbar.video_call_credit_required', 'Görüntülü arama için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(242, 'tr', 'snackbar.audio_call_credit_required', 'Sesli arama için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(243, 'tr', 'snackbar.call_connected', '{{cost}} kredi harcandı. Arama bağlandı!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(244, 'tr', 'snackbar.story_credit_required', 'Hikayeyi okumak için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(245, 'tr', 'snackbar.photo_credit_required', 'Fotoğrafı açmak için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(246, 'tr', 'snackbar.bio_credit_required', 'Biyografi güncellemek için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(247, 'tr', 'snackbar.story_update_credit_required', 'Hikaye güncellemek için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(248, 'tr', 'snackbar.gift_sent', '{{gift}} gönderildi! ({{cost}} kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(249, 'tr', 'snackbar.credit_purchase_started', '{{credits}} kredi satın alma işlemi başlatıldı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(250, 'tr', 'dialog.call_title', '{{type}} Arama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(251, 'tr', 'dialog.call_message', '{{type}} arama için {{cost}} kredi gerekli.\nMevcut krediniz: {{balance}}', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(252, 'tr', 'dialog.call_button', 'Ara ({{cost}} Kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(253, 'tr', 'dialog.credits_spent', '{{cost}} kredi harcanacak', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(254, 'tr', 'dialog.bio_update_confirm', 'Biyografinizi güncellemek {{cost}} kredi harcar.\n\nDevam etmek istiyor musunuz?', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(255, 'tr', 'dialog.story_update_confirm', 'Hikayenizi güncellemek {{cost}} kredi harcar.\n\nDevam etmek istiyor musunuz?', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(256, 'tr', 'dialog.story_read_confirm', 'Hikayenin tamamını okumak için {{cost}} kredi harcanacak.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(257, 'tr', 'dialog.gift_confirm', '{{nickname}} adlı kullanıcıya {{gift}} göndermek istediğinize emin misiniz?', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(258, 'tr', 'dialog.block_confirm', 'Engellediğiniz kullanıcılar size mesaj gönderemez ve profilinizi göremez.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(259, 'tr', 'dialog.update_button', 'Güncelle ({{cost}} Kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(260, 'tr', 'dialog.read_button', 'Oku ({{cost}} Kredi)', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(261, 'tr', 'credit.cost_info', '{{cost}} Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(262, 'tr', 'credit.balance', '{{balance}} Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(263, 'tr', 'credit.spent', '{{cost}} kredi harcandı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(264, 'tr', 'transaction.message_sent', 'Mesaj gönderildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(265, 'tr', 'transaction.video_call', 'Görüntülü arama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(266, 'tr', 'transaction.audio_call', 'Sesli arama', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(267, 'tr', 'transaction.credits_purchased', 'Kredi satın alındı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(268, 'tr', 'transaction.ad_watched', 'Reklam izlendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(269, 'tr', 'transaction.photo_viewed', 'Fotoğraf görüntülendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(270, 'tr', 'transaction.story_read', 'Hikaye okundu', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(271, 'tr', 'error.insufficient_credit', 'Yetersiz kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(272, 'tr', 'error.language_not_found', 'Dil bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(273, 'tr', 'error.story_not_found', 'Hikaye bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(274, 'tr', 'error.page_not_found', 'Sayfa bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(275, 'tr', 'error.ad_failed', 'Reklam yüklenemedi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(276, 'tr', 'error.purchase_failed', 'Satın alma başarısız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(277, 'tr', 'error.update_failed', 'Güncelleme başarısız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(278, 'tr', 'error.connection_error', 'Bağlantı hatası', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(279, 'tr', 'gift.send_gift', 'Hediye Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(280, 'tr', 'gift.all', 'Tümü', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(281, 'tr', 'gift.no_gifts', 'Hediye bulunamadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(282, 'tr', 'gift.send', 'Gönder', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(283, 'tr', 'gift.gift', 'Hediye', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(284, 'tr', 'gift.sent_success', 'Hediye başarıyla gönderildi!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(285, 'tr', 'profile.already_video_called', 'Bu kişiyi daha önce görüntülü aradınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(286, 'tr', 'profile.already_audio_called', 'Bu kişiyi daha önce sesli aradınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(287, 'tr', 'profile.read_full_story', 'Hikayenin tamamını oku', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(288, 'tr', 'profile.story_chars_remaining', '{{chars}} karakter kaldı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(289, 'tr', 'match.its_a_match', 'Eşleşme! 🎉', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(290, 'tr', 'match.swipe_recorded', 'Swipe kaydedildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(291, 'tr', 'match.already_swiped', 'Bu kullanıcıya zaten swipe yaptınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(292, 'tr', 'match.cant_swipe_self', 'Kendinize swipe yapamazsınız', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(293, 'tr', 'match.insufficient_credits', 'Yetersiz kredi. Bu işlem için {{cost}} kredi gerekli.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(294, 'tr', 'match.free_swipes_remaining', 'Kalan ücretsiz swipe: {{count}}', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(295, 'tr', 'match.no_more_free_swipes', 'Ücretsiz swipe hakkınız bitti', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(296, 'tr', 'match.discover_empty', 'Gösterilecek kullanıcı kalmadı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(297, 'tr', 'match.unmatched', 'Eşleşme kaldırıldı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(298, 'tr', 'match.likes_you', 'Sizi beğendi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(299, 'tr', 'match.super_liked_you', 'Size süper beğeni gönderdi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(300, 'tr', 'match.you_matched', 'Eşleştiniz!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(301, 'tr', 'ad.watch_to_earn', 'Reklam izle, kredi kazan!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(302, 'tr', 'ad.reward_earned', 'Tebrikler! {{credits}} kredi kazandınız!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(303, 'tr', 'ad.daily_limit_reached', 'Günlük reklam limitine ulaştınız. Yarın tekrar deneyin.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(304, 'tr', 'ad.please_wait', 'Lütfen {{seconds}} saniye bekleyin.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(305, 'tr', 'ad.remaining_today', 'Bugün izleyebileceğiniz: {{count}} reklam', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(306, 'tr', 'ad.total_earned', 'Toplam kazanılan: {{credits}} kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(307, 'tr', 'story.upload', 'Story Yükle', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(308, 'tr', 'story.pending_approval', 'Story admin onayına gönderildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(309, 'tr', 'story.approved', 'Onaylandı', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(310, 'tr', 'story.rejected', 'Reddedildi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(311, 'tr', 'story.max_pending', 'En fazla 3 story onay bekleyebilir', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(312, 'tr', 'story.upload_cost', 'Story yüklemek {{cost}} kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(313, 'tr', 'story.expires_in', '{{hours}} saat içinde sona erecek', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(314, 'tr', 'story.no_stories', 'Henüz story yok', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(315, 'tr', 'story.my_stories', 'Storylerim', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(316, 'tr', 'story.deleted', 'Story silindi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(317, 'tr', 'auth.continue_with_google', 'Google ile devam et', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(318, 'tr', 'auth.continue_with_apple', 'Apple ile devam et', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(319, 'tr', 'auth.social_login_failed', 'Giriş başarısız. Lütfen tekrar deneyin.', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(320, 'tr', 'auth.profile_required', 'Kayıt için profil bilgileri gerekli', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(321, 'tr', 'auth.welcome_new_user', 'Hoş geldiniz!', '2025-12-21 12:29:31', '2025-12-21 12:29:31');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `type` enum('customer','bot','admin','superadmin') NOT NULL DEFAULT 'customer',
  `email` varchar(255) DEFAULT NULL,
  `password_hash` varchar(255) DEFAULT NULL,
  `google_id` varchar(255) DEFAULT NULL,
  `apple_id` varchar(255) DEFAULT NULL,
  `gender` enum('male','female') NOT NULL,
  `nickname` varchar(50) NOT NULL,
  `country_id` int(10) UNSIGNED DEFAULT NULL,
  `city_id` int(10) UNSIGNED DEFAULT NULL,
  `district_id` int(10) UNSIGNED DEFAULT NULL,
  `credits` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_online` tinyint(1) NOT NULL DEFAULT 0,
  `is_verified` tinyint(1) NOT NULL DEFAULT 0,
  `is_banned` tinyint(1) NOT NULL DEFAULT 0,
  `ban_reason` text DEFAULT NULL,
  `last_online_at` timestamp NULL DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `email_verification_token` varchar(100) DEFAULT NULL,
  `email_verification_expires_at` timestamp NULL DEFAULT NULL,
  `password_reset_token` varchar(100) DEFAULT NULL,
  `password_reset_expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `deleted_at` timestamp NULL DEFAULT NULL COMMENT 'Soft delete',
  `auth_provider` enum('email','google','apple') DEFAULT 'email' COMMENT 'Kayıt yöntemi',
  `district` varchar(100) DEFAULT NULL COMMENT 'İlçe adı',
  `admin_created_by` int(10) UNSIGNED DEFAULT NULL COMMENT 'Admini oluşturan superadmin',
  `admin_can_withdraw` tinyint(1) DEFAULT 1 COMMENT 'Çekim yapabilir mi',
  `age` int(10) UNSIGNED DEFAULT NULL COMMENT 'Kullanıcı yaşı'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `users`
--

INSERT INTO `users` (`id`, `type`, `email`, `password_hash`, `google_id`, `apple_id`, `gender`, `nickname`, `country_id`, `city_id`, `district_id`, `credits`, `is_online`, `is_verified`, `is_banned`, `ban_reason`, `last_online_at`, `email_verified_at`, `email_verification_token`, `email_verification_expires_at`, `password_reset_token`, `password_reset_expires_at`, `created_at`, `updated_at`, `deleted_at`, `auth_provider`, `district`, `admin_created_by`, `admin_can_withdraw`, `age`) VALUES
(1, 'superadmin', 'superadmin@site.com', '$2y$10$TqMKcp0AkYTJ2uotHxK1jOIoZZ6Vcb.kapWWyaunI6HfDpmxgoXnS', NULL, NULL, 'male', 'SuperAdmin', NULL, NULL, NULL, 1123, 0, 0, 0, NULL, '2025-12-22 07:23:16', NULL, NULL, NULL, NULL, NULL, '2025-12-21 12:44:47', '2025-12-22 07:23:16', NULL, 'email', NULL, NULL, 1, NULL),
(2, 'admin', 'admin@site.com', '$2y$10$TqMKcp0AkYTJ2uotHxK1jOIoZZ6Vcb.kapWWyaunI6HfDpmxgoXnS', NULL, NULL, 'male', 'Admin1', NULL, NULL, NULL, 0, 0, 0, 0, NULL, '2025-12-22 07:04:03', NULL, NULL, NULL, NULL, NULL, '2025-12-21 12:44:47', '2025-12-22 07:04:03', NULL, 'email', NULL, NULL, 1, NULL),
(3, 'bot', 'bot_1766327547_8815@datingtp.bot', NULL, NULL, NULL, 'female', 'testbot', 1, 1, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-21 14:32:27', '2025-12-22 09:54:23', NULL, 'email', 'fghfghf', NULL, 1, 19),
(5, 'bot', 'bot_1766330444_5306@datingtp.bot', NULL, NULL, NULL, 'female', 'test3', 1, 2, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-21 15:20:44', '2025-12-21 15:20:44', NULL, 'email', 'asdasds', NULL, 1, 25),
(6, 'customer', 'kalk@gmail.com', '$2y$12$dXTPYBg2AqiSl93EqNZ7YeAlhljj/M.HZldC607v9enWBDMCX0dgm', NULL, NULL, 'male', 'testt', 1, 75, NULL, 20, 1, 0, 0, NULL, '2025-12-22 09:55:33', NULL, '130ab6b32b84cf45ff173f3e70cd3ea80cde1766160dbba9e0fa2195efadd51b', '2025-12-23 09:44:18', NULL, NULL, '2025-12-22 09:44:18', '2025-12-22 09:55:33', NULL, 'email', NULL, NULL, 1, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_media`
--

CREATE TABLE `user_media` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `type` enum('photo','video','audio','story','video_message','audio_message') NOT NULL,
  `file_path` varchar(500) NOT NULL,
  `file_name` varchar(255) NOT NULL,
  `file_size` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Byte cinsinden',
  `mime_type` varchar(100) DEFAULT NULL,
  `is_profile_photo` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_media`
--

INSERT INTO `user_media` (`id`, `user_id`, `type`, `file_path`, `file_name`, `file_size`, `mime_type`, `is_profile_photo`, `sort_order`, `is_active`, `created_at`) VALUES
(1, 3, 'photo', 'bots/3/photo_1766339439.png', 'photo_1766339439.png', 0, NULL, 0, 0, 1, '2025-12-21 17:50:39'),
(3, 3, 'photo', 'bots/3/photo_1766340091.png', 'photo_1766340091.png', 0, NULL, 1, 0, 1, '2025-12-21 18:01:31');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_media_views`
--

CREATE TABLE `user_media_views` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `media_id` int(10) UNSIGNED NOT NULL,
  `view_type` enum('video','audio') NOT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_profiles`
--

CREATE TABLE `user_profiles` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `biography` text DEFAULT NULL COMMENT 'Biyografi yazısı',
  `interesting_story` text DEFAULT NULL COMMENT 'Başından geçen ilginç olay',
  `story_preview_limit` int(10) UNSIGNED NOT NULL DEFAULT 350 COMMENT 'İlk N karakter ücretsiz',
  `profile_photo` varchar(500) DEFAULT NULL,
  `video_call_file` varchar(500) DEFAULT NULL COMMENT 'Görüntülü arama videosu',
  `audio_call_file` varchar(500) DEFAULT NULL COMMENT 'Sesli arama ses dosyası',
  `admin_withdrawal_limit` int(10) UNSIGNED DEFAULT 1000 COMMENT 'Çekim için gerekli minimum kredi',
  `admin_min_message_length` int(10) UNSIGNED DEFAULT 10 COMMENT 'Minimum mesaj karakter sayısı',
  `admin_total_credits_earned` int(10) UNSIGNED DEFAULT 0 COMMENT 'Toplam kazandırılan kredi',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `story_preview_length` int(11) DEFAULT 350 COMMENT 'Ücretsiz görünen karakter sayısı',
  `has_video_call` tinyint(1) DEFAULT 0 COMMENT 'Görüntülü arama dosyası var mı',
  `has_audio_call` tinyint(1) DEFAULT 0 COMMENT 'Sesli arama dosyası var mı',
  `birth_date` date DEFAULT NULL COMMENT 'Doğum tarihi'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_profiles`
--

INSERT INTO `user_profiles` (`id`, `user_id`, `biography`, `interesting_story`, `story_preview_limit`, `profile_photo`, `video_call_file`, `audio_call_file`, `admin_withdrawal_limit`, `admin_min_message_length`, `admin_total_credits_earned`, `created_at`, `updated_at`, `story_preview_length`, `has_video_call`, `has_audio_call`, `birth_date`) VALUES
(1, 5, 'sdfsdfsdf', 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 350, NULL, NULL, NULL, 1000, 10, 0, '2025-12-21 15:20:44', '2025-12-21 15:20:44', 350, 0, 0, NULL),
(2, 3, 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 350, NULL, NULL, NULL, 1000, 10, 0, '2025-12-21 18:29:07', '2025-12-22 09:54:23', 350, 0, 0, NULL),
(3, 6, NULL, NULL, 350, NULL, NULL, NULL, 1000, 10, 0, '2025-12-22 09:44:18', '2025-12-22 09:44:18', 350, 0, 0, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_swipes`
--

CREATE TABLE `user_swipes` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL COMMENT 'Swipe yapan',
  `target_id` int(10) UNSIGNED NOT NULL COMMENT 'Swipe yapılan',
  `swipe_type` enum('like','dislike','super_like') NOT NULL,
  `credits_spent` int(10) UNSIGNED DEFAULT 0 COMMENT 'Harcanan kredi',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_admin_performance_summary`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_admin_performance_summary` (
`admin_id` int(10) unsigned
,`nickname` varchar(50)
,`today_credits` decimal(32,0)
,`week_credits` decimal(32,0)
,`month_credits` decimal(32,0)
,`total_credits` decimal(32,0)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_daily_stats`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_daily_stats` (
`date` date
,`new_customers` bigint(21)
,`new_bots` bigint(21)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_online_admins`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_online_admins` (
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_settings_categories`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_settings_categories` (
`category` varchar(50)
,`category_label` varchar(50)
,`display_order` int(2)
);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `withdrawal_requests`
--

CREATE TABLE `withdrawal_requests` (
  `id` int(10) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` varchar(3) NOT NULL DEFAULT 'TRY',
  `credits_withdrawn` int(10) UNSIGNED NOT NULL,
  `method` enum('iban','crypto') NOT NULL,
  `account_info` text NOT NULL COMMENT 'IBAN veya cüzdan adresi',
  `status` enum('pending','approved','rejected','completed') NOT NULL DEFAULT 'pending',
  `rejection_reason` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `processed_at` timestamp NULL DEFAULT NULL,
  `processed_by` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `withdrawal_requests`
--

INSERT INTO `withdrawal_requests` (`id`, `admin_id`, `amount`, `currency`, `credits_withdrawn`, `method`, `account_info`, `status`, `rejection_reason`, `created_at`, `processed_at`, `processed_by`) VALUES
(1, 2, 120.00, 'TRY', 1200, 'iban', '{\"bank_name\":\"Test  Bank\",\"iban\":\"TR120006248121314553277185\",\"account_holder\":\"Test Test\"}', 'approved', NULL, '2025-12-22 07:22:51', '2025-12-22 07:55:32', 1),
(2, 2, 120.00, 'TRY', 1200, 'iban', '{\"bank_name\":\"test bank\",\"iban\":\"TR120006248121314553277185\",\"account_holder\":\"test bank\"}', 'approved', NULL, '2025-12-22 08:02:51', '2025-12-22 08:03:15', 1);

--
-- Dökümü yapılmış tablolar için indeksler
--

--
-- Tablo için indeksler `activity_logs`
--
ALTER TABLE `activity_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_action` (`action`),
  ADD KEY `idx_created` (`created_at` DESC);

--
-- Tablo için indeksler `admin_credit_stats`
--
ALTER TABLE `admin_credit_stats`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_admin` (`admin_id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_date` (`created_at`),
  ADD KEY `idx_admin_date` (`admin_id`,`created_at`),
  ADD KEY `bot_id` (`bot_id`);

--
-- Tablo için indeksler `admin_notes`
--
ALTER TABLE `admin_notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_admin` (`admin_id`),
  ADD KEY `idx_created` (`created_at` DESC);

--
-- Tablo için indeksler `admin_online_status`
--
ALTER TABLE `admin_online_status`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `admin_id` (`admin_id`),
  ADD KEY `current_conversation_id` (`current_conversation_id`);

--
-- Tablo için indeksler `admin_performance`
--
ALTER TABLE `admin_performance`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_perf` (`admin_id`,`date`),
  ADD KEY `idx_admin` (`admin_id`),
  ADD KEY `idx_date` (`date`);

--
-- Tablo için indeksler `admin_withdrawal_limits`
--
ALTER TABLE `admin_withdrawal_limits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `admin_id` (`admin_id`);

--
-- Tablo için indeksler `ad_views`
--
ALTER TABLE `ad_views`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_date` (`user_id`,`view_date`);

--
-- Tablo için indeksler `bot_call_blocks`
--
ALTER TABLE `bot_call_blocks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_bot_customer_type` (`bot_id`,`customer_id`,`call_type`),
  ADD KEY `idx_customer_bot` (`customer_id`,`bot_id`);

--
-- Tablo için indeksler `bot_call_history`
--
ALTER TABLE `bot_call_history`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_call` (`customer_id`,`bot_id`,`call_type`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_bot` (`bot_id`);

--
-- Tablo için indeksler `bot_media`
--
ALTER TABLE `bot_media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_bot_media_type` (`bot_id`,`media_type`);

--
-- Tablo için indeksler `bot_media_views`
--
ALTER TABLE `bot_media_views`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_view` (`customer_id`,`bot_id`,`media_id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_bot` (`bot_id`),
  ADD KEY `media_id` (`media_id`);

--
-- Tablo için indeksler `bot_sent_messages`
--
ALTER TABLE `bot_sent_messages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_bot_customer_media` (`bot_id`,`customer_id`,`media_id`),
  ADD KEY `idx_bot_customer` (`bot_id`,`customer_id`),
  ADD KEY `customer_id` (`customer_id`),
  ADD KEY `media_id` (`media_id`);

--
-- Tablo için indeksler `cities`
--
ALTER TABLE `cities`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_country` (`country_id`),
  ADD KEY `idx_active` (`is_active`);

--
-- Tablo için indeksler `conversations`
--
ALTER TABLE `conversations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_conversation` (`user1_id`,`user2_id`),
  ADD KEY `idx_user1` (`user1_id`),
  ADD KEY `idx_user2` (`user2_id`),
  ADD KEY `idx_last_message` (`last_message_at` DESC);

--
-- Tablo için indeksler `conversation_locks`
--
ALTER TABLE `conversation_locks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `conversation_id` (`conversation_id`),
  ADD KEY `admin_id` (`admin_id`);

--
-- Tablo için indeksler `countries`
--
ALTER TABLE `countries`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_code` (`code`);

--
-- Tablo için indeksler `credit_packages`
--
ALTER TABLE `credit_packages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_sort` (`sort_order`);

--
-- Tablo için indeksler `credit_prices`
--
ALTER TABLE `credit_prices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `action_key` (`action_key`);

--
-- Tablo için indeksler `credit_transactions`
--
ALTER TABLE `credit_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_action` (`action`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `idx_credit_tx_admin` (`admin_id`),
  ADD KEY `idx_credit_tx_package` (`package_id`);

--
-- Tablo için indeksler `customer_notes`
--
ALTER TABLE `customer_notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_admin` (`admin_id`);

--
-- Tablo için indeksler `customer_stories`
--
ALTER TABLE `customer_stories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_expires` (`expires_at`),
  ADD KEY `admin_id` (`admin_id`);

--
-- Tablo için indeksler `districts`
--
ALTER TABLE `districts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_city` (`city_id`),
  ADD KEY `idx_active` (`is_active`);

--
-- Tablo için indeksler `error_logs`
--
ALTER TABLE `error_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_level` (`level`),
  ADD KEY `idx_created` (`created_at` DESC);

--
-- Tablo için indeksler `favorites`
--
ALTER TABLE `favorites`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_favorite` (`user_id`,`favorite_user_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `favorite_user_id` (`favorite_user_id`);

--
-- Tablo için indeksler `gifts`
--
ALTER TABLE `gifts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_sort` (`sort_order`),
  ADD KEY `gift_item_id` (`gift_item_id`);

--
-- Tablo için indeksler `gift_items`
--
ALTER TABLE `gift_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_gift_items_active` (`is_active`,`sort_order`),
  ADD KEY `idx_gift_items_category` (`category`,`is_active`);

--
-- Tablo için indeksler `languages`
--
ALTER TABLE `languages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `code` (`code`);

--
-- Tablo için indeksler `likes`
--
ALTER TABLE `likes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_like` (`liker_id`,`liked_id`),
  ADD KEY `idx_liker` (`liker_id`),
  ADD KEY `idx_liked` (`liked_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `sent_by_admin_id` (`sent_by_admin_id`);

--
-- Tablo için indeksler `matches`
--
ALTER TABLE `matches`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_match` (`user1_id`,`user2_id`),
  ADD KEY `idx_user1` (`user1_id`),
  ADD KEY `idx_user2` (`user2_id`);

--
-- Tablo için indeksler `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_conversation` (`conversation_id`),
  ADD KEY `idx_sender` (`sender_id`),
  ADD KEY `idx_receiver` (`receiver_id`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `idx_read` (`is_read`),
  ADD KEY `idx_admin` (`sent_by_admin_id`),
  ADD KEY `gift_id` (`gift_id`),
  ADD KEY `idx_admin_assigned` (`admin_assigned_id`);

--
-- Tablo için indeksler `message_queue`
--
ALTER TABLE `message_queue`
  ADD PRIMARY KEY (`id`),
  ADD KEY `bot_id` (`bot_id`),
  ADD KEY `customer_id` (`customer_id`),
  ADD KEY `idx_queue_status` (`status`);

--
-- Tablo için indeksler `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_read` (`is_read`),
  ADD KEY `idx_created` (`created_at` DESC);

--
-- Tablo için indeksler `purchases`
--
ALTER TABLE `purchases`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `transaction_id` (`transaction_id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_platform` (`platform`),
  ADD KEY `idx_transaction` (`transaction_id`),
  ADD KEY `package_id` (`package_id`);

--
-- Tablo için indeksler `push_tokens`
--
ALTER TABLE `push_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_token` (`token`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_active` (`is_active`);

--
-- Tablo için indeksler `refresh_tokens`
--
ALTER TABLE `refresh_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_token` (`token`),
  ADD KEY `idx_expires` (`expires_at`);

--
-- Tablo için indeksler `sent_gifts`
--
ALTER TABLE `sent_gifts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sender` (`sender_id`),
  ADD KEY `idx_receiver` (`receiver_id`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `gift_id` (`gift_id`),
  ADD KEY `message_id` (`message_id`),
  ADD KEY `sent_by_admin_id` (`sent_by_admin_id`);

--
-- Tablo için indeksler `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`);

--
-- Tablo için indeksler `settings_audit_log`
--
ALTER TABLE `settings_audit_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_setting_key` (`setting_key`),
  ADD KEY `idx_changed_by` (`changed_by`),
  ADD KEY `idx_changed_at` (`changed_at`);

--
-- Tablo için indeksler `stories`
--
ALTER TABLE `stories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_expires` (`expires_at`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `reviewed_by` (`reviewed_by`);

--
-- Tablo için indeksler `story_views`
--
ALTER TABLE `story_views`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_view` (`story_id`,`viewer_id`),
  ADD KEY `viewer_id` (`viewer_id`);

--
-- Tablo için indeksler `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `setting_key` (`setting_key`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_setting_key` (`setting_key`);

--
-- Tablo için indeksler `translations`
--
ALTER TABLE `translations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_trans` (`language_code`,`translation_key`),
  ADD KEY `idx_language` (`language_code`),
  ADD KEY `idx_key` (`translation_key`);

--
-- Tablo için indeksler `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nickname` (`nickname`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `google_id` (`google_id`),
  ADD UNIQUE KEY `apple_id` (`apple_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_gender` (`gender`),
  ADD KEY `idx_country` (`country_id`),
  ADD KEY `idx_city` (`city_id`),
  ADD KEY `idx_district` (`district_id`),
  ADD KEY `idx_online` (`is_online`),
  ADD KEY `idx_verified` (`is_verified`),
  ADD KEY `idx_banned` (`is_banned`),
  ADD KEY `idx_created` (`created_at`),
  ADD KEY `idx_google` (`google_id`),
  ADD KEY `idx_apple` (`apple_id`),
  ADD KEY `idx_users_google` (`google_id`),
  ADD KEY `idx_users_apple` (`apple_id`),
  ADD KEY `idx_users_location` (`country_id`,`city_id`),
  ADD KEY `idx_users_age` (`age`);

--
-- Tablo için indeksler `user_media`
--
ALTER TABLE `user_media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_profile_photo` (`is_profile_photo`),
  ADD KEY `idx_active` (`is_active`);

--
-- Tablo için indeksler `user_media_views`
--
ALTER TABLE `user_media_views`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_media` (`user_id`,`media_id`),
  ADD KEY `bot_id` (`bot_id`),
  ADD KEY `media_id` (`media_id`);

--
-- Tablo için indeksler `user_profiles`
--
ALTER TABLE `user_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Tablo için indeksler `user_swipes`
--
ALTER TABLE `user_swipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_swipe` (`user_id`,`target_id`),
  ADD KEY `idx_target` (`target_id`);

--
-- Tablo için indeksler `withdrawal_requests`
--
ALTER TABLE `withdrawal_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_admin` (`admin_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `processed_by` (`processed_by`);

--
-- Dökümü yapılmış tablolar için AUTO_INCREMENT değeri
--

--
-- Tablo için AUTO_INCREMENT değeri `activity_logs`
--
ALTER TABLE `activity_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `admin_credit_stats`
--
ALTER TABLE `admin_credit_stats`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `admin_notes`
--
ALTER TABLE `admin_notes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `admin_online_status`
--
ALTER TABLE `admin_online_status`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `admin_performance`
--
ALTER TABLE `admin_performance`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `admin_withdrawal_limits`
--
ALTER TABLE `admin_withdrawal_limits`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `ad_views`
--
ALTER TABLE `ad_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `bot_call_blocks`
--
ALTER TABLE `bot_call_blocks`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `bot_call_history`
--
ALTER TABLE `bot_call_history`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `bot_media`
--
ALTER TABLE `bot_media`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `bot_media_views`
--
ALTER TABLE `bot_media_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `bot_sent_messages`
--
ALTER TABLE `bot_sent_messages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `cities`
--
ALTER TABLE `cities`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=82;

--
-- Tablo için AUTO_INCREMENT değeri `conversations`
--
ALTER TABLE `conversations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `conversation_locks`
--
ALTER TABLE `conversation_locks`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `countries`
--
ALTER TABLE `countries`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `credit_packages`
--
ALTER TABLE `credit_packages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Tablo için AUTO_INCREMENT değeri `credit_prices`
--
ALTER TABLE `credit_prices`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- Tablo için AUTO_INCREMENT değeri `credit_transactions`
--
ALTER TABLE `credit_transactions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `customer_notes`
--
ALTER TABLE `customer_notes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `customer_stories`
--
ALTER TABLE `customer_stories`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `districts`
--
ALTER TABLE `districts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `error_logs`
--
ALTER TABLE `error_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `favorites`
--
ALTER TABLE `favorites`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `gifts`
--
ALTER TABLE `gifts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `gift_items`
--
ALTER TABLE `gift_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- Tablo için AUTO_INCREMENT değeri `languages`
--
ALTER TABLE `languages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- Tablo için AUTO_INCREMENT değeri `likes`
--
ALTER TABLE `likes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `matches`
--
ALTER TABLE `matches`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `message_queue`
--
ALTER TABLE `message_queue`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `purchases`
--
ALTER TABLE `purchases`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `push_tokens`
--
ALTER TABLE `push_tokens`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `refresh_tokens`
--
ALTER TABLE `refresh_tokens`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `sent_gifts`
--
ALTER TABLE `sent_gifts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `settings`
--
ALTER TABLE `settings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- Tablo için AUTO_INCREMENT değeri `settings_audit_log`
--
ALTER TABLE `settings_audit_log`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `stories`
--
ALTER TABLE `stories`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `story_views`
--
ALTER TABLE `story_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `system_settings`
--
ALTER TABLE `system_settings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=46;

--
-- Tablo için AUTO_INCREMENT değeri `translations`
--
ALTER TABLE `translations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=325;

--
-- Tablo için AUTO_INCREMENT değeri `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `user_media`
--
ALTER TABLE `user_media`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Tablo için AUTO_INCREMENT değeri `user_media_views`
--
ALTER TABLE `user_media_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `user_profiles`
--
ALTER TABLE `user_profiles`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Tablo için AUTO_INCREMENT değeri `user_swipes`
--
ALTER TABLE `user_swipes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `withdrawal_requests`
--
ALTER TABLE `withdrawal_requests`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_admin_performance_summary`
--
DROP TABLE IF EXISTS `v_admin_performance_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_kufxbb11sw`@`localhost` SQL SECURITY DEFINER VIEW `v_admin_performance_summary`  AS SELECT `u`.`id` AS `admin_id`, `u`.`nickname` AS `nickname`, coalesce(sum(case when `ap`.`date` = curdate() then `ap`.`credits_earned` end),0) AS `today_credits`, coalesce(sum(case when `ap`.`date` >= curdate() - interval 7 day then `ap`.`credits_earned` end),0) AS `week_credits`, coalesce(sum(case when `ap`.`date` >= curdate() - interval 30 day then `ap`.`credits_earned` end),0) AS `month_credits`, coalesce(sum(`ap`.`credits_earned`),0) AS `total_credits` FROM (`users` `u` left join `admin_performance` `ap` on(`u`.`id` = `ap`.`admin_id`)) WHERE `u`.`type` in ('admin','superadmin') GROUP BY `u`.`id`, `u`.`nickname` ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_daily_stats`
--
DROP TABLE IF EXISTS `v_daily_stats`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_kufxbb11sw`@`localhost` SQL SECURITY DEFINER VIEW `v_daily_stats`  AS SELECT cast(`users`.`created_at` as date) AS `date`, count(case when `users`.`type` = 'customer' then 1 end) AS `new_customers`, count(case when `users`.`type` = 'bot' then 1 end) AS `new_bots` FROM `users` WHERE `users`.`created_at` >= curdate() - interval 30 day GROUP BY cast(`users`.`created_at` as date) ORDER BY cast(`users`.`created_at` as date) DESC ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_online_admins`
--
DROP TABLE IF EXISTS `v_online_admins`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_kufxbb11sw`@`localhost` SQL SECURITY DEFINER VIEW `v_online_admins`  AS SELECT `u`.`id` AS `id`, `u`.`nickname` AS `nickname`, `u`.`last_online_at` AS `last_online_at`, (select count(0) from `message_queue` `mq` where `mq`.`assigned_admin_id` = `u`.`id` and `mq`.`status` = 'assigned') AS `active_chats` FROM `users` AS `u` WHERE `u`.`type` in ('admin','superadmin') AND `u`.`is_online` = 1 AND `u`.`is_banned` = 0 ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_settings_categories`
--
DROP TABLE IF EXISTS `v_settings_categories`;

CREATE ALGORITHM=UNDEFINED DEFINER=`cpses_ku87lzhldm`@`localhost` SQL SECURITY DEFINER VIEW `v_settings_categories`  AS SELECT DISTINCT `system_settings`.`category` AS `category`, CASE `category_label` WHEN 'message_send_costs' THEN 'Mesaj Gönderim Maliyetleri' WHEN 'message_read_costs' THEN 'Mesaj Okuma Maliyetleri' WHEN 'call_costs' THEN 'Arama Maliyetleri' WHEN 'profile_costs' THEN 'Profil Maliyetleri' WHEN 'social_costs' THEN 'Sosyal Etkileşim Maliyetleri' WHEN 'gift_costs' THEN 'Hediye Ayarları' WHEN 'ad_settings' THEN 'Reklam Ayarları' WHEN 'bonus_settings' THEN 'Bonus Ayarları' WHEN 'general' THEN 'Genel Ayarlar' ELSE `system_settings`.`category` AS `end` END FROM `system_settings` ORDER BY CASE `system_settings`.`category` WHEN 'message_send_costs' THEN 1 WHEN 'message_read_costs' THEN 2 WHEN 'call_costs' THEN 3 WHEN 'profile_costs' THEN 4 WHEN 'social_costs' THEN 5 WHEN 'gift_costs' THEN 6 WHEN 'ad_settings' THEN 7 WHEN 'bonus_settings' THEN 8 WHEN 'general' THEN 9 ELSE 99 END ASC ;

--
-- Dökümü yapılmış tablolar için kısıtlamalar
--

--
-- Tablo kısıtlamaları `activity_logs`
--
ALTER TABLE `activity_logs`
  ADD CONSTRAINT `activity_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `admin_credit_stats`
--
ALTER TABLE `admin_credit_stats`
  ADD CONSTRAINT `admin_credit_stats_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `admin_credit_stats_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `admin_credit_stats_ibfk_3` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `admin_notes`
--
ALTER TABLE `admin_notes`
  ADD CONSTRAINT `admin_notes_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `admin_notes_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `admin_online_status`
--
ALTER TABLE `admin_online_status`
  ADD CONSTRAINT `admin_online_status_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `admin_online_status_ibfk_2` FOREIGN KEY (`current_conversation_id`) REFERENCES `conversations` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `admin_performance`
--
ALTER TABLE `admin_performance`
  ADD CONSTRAINT `admin_performance_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `admin_withdrawal_limits`
--
ALTER TABLE `admin_withdrawal_limits`
  ADD CONSTRAINT `admin_withdrawal_limits_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `ad_views`
--
ALTER TABLE `ad_views`
  ADD CONSTRAINT `ad_views_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `bot_call_blocks`
--
ALTER TABLE `bot_call_blocks`
  ADD CONSTRAINT `bot_call_blocks_ibfk_1` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_call_blocks_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `bot_call_history`
--
ALTER TABLE `bot_call_history`
  ADD CONSTRAINT `bot_call_history_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_call_history_ibfk_2` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `bot_media`
--
ALTER TABLE `bot_media`
  ADD CONSTRAINT `bot_media_ibfk_1` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `bot_media_views`
--
ALTER TABLE `bot_media_views`
  ADD CONSTRAINT `bot_media_views_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_media_views_ibfk_2` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_media_views_ibfk_3` FOREIGN KEY (`media_id`) REFERENCES `user_media` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `bot_sent_messages`
--
ALTER TABLE `bot_sent_messages`
  ADD CONSTRAINT `bot_sent_messages_ibfk_1` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_sent_messages_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bot_sent_messages_ibfk_3` FOREIGN KEY (`media_id`) REFERENCES `bot_media` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `cities`
--
ALTER TABLE `cities`
  ADD CONSTRAINT `cities_ibfk_1` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `conversations`
--
ALTER TABLE `conversations`
  ADD CONSTRAINT `conversations_ibfk_1` FOREIGN KEY (`user1_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `conversations_ibfk_2` FOREIGN KEY (`user2_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `conversation_locks`
--
ALTER TABLE `conversation_locks`
  ADD CONSTRAINT `conversation_locks_ibfk_1` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `conversation_locks_ibfk_2` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `credit_transactions`
--
ALTER TABLE `credit_transactions`
  ADD CONSTRAINT `credit_transactions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `customer_notes`
--
ALTER TABLE `customer_notes`
  ADD CONSTRAINT `customer_notes_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_notes_ibfk_2` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `customer_stories`
--
ALTER TABLE `customer_stories`
  ADD CONSTRAINT `customer_stories_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `customer_stories_ibfk_2` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `districts`
--
ALTER TABLE `districts`
  ADD CONSTRAINT `districts_ibfk_1` FOREIGN KEY (`city_id`) REFERENCES `cities` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `favorites`
--
ALTER TABLE `favorites`
  ADD CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`favorite_user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `gifts`
--
ALTER TABLE `gifts`
  ADD CONSTRAINT `gifts_ibfk_1` FOREIGN KEY (`gift_item_id`) REFERENCES `gift_items` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `likes`
--
ALTER TABLE `likes`
  ADD CONSTRAINT `likes_ibfk_1` FOREIGN KEY (`liker_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `likes_ibfk_2` FOREIGN KEY (`liked_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `likes_ibfk_3` FOREIGN KEY (`sent_by_admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `matches`
--
ALTER TABLE `matches`
  ADD CONSTRAINT `matches_ibfk_1` FOREIGN KEY (`user1_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `matches_ibfk_2` FOREIGN KEY (`user2_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`conversation_id`) REFERENCES `conversations` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_3` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_4` FOREIGN KEY (`sent_by_admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `messages_ibfk_5` FOREIGN KEY (`gift_id`) REFERENCES `gifts` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `message_queue`
--
ALTER TABLE `message_queue`
  ADD CONSTRAINT `message_queue_ibfk_1` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `message_queue_ibfk_2` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `purchases`
--
ALTER TABLE `purchases`
  ADD CONSTRAINT `purchases_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchases_ibfk_2` FOREIGN KEY (`package_id`) REFERENCES `credit_packages` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `push_tokens`
--
ALTER TABLE `push_tokens`
  ADD CONSTRAINT `push_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `refresh_tokens`
--
ALTER TABLE `refresh_tokens`
  ADD CONSTRAINT `refresh_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `sent_gifts`
--
ALTER TABLE `sent_gifts`
  ADD CONSTRAINT `sent_gifts_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sent_gifts_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sent_gifts_ibfk_3` FOREIGN KEY (`gift_id`) REFERENCES `gifts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `sent_gifts_ibfk_4` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `sent_gifts_ibfk_5` FOREIGN KEY (`sent_by_admin_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `stories`
--
ALTER TABLE `stories`
  ADD CONSTRAINT `stories_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stories_ibfk_2` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `story_views`
--
ALTER TABLE `story_views`
  ADD CONSTRAINT `story_views_ibfk_1` FOREIGN KEY (`story_id`) REFERENCES `customer_stories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `story_views_ibfk_2` FOREIGN KEY (`viewer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_ibfk_1` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `users_ibfk_2` FOREIGN KEY (`city_id`) REFERENCES `cities` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `users_ibfk_3` FOREIGN KEY (`district_id`) REFERENCES `districts` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `user_media`
--
ALTER TABLE `user_media`
  ADD CONSTRAINT `user_media_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `user_media_views`
--
ALTER TABLE `user_media_views`
  ADD CONSTRAINT `user_media_views_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_media_views_ibfk_2` FOREIGN KEY (`bot_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_media_views_ibfk_3` FOREIGN KEY (`media_id`) REFERENCES `bot_media` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `user_profiles`
--
ALTER TABLE `user_profiles`
  ADD CONSTRAINT `user_profiles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `user_swipes`
--
ALTER TABLE `user_swipes`
  ADD CONSTRAINT `user_swipes_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_swipes_ibfk_2` FOREIGN KEY (`target_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `withdrawal_requests`
--
ALTER TABLE `withdrawal_requests`
  ADD CONSTRAINT `withdrawal_requests_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `withdrawal_requests_ibfk_2` FOREIGN KEY (`processed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
