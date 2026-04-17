-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Anamakine: localhost:3306
-- Üretim Zamanı: 24 Oca 2026, 19:56:07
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
CREATE DEFINER=`root`@`localhost` FUNCTION `haversine_distance` (`lat1` DECIMAL(10,8), `lng1` DECIMAL(11,8), `lat2` DECIMAL(10,8), `lng2` DECIMAL(11,8)) RETURNS DECIMAL(10,2) DETERMINISTIC BEGIN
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
(1, NULL, 'register', 'User registered via email', '88.242.134.42', 'Dart/3.9 (dart:io)', '2025-12-22 09:44:18'),
(2, 7, 'register', 'User registered via email', '88.242.134.42', 'Dart/3.9 (dart:io)', '2026-01-05 14:10:39'),
(3, 7, 'login', 'User logged in', '88.238.55.236', 'Dart/3.9 (dart:io)', '2026-01-07 11:20:33'),
(4, 7, 'login', 'User logged in', '88.238.55.236', 'Dart/3.10 (dart:io)', '2026-01-07 18:39:47'),
(5, 7, 'login', 'User logged in', '88.238.55.236', 'Dart/3.10 (dart:io)', '2026-01-07 23:36:59'),
(6, 7, 'login', 'User logged in', '88.238.55.236', 'Dart/3.9 (dart:io)', '2026-01-11 22:01:58'),
(7, 7, 'login', 'User logged in', '88.242.131.230', 'Dart/3.9 (dart:io)', '2026-01-14 19:31:59'),
(8, 7, 'login', 'User logged in', '88.242.131.230', 'Dart/3.9 (dart:io)', '2026-01-15 12:38:35'),
(9, 7, 'login', 'User logged in', '88.242.131.230', 'Dart/3.9 (dart:io)', '2026-01-15 23:14:49'),
(10, 10, 'register', 'User registered via email', '88.242.131.230', 'Dart/3.9 (dart:io)', '2026-01-16 12:21:42'),
(11, NULL, 'register', 'User registered via email', '88.228.37.209', 'Dart/3.9 (dart:io)', '2026-01-16 12:45:19'),
(12, 7, 'login', 'User logged in', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-16 13:01:19'),
(13, 10, 'login', 'User logged in', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-16 13:36:24'),
(14, 10, 'logout', 'User logged out', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-16 13:39:59'),
(15, 7, 'login', 'User logged in', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-17 17:34:55'),
(16, 7, 'login', 'User logged in', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-19 15:54:57'),
(17, 7, 'logout', 'User logged out', '88.242.131.230', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-19 15:59:36'),
(18, NULL, 'login', 'User logged in', '88.226.43.215', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '2026-01-19 16:38:50'),
(19, NULL, 'login', 'User logged in', '88.226.43.215', 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.6 Mobile/15E148 Safari/604.1', '2026-01-19 16:41:36'),
(20, 7, 'login', 'User logged in', '88.238.53.246', 'Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Mobile Safari/537.36', '2026-01-20 02:44:09'),
(21, 7, 'login', 'User logged in', '88.238.53.246', 'Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Mobile Safari/537.36', '2026-01-20 04:42:24'),
(22, 7, 'logout', 'User logged out', '88.238.53.246', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-21 02:05:50'),
(23, 12, 'register', 'User registered via email', '88.238.53.246', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '2026-01-21 02:07:30'),
(24, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-22 13:00:10'),
(25, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-22 14:20:44'),
(26, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-22 14:55:17'),
(27, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-22 15:08:00'),
(28, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 04:48:54'),
(29, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 05:18:39'),
(30, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 05:53:46'),
(31, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 05:56:16'),
(32, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 06:21:50'),
(33, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 08:38:18'),
(34, 7, 'login', 'User logged in', '88.238.53.246', 'Dart/3.9 (dart:io)', '2026-01-23 10:27:37'),
(35, 7, 'login', 'User logged in', '31.143.64.216', 'Dart/3.9 (dart:io)', '2026-01-23 13:48:28'),
(36, 1, 'login', 'User logged in', '88.225.168.89', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '2026-01-23 20:14:00'),
(37, 1, 'logout', 'User logged out', '88.225.168.89', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '2026-01-23 20:15:27'),
(38, 2, 'login', 'User logged in', '88.225.168.89', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '2026-01-23 20:17:57'),
(39, 2, 'login', 'User logged in', '88.225.168.89', 'Dart/3.9 (dart:io)', '2026-01-23 20:20:35'),
(40, 2, 'login', 'User logged in', '88.225.168.89', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '2026-01-23 22:00:52'),
(41, 14, 'register', 'User registered via email', '5.24.116.237', 'Dart/3.9 (dart:io)', '2026-01-24 05:07:15'),
(42, 14, 'logout', 'User logged out', '141.95.53.116', 'Dart/3.9 (dart:io)', '2026-01-24 10:39:41'),
(43, 7, 'login', 'User logged in', '141.95.53.116', 'Dart/3.9 (dart:io)', '2026-01-24 10:40:39');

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
(1, 1, 1, '2026-01-24 10:40:17', NULL, 0, '2026-01-23 21:34:58', '2026-01-24 10:40:17'),
(2, 2, 0, '2026-01-20 18:59:11', NULL, 0, NULL, '2026-01-20 18:59:11');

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
  `bot_id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `call_type` enum('video','audio') NOT NULL,
  `first_call_at` timestamp NULL DEFAULT current_timestamp(),
  `is_blocked` tinyint(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `bot_call_blocks`
--

INSERT INTO `bot_call_blocks` (`id`, `bot_id`, `customer_id`, `call_type`, `first_call_at`, `is_blocked`) VALUES
(84, 9, 12, 'audio', '2026-01-21 04:53:00', 1),
(85, 9, 7, 'video', '2026-01-22 15:10:47', 1),
(86, 9, 2, 'audio', '2026-01-23 20:53:44', 1),
(87, 8, 2, 'audio', '2026-01-23 20:54:49', 1),
(88, 8, 2, 'video', '2026-01-23 20:55:31', 1),
(89, 5, 2, 'audio', '2026-01-23 20:58:31', 1),
(90, 5, 2, 'video', '2026-01-23 21:00:16', 1),
(91, 3, 2, 'video', '2026-01-23 21:01:30', 1),
(92, 3, 2, 'audio', '2026-01-23 21:02:44', 1),
(93, 9, 2, 'video', '2026-01-23 21:08:10', 1),
(94, 13, 2, 'video', '2026-01-23 21:24:28', 1),
(95, 13, 2, 'audio', '2026-01-23 21:25:33', 1);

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
  `media_id` int(10) UNSIGNED DEFAULT NULL,
  `start_cost` int(11) DEFAULT NULL,
  `per_minute_cost` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `bot_call_history`
--

INSERT INTO `bot_call_history` (`id`, `customer_id`, `bot_id`, `call_type`, `duration_seconds`, `credits_spent`, `media_id`, `start_cost`, `per_minute_cost`, `created_at`) VALUES
(1, 6, 3, 'video', 48, 15, 9, 10, 5, '2025-12-28 21:43:59'),
(2, 6, 3, 'audio', 58, 8, 8, 5, 3, '2025-12-28 21:44:35'),
(3, 6, 3, 'audio', 47, 8, 8, 5, 3, '2025-12-28 21:44:36'),
(4, 6, 3, 'video', 35, 15, 9, 10, 5, '2025-12-28 21:44:54'),
(5, 6, 3, 'video', 70, 20, 9, 10, 5, '2025-12-28 21:44:55'),
(6, 7, 3, 'video', 82, 20, 9, 10, 5, '2026-01-14 19:34:31'),
(7, 7, 3, 'video', 79, 20, 9, 10, 5, '2026-01-14 19:34:32'),
(8, 7, 3, 'video', 48, 15, 9, 10, 5, '2026-01-14 19:34:49'),
(9, 7, 3, 'video', 68, 20, 9, 10, 5, '2026-01-14 19:34:50'),
(10, 7, 3, 'video', 117, 20, 9, 10, 5, '2026-01-15 14:10:03'),
(11, 7, 3, 'video', 104, 20, 9, 10, 5, '2026-01-15 14:10:04'),
(12, 11, 9, 'video', 70, 20, 24, 10, 5, '2026-01-16 12:47:24'),
(13, 7, 8, 'audio', 35, 8, 19, 5, 3, '2026-01-17 23:27:35'),
(14, 7, 8, 'audio', 69, 11, 19, 5, 3, '2026-01-17 23:27:35'),
(15, 7, 8, 'video', 47, 15, 18, 10, 5, '2026-01-17 23:27:46'),
(16, 7, 8, 'video', 111, 20, 18, 10, 5, '2026-01-17 23:27:47'),
(17, 7, 9, 'audio', 96, 11, 25, 5, 3, '2026-01-18 02:43:54'),
(18, 7, 9, 'audio', 46, 8, 25, 5, 3, '2026-01-18 02:43:54'),
(19, 11, 9, 'video', 119, 20, 24, 10, 5, '2026-01-19 16:51:26'),
(20, 11, 9, 'video', 44, 15, 24, 10, 5, '2026-01-19 16:51:27'),
(21, 11, 9, 'video', 65, 20, 24, 10, 5, '2026-01-19 16:52:02'),
(22, 11, 9, 'video', 86, 20, 24, 10, 5, '2026-01-19 16:52:03'),
(23, 11, 9, 'video', 32, 15, 24, 10, 5, '2026-01-19 16:52:24'),
(24, 11, 9, 'video', 32, 15, 24, 10, 5, '2026-01-19 16:52:24'),
(25, 11, 8, 'video', 104, 20, 18, 10, 5, '2026-01-19 16:53:16'),
(26, 11, 8, 'video', 32, 15, 18, 10, 5, '2026-01-19 16:53:17'),
(27, 11, 8, 'audio', 110, 11, 19, 5, 3, '2026-01-19 16:53:34'),
(28, 11, 8, 'audio', 56, 8, 19, 5, 3, '2026-01-19 16:53:35'),
(29, 11, 8, 'video', 96, 20, 18, 10, 5, '2026-01-19 16:56:42'),
(30, 11, 8, 'video', 86, 20, 18, 10, 5, '2026-01-19 16:56:42'),
(31, 11, 5, 'audio', 120, 11, 14, 5, 3, '2026-01-19 17:05:59'),
(32, 11, 8, 'video', 119, 20, 18, 10, 5, '2026-01-19 17:06:03'),
(33, 11, 3, 'video', 91, 20, 9, 10, 5, '2026-01-19 17:06:05'),
(34, 11, 3, 'audio', 106, 11, 8, 5, 3, '2026-01-19 17:06:08'),
(35, 11, 9, 'audio', 54, 8, 25, 5, 3, '2026-01-19 17:06:11'),
(36, 11, 8, 'video', 108, 20, 18, 10, 5, '2026-01-19 17:06:14'),
(37, 11, 9, 'video', 79, 20, 24, 10, 5, '2026-01-19 17:06:54'),
(38, 11, 9, 'video', 51, 15, 24, 10, 5, '2026-01-19 17:06:55'),
(39, 11, 9, 'video', 114, 20, 24, 10, 5, '2026-01-19 17:08:42'),
(40, 11, 9, 'video', 67, 20, 24, 10, 5, '2026-01-19 17:08:43'),
(41, 11, 9, 'audio', 37, 8, 25, 5, 3, '2026-01-19 17:09:20'),
(42, 11, 9, 'audio', 62, 11, 25, 5, 3, '2026-01-19 17:09:20'),
(43, 11, 8, 'video', 40, 15, 18, 10, 5, '2026-01-19 17:11:55'),
(44, 11, 8, 'video', 52, 15, 18, 10, 5, '2026-01-19 17:11:56'),
(45, 11, 5, 'video', 93, 20, 17, 10, 5, '2026-01-19 17:25:07'),
(46, 11, 5, 'video', 79, 20, 17, 10, 5, '2026-01-19 17:25:07'),
(47, 11, 9, 'audio', 115, 11, 25, 5, 3, '2026-01-19 17:26:00'),
(48, 11, 9, 'audio', 85, 11, 25, 5, 3, '2026-01-19 17:26:00'),
(49, 7, 9, 'video', 87, 20, 24, 10, 5, '2026-01-20 04:45:34'),
(50, 7, 9, 'video', 80, 20, 24, 10, 5, '2026-01-20 04:45:34'),
(51, 7, 8, 'video', 51, 15, 18, 10, 5, '2026-01-20 04:45:46'),
(52, 7, 8, 'video', 50, 15, 18, 10, 5, '2026-01-20 04:45:46'),
(53, 7, 8, 'video', 50, 15, 18, 10, 5, '2026-01-20 05:14:22'),
(54, 7, 8, 'video', 47, 15, 18, 10, 5, '2026-01-20 05:14:22'),
(55, 7, 8, 'video', 80, 20, 18, 10, 5, '2026-01-20 05:14:48'),
(56, 7, 8, 'video', 56, 15, 18, 10, 5, '2026-01-20 05:14:48'),
(57, 7, 8, 'video', 68, 20, 18, 10, 5, '2026-01-20 05:14:56'),
(58, 7, 8, 'video', 46, 15, 18, 10, 5, '2026-01-20 05:14:56'),
(59, 7, 8, 'video', 75, 20, 18, 10, 5, '2026-01-20 05:18:52'),
(60, 7, 8, 'video', 50, 15, 18, 10, 5, '2026-01-20 05:18:53'),
(61, 7, 8, 'video', 78, 20, 18, 10, 5, '2026-01-20 05:19:35'),
(62, 7, 8, 'video', 77, 20, 18, 10, 5, '2026-01-20 05:19:35'),
(63, 7, 9, 'audio', 54, 8, 25, 5, 3, '2026-01-20 05:31:24'),
(64, 7, 9, 'audio', 71, 11, 25, 5, 3, '2026-01-20 05:31:24'),
(65, 7, 9, 'audio', 52, 8, 25, 5, 3, '2026-01-20 05:31:50'),
(66, 7, 9, 'audio', 95, 11, 25, 5, 3, '2026-01-20 05:31:51'),
(67, 7, 8, 'video', 61, 20, 18, 10, 5, '2026-01-20 05:32:05'),
(68, 7, 8, 'video', 108, 20, 18, 10, 5, '2026-01-20 05:32:05'),
(69, 7, 9, 'audio', 99, 11, 25, 5, 3, '2026-01-20 05:54:41'),
(70, 7, 9, 'audio', 43, 8, 25, 5, 3, '2026-01-20 05:54:41'),
(71, 7, 9, 'audio', 33, 8, 25, 5, 3, '2026-01-20 05:55:06'),
(72, 7, 9, 'audio', 109, 11, 25, 5, 3, '2026-01-20 05:55:06'),
(73, 7, 8, 'audio', 36, 8, 19, 5, 3, '2026-01-20 05:55:56'),
(74, 7, 8, 'audio', 52, 8, 19, 5, 3, '2026-01-20 05:55:57'),
(75, 12, 8, 'video', 69, 20, 18, 10, 5, '2026-01-21 02:09:24'),
(76, 12, 9, 'video', 60, 15, 24, 10, 5, '2026-01-21 02:13:15'),
(77, 12, 8, 'video', 36, 15, 18, 10, 5, '2026-01-21 02:21:08'),
(78, 12, 9, 'video', 39, 15, 24, 10, 5, '2026-01-21 03:18:23'),
(79, 12, 9, 'video', 117, 20, 24, 10, 5, '2026-01-21 03:18:23'),
(80, 12, 9, 'video', 51, 15, 24, 10, 5, '2026-01-21 03:20:27'),
(81, 12, 9, 'video', 43, 15, 24, 10, 5, '2026-01-21 03:20:28'),
(82, 12, 9, 'video', 45, 15, 24, 10, 5, '2026-01-21 03:34:48'),
(83, 12, 9, 'video', 63, 20, 24, 10, 5, '2026-01-21 03:34:49'),
(84, 12, 8, 'video', 109, 20, 18, 10, 5, '2026-01-21 03:35:40'),
(85, 12, 8, 'video', 105, 20, 18, 10, 5, '2026-01-21 03:35:40'),
(86, 12, 8, 'audio', 77, 11, 19, 5, 3, '2026-01-21 04:43:46'),
(87, 12, 8, 'audio', 63, 11, 19, 5, 3, '2026-01-21 04:43:46'),
(88, 12, 8, 'audio', 67, 11, 19, 5, 3, '2026-01-21 04:47:47'),
(89, 12, 8, 'audio', 71, 11, 19, 5, 3, '2026-01-21 04:47:48'),
(90, 12, 9, 'audio', 32, 8, 25, 5, 3, '2026-01-21 04:51:26'),
(91, 12, 9, 'audio', 66, 11, 25, 5, 3, '2026-01-21 04:51:26'),
(92, 12, 9, 'audio', 50, 8, 25, 5, 3, '2026-01-21 04:52:52'),
(93, 12, 9, 'audio', 39, 8, 25, 5, 3, '2026-01-21 04:52:53'),
(94, 7, 9, 'video', 115, 20, 24, 10, 5, '2026-01-22 15:10:30'),
(95, 7, 9, 'video', 58, 15, 24, 10, 5, '2026-01-22 15:10:31'),
(96, 2, 9, 'audio', 92, 11, 25, 5, 3, '2026-01-23 20:53:22'),
(97, 2, 9, 'audio', 113, 11, 25, 5, 3, '2026-01-23 20:53:23'),
(98, 2, 9, 'video', 54, 15, 24, 10, 5, '2026-01-23 20:53:55'),
(99, 2, 9, 'video', 78, 20, 24, 10, 5, '2026-01-23 20:53:55'),
(100, 2, 8, 'audio', 111, 11, 19, 5, 3, '2026-01-23 20:54:28'),
(101, 2, 8, 'audio', 32, 8, 19, 5, 3, '2026-01-23 20:54:28'),
(102, 2, 8, 'video', 30, 15, 18, 10, 5, '2026-01-23 20:55:03'),
(103, 2, 8, 'video', 55, 15, 18, 10, 5, '2026-01-23 20:55:03'),
(104, 2, 5, 'audio', 111, 11, 14, 5, 3, '2026-01-23 20:58:10'),
(105, 2, 5, 'audio', 56, 8, 14, 5, 3, '2026-01-23 20:58:10'),
(106, 2, 5, 'video', 58, 15, 17, 10, 5, '2026-01-23 20:59:59'),
(107, 2, 5, 'video', 32, 15, 17, 10, 5, '2026-01-23 20:59:59'),
(108, 2, 3, 'video', 78, 20, 9, 10, 5, '2026-01-23 21:00:50'),
(109, 2, 3, 'video', 81, 20, 9, 10, 5, '2026-01-23 21:00:50'),
(110, 2, 3, 'audio', 109, 11, 8, 5, 3, '2026-01-23 21:02:22'),
(111, 2, 3, 'audio', 30, 8, 8, 5, 3, '2026-01-23 21:02:23'),
(112, 2, 9, 'video', 72, 20, 24, 10, 5, '2026-01-23 21:08:05'),
(113, 2, 9, 'video', 107, 20, 24, 10, 5, '2026-01-23 21:08:06'),
(114, 2, 13, 'video', 119, 20, 35, 10, 5, '2026-01-23 21:24:13'),
(115, 2, 13, 'video', 111, 20, 35, 10, 5, '2026-01-23 21:24:13'),
(116, 2, 13, 'audio', 91, 11, 34, 5, 3, '2026-01-23 21:25:11'),
(117, 2, 13, 'audio', 92, 11, 34, 5, 3, '2026-01-23 21:25:12'),
(118, 14, 13, 'video', 0, 10, 35, 10, 5, '2026-01-24 05:11:53');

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
(1, 1, 'story', 'bots/1/story/story_1766330492_147.png', 5, '2025-12-21 18:21:32'),
(3, 3, 'story', 'bots/3/story/story_1766334888_562.png', 5, '2025-12-21 19:34:48'),
(7, 3, 'story', 'bots/3/story/story_1766489525_303.mp4', 3, '2025-12-23 14:32:05'),
(8, 3, 'audio', 'bots/3/audio/audio_1766844803_372.mp3', 11, '2025-12-27 17:13:23'),
(9, 3, 'video', 'bots/3/video/video_1766844854_798.mp4', 27, '2025-12-27 17:14:14'),
(10, 3, 'photo_message', 'bots/3/photo_message/photo_message_1768563942_112.png', 0, '2026-01-16 14:45:42'),
(11, 3, 'video_message', 'bots/3/video_message/video_message_1768564023_613.mp4', 0, '2026-01-16 14:47:03'),
(12, 5, 'photo_message', 'bots/5/photo_message/photo_message_1768564202_848.png', 0, '2026-01-16 14:50:02'),
(13, 5, 'story', 'bots/5/story/story_1768564216_747.png', 7, '2026-01-16 14:50:16'),
(14, 5, 'audio', 'bots/5/audio/audio_1768564267_389.mp3', 3, '2026-01-16 14:51:07'),
(15, 5, 'audio_message', 'bots/5/audio_message/audio_message_1768564273_836.mp3', 0, '2026-01-16 14:51:13'),
(16, 5, 'video_message', 'bots/5/video_message/video_message_1768564360_613.mp4', 0, '2026-01-16 14:52:40'),
(17, 5, 'video', 'bots/5/video/video_1768564371_378.mp4', 4, '2026-01-16 14:52:51'),
(18, 8, 'video', 'bots/8/video/video_1768564496_956.mp4', 30, '2026-01-16 14:54:56'),
(19, 8, 'audio', 'bots/8/audio/audio_1768564501_983.mp3', 12, '2026-01-16 14:55:01'),
(20, 8, 'photo_message', 'bots/8/photo_message/photo_message_1768564507_803.png', 0, '2026-01-16 14:55:07'),
(21, 8, 'video_message', 'bots/8/video_message/video_message_1768564515_915.mp4', 0, '2026-01-16 14:55:15'),
(22, 8, 'audio_message', 'bots/8/audio_message/audio_message_1768564520_374.mp3', 0, '2026-01-16 14:55:20'),
(23, 8, 'story', 'bots/8/story/story_1768564527_859.png', 6, '2026-01-16 14:55:27'),
(24, 9, 'video', 'bots/9/video/video_1768564637_729.mp4', 26, '2026-01-16 14:57:17'),
(25, 9, 'audio', 'bots/9/audio/audio_1768564643_860.mp3', 21, '2026-01-16 14:57:23'),
(27, 9, 'video_message', 'bots/9/video_message/video_message_1768564669_167.mp4', 0, '2026-01-16 14:57:49'),
(28, 9, 'audio_message', 'bots/9/audio_message/audio_message_1768564675_805.mp3', 0, '2026-01-16 14:57:55'),
(30, 9, 'photo_message', 'bots/9/photo_message/photo_message_1768566224_207.png', 0, '2026-01-16 15:23:44'),
(31, 9, 'photo_message', 'bots/9/photo_message/photo_message_1768566235_438.png', 0, '2026-01-16 15:23:55'),
(32, 9, 'story', 'bots/9/story/story_1768566255_931.png', 13, '2026-01-16 15:24:15'),
(33, 8, 'photo_message', 'bots/8/photo_message/photo_message_1768566271_236.png', 0, '2026-01-16 15:24:31'),
(34, 13, 'audio', 'bots/13/audio/audio_1769203116_142.mp3', 2, '2026-01-24 00:18:36'),
(35, 13, 'video', 'bots/13/video/video_1769203220_247.mp4', 3, '2026-01-24 00:20:20'),
(36, 13, 'photo_message', 'bots/13/photo_message/photo_message_1769203255_740.jpg', 0, '2026-01-24 00:20:55'),
(37, 13, 'video_message', 'bots/13/video_message/video_message_1769203307_717.mp4', 0, '2026-01-24 00:21:47'),
(38, 13, 'audio_message', 'bots/13/audio_message/audio_message_1769203324_862.mp3', 0, '2026-01-24 00:22:04'),
(39, 13, 'story', 'bots/13/story/story_1769203338_455.mp4', 4, '2026-01-24 00:22:18');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bot_media_views`
--

CREATE TABLE `bot_media_views` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `media_id` int(10) UNSIGNED NOT NULL,
  `viewer_id` int(10) UNSIGNED NOT NULL,
  `view_type` enum('photo','video','audio','video_message','audio_message') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `viewed_at` timestamp NULL DEFAULT current_timestamp()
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

--
-- Tablo döküm verisi `conversations`
--

INSERT INTO `conversations` (`id`, `user1_id`, `user2_id`, `last_message_id`, `last_message_at`, `last_message_preview`, `user1_unread_count`, `user2_unread_count`, `created_at`, `updated_at`) VALUES
(3, 3, 7, 1240, '2026-01-24 16:30:01', 'Where have you been? Come chat with me!', 2, 0, '2026-01-06 12:52:46', '2026-01-24 16:30:01'),
(5, 5, 7, NULL, '2026-01-24 15:45:01', 'Hey! You haven\'t been around for a while, I missed you 🥺', 0, 0, '2026-01-07 11:12:50', '2026-01-24 15:45:01'),
(6, 5, 10, NULL, '2026-01-23 04:11:39', 'Hey, uzun zamandır görüşemedik 😊', 0, 0, '2026-01-16 12:25:01', '2026-01-23 04:11:39'),
(7, 3, 10, NULL, '2026-01-23 04:11:42', 'Seninle konuşmak istiyorum 💬', 0, 0, '2026-01-16 12:40:02', '2026-01-23 04:11:42'),
(11, 9, 7, NULL, '2026-01-18 01:10:01', 'Selam yakışıklı, nasılsın? 😍', 0, 0, '2026-01-16 13:00:02', '2026-01-18 01:10:01'),
(14, 9, 10, NULL, '2026-01-23 04:11:42', 'Selam yakışıklı, neredesin? 😍', 0, 0, '2026-01-16 16:45:01', '2026-01-23 04:11:42'),
(15, 8, 10, NULL, '2026-01-17 02:00:01', 'Merhaba, nasılsın? Seni özledim 💕', 0, 0, '2026-01-16 17:00:02', '2026-01-17 02:00:01'),
(16, 8, 7, NULL, '2026-01-17 21:05:01', 'Merhaba, tanışmak ister misin?', 0, 0, '2026-01-16 18:45:01', '2026-01-17 21:05:01'),
(17, 7, 8, 1238, '2026-01-24 15:30:01', 'Where have you been? Come chat with me!', 0, 0, '2026-01-17 21:26:53', '2026-01-24 15:30:01'),
(19, 7, 9, NULL, '2026-01-24 16:00:01', 'Where have you been? Come chat with me!', 0, 0, '2026-01-18 02:43:50', '2026-01-24 16:00:01'),
(20, 7, 10, NULL, NULL, NULL, 0, 0, '2026-01-18 19:40:21', '2026-01-18 19:40:21'),
(21, 9, 12, 849, '2026-01-21 22:30:02', 'Merhaba, nasılsın? Seni özledim 💕', 3, 0, '2026-01-21 02:10:02', '2026-01-21 22:30:02'),
(22, 5, 12, NULL, '2026-01-23 04:11:42', 'Selam! Bugün nasıl geçiyor?', 0, 0, '2026-01-21 02:15:01', '2026-01-23 04:11:42'),
(23, 8, 12, 851, '2026-01-21 22:15:01', 'Ne yapıyorsun? Merak ettim...', 1, 0, '2026-01-21 02:25:02', '2026-01-21 22:15:01'),
(24, 3, 12, NULL, '2026-01-21 22:00:01', 'Seninle konuşmak istiyorum 💬', 0, 0, '2026-01-21 03:50:02', '2026-01-21 22:00:01'),
(26, 2, 8, 1177, '2026-01-23 21:49:02', 'heyyyyyyyyhyyyy', 0, 5, '2026-01-23 20:34:20', '2026-01-23 21:49:02'),
(27, 2, 5, 1181, '2026-01-23 22:02:39', 'heyyy', 0, 4, '2026-01-23 20:35:06', '2026-01-23 22:02:39'),
(28, 2, 9, 1168, '2026-01-23 21:34:13', 'hey', 0, 2, '2026-01-23 20:49:56', '2026-01-23 21:34:13'),
(29, 1, 2, 1152, '2026-01-23 21:09:57', 'ne amk ne ne', 2, 0, '2026-01-23 20:50:55', '2026-01-23 21:09:57'),
(30, 2, 13, 1171, '2026-01-23 21:34:56', 'mayday', 0, 7, '2026-01-23 21:28:04', '2026-01-23 21:34:56'),
(31, 13, 7, NULL, '2026-01-24 05:00:01', 'Seninle konuşmak istiyorum 💬', 0, 0, '2026-01-23 22:15:02', '2026-01-24 05:00:01'),
(32, 9, 14, NULL, '2026-01-24 16:00:02', 'Ne yapıyorsun? Merak ettim...', 0, 0, '2026-01-24 05:10:01', '2026-01-24 16:00:02'),
(33, 3, 14, NULL, '2026-01-24 16:45:02', 'Ne yapıyorsun? Merak ettim...', 0, 0, '2026-01-24 05:30:01', '2026-01-24 16:45:02'),
(34, 8, 14, NULL, '2026-01-24 16:30:03', 'Selam yakışıklı, neredesin? 😍', 0, 0, '2026-01-24 08:15:02', '2026-01-24 16:30:03'),
(35, 5, 14, 1217, '2026-01-24 10:10:01', 'Selam, nasılsın? 😊', 1, 0, '2026-01-24 08:30:02', '2026-01-24 10:10:01'),
(36, 13, 14, NULL, '2026-01-24 16:15:02', 'Merhaba, nasılsın? Seni özledim 💕', 0, 0, '2026-01-24 08:40:02', '2026-01-24 16:15:02'),
(37, 7, 13, 1242, '2026-01-24 14:45:01', 'Hey! You haven\'t been around for a while, I missed you 🥺', 0, 0, '2026-01-24 10:45:09', '2026-01-24 14:45:01'),
(38, 15, 7, NULL, '2026-01-24 16:45:01', 'Where have you been? Come chat with me!', 0, 0, '2026-01-24 16:45:01', '2026-01-24 16:45:01');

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
  `name_tr` varchar(100) DEFAULT NULL,
  `name_en` varchar(100) NOT NULL,
  `name_ar` varchar(100) DEFAULT NULL,
  `code` varchar(3) NOT NULL COMMENT 'ISO 3166-1 alpha-3',
  `phone_code` varchar(10) DEFAULT NULL,
  `latitude` decimal(10,8) NOT NULL DEFAULT 0.00000000,
  `longitude` decimal(11,8) NOT NULL DEFAULT 0.00000000,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `sort_order` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `countries`
--

INSERT INTO `countries` (`id`, `name`, `name_tr`, `name_en`, `name_ar`, `code`, `phone_code`, `latitude`, `longitude`, `is_active`, `created_at`, `sort_order`) VALUES
(1, 'Türkiye', 'Türkiye', 'Turkey', NULL, 'TUR', '+90', 39.00000000, 35.00000000, 1, '2025-12-21 10:18:53', 1),
(2, 'Almanya', 'Almanya', 'Germany', NULL, 'DEU', '+49', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 2),
(3, 'Hollanda', 'Hollanda', 'Netherlands', NULL, 'NLD', '+31', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 3),
(4, 'Fransa', 'Fransa', 'France', NULL, 'FRA', '+33', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 4),
(5, 'İngiltere', 'İngiltere', 'United Kingdom', NULL, 'GBR', '+44', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 5),
(6, 'Amerika', 'Amerika', 'United States', NULL, 'USA', '+1', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 6),
(7, 'Avusturya', 'Avusturya', 'Austria', NULL, 'AUT', '+43', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 7),
(8, 'Belçika', 'Belçika', 'Belgium', NULL, 'BEL', '+32', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 8),
(9, 'İsviçre', 'İsviçre', 'Switzerland', NULL, 'CHE', '+41', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 9),
(10, 'İsveç', 'İsveç', 'Sweden', NULL, 'SWE', '+46', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 10),
(11, 'Norveç', 'Norveç', 'Norway', NULL, 'NOR', '+47', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 11),
(12, 'Danimarka', 'Danimarka', 'Denmark', NULL, 'DNK', '+45', 0.00000000, 0.00000000, 1, '2026-01-06 12:13:54', 12);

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
(36, 7, 10, 20, 'bonus', 'welcome_bonus', NULL, NULL, NULL, '2026-01-05 14:10:38', NULL, NULL),
(37, 7, -1, 19, 'spend', 'send_message', NULL, NULL, 10, '2026-01-06 12:52:55', NULL, NULL),
(38, 7, -10, 9, 'spend', 'add_biography', NULL, NULL, NULL, '2026-01-07 23:37:52', NULL, NULL),
(39, 7, -1, 8, 'spend', 'send_message', NULL, NULL, 141, '2026-01-11 15:29:18', NULL, NULL),
(40, 7, -5, 3, 'spend', 'photo_upload', NULL, NULL, 5, '2026-01-12 00:35:06', NULL, NULL),
(41, 7, 1000, 1003, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-14 19:34:27', NULL, NULL),
(42, 7, -20, 983, 'spend', 'video_call', NULL, NULL, 6, '2026-01-14 19:34:31', NULL, NULL),
(43, 7, -20, 963, 'spend', 'video_call', NULL, NULL, 7, '2026-01-14 19:34:32', NULL, NULL),
(44, 7, -15, 948, 'spend', 'video_call', NULL, NULL, 8, '2026-01-14 19:34:49', NULL, NULL),
(45, 7, -20, 928, 'spend', 'video_call', NULL, NULL, 9, '2026-01-14 19:34:50', NULL, NULL),
(46, 7, -20, 858, 'spend', 'story_upload', NULL, NULL, 1, '2026-01-14 19:39:34', NULL, NULL),
(47, 7, -20, 838, 'spend', 'story_upload', NULL, NULL, 2, '2026-01-14 19:43:26', NULL, NULL),
(48, 7, -20, 818, 'spend', 'story_upload', NULL, NULL, 3, '2026-01-14 19:43:44', NULL, NULL),
(49, 7, -5, 763, 'spend', 'photo_upload', NULL, NULL, 6, '2026-01-15 12:38:53', NULL, NULL),
(50, 7, -5, 758, 'spend', 'photo_upload', NULL, NULL, 7, '2026-01-15 12:47:04', NULL, NULL),
(51, 7, -50, 558, 'spend', 'highlight_profile', NULL, NULL, NULL, '2026-01-15 13:20:31', NULL, NULL),
(52, 7, -20, 538, 'spend', 'video_call', NULL, NULL, 10, '2026-01-15 14:10:03', NULL, NULL),
(53, 7, -20, 518, 'spend', 'video_call', NULL, NULL, 11, '2026-01-15 14:10:04', NULL, NULL),
(54, 10, 10, 20, 'bonus', 'welcome_bonus', NULL, NULL, NULL, '2026-01-16 12:21:42', NULL, NULL),
(57, 7, -8, 510, 'spend', 'audio_call', NULL, NULL, 13, '2026-01-17 23:27:35', NULL, NULL),
(58, 7, -11, 499, 'spend', 'audio_call', NULL, NULL, 14, '2026-01-17 23:27:35', NULL, NULL),
(59, 7, -15, 484, 'spend', 'video_call', NULL, NULL, 15, '2026-01-17 23:27:46', NULL, NULL),
(60, 7, -20, 464, 'spend', 'video_call', NULL, NULL, 16, '2026-01-17 23:27:47', NULL, NULL),
(61, 7, -11, 453, 'spend', 'audio_call', NULL, NULL, 17, '2026-01-18 02:43:54', NULL, NULL),
(62, 7, -8, 445, 'spend', 'audio_call', NULL, NULL, 18, '2026-01-18 02:43:54', NULL, NULL),
(103, 7, -10, 435, 'spend', 'add_biography', NULL, NULL, NULL, '2026-01-20 04:12:02', NULL, NULL),
(104, 7, -10, 425, 'spend', 'add_biography', NULL, NULL, NULL, '2026-01-20 04:16:27', NULL, NULL),
(105, 7, -20, 405, 'spend', 'video_call', NULL, NULL, 49, '2026-01-20 04:45:34', NULL, NULL),
(106, 7, -20, 385, 'spend', 'video_call', NULL, NULL, 50, '2026-01-20 04:45:34', NULL, NULL),
(107, 7, -15, 370, 'spend', 'video_call', NULL, NULL, 51, '2026-01-20 04:45:46', NULL, NULL),
(108, 7, -15, 355, 'spend', 'video_call', NULL, NULL, 52, '2026-01-20 04:45:46', NULL, NULL),
(109, 7, -15, 340, 'spend', 'video_call', NULL, NULL, 53, '2026-01-20 05:14:22', NULL, NULL),
(110, 7, -15, 325, 'spend', 'video_call', NULL, NULL, 54, '2026-01-20 05:14:22', NULL, NULL),
(111, 7, -20, 305, 'spend', 'video_call', NULL, NULL, 55, '2026-01-20 05:14:48', NULL, NULL),
(112, 7, -15, 290, 'spend', 'video_call', NULL, NULL, 56, '2026-01-20 05:14:48', NULL, NULL),
(113, 7, -20, 270, 'spend', 'video_call', NULL, NULL, 57, '2026-01-20 05:14:56', NULL, NULL),
(114, 7, -15, 255, 'spend', 'video_call', NULL, NULL, 58, '2026-01-20 05:14:56', NULL, NULL),
(115, 7, -20, 235, 'spend', 'video_call', NULL, NULL, 59, '2026-01-20 05:18:52', NULL, NULL),
(116, 7, -15, 220, 'spend', 'video_call', NULL, NULL, 60, '2026-01-20 05:18:53', NULL, NULL),
(117, 7, -20, 200, 'spend', 'video_call', NULL, NULL, 61, '2026-01-20 05:19:35', NULL, NULL),
(118, 7, -20, 180, 'spend', 'video_call', NULL, NULL, 62, '2026-01-20 05:19:35', NULL, NULL),
(119, 7, -8, 172, 'spend', 'audio_call', NULL, NULL, 63, '2026-01-20 05:31:24', NULL, NULL),
(120, 7, -11, 161, 'spend', 'audio_call', NULL, NULL, 64, '2026-01-20 05:31:24', NULL, NULL),
(121, 7, -8, 153, 'spend', 'audio_call', NULL, NULL, 65, '2026-01-20 05:31:50', NULL, NULL),
(122, 7, -11, 142, 'spend', 'audio_call', NULL, NULL, 66, '2026-01-20 05:31:51', NULL, NULL),
(123, 7, -20, 122, 'spend', 'video_call', NULL, NULL, 67, '2026-01-20 05:32:05', NULL, NULL),
(124, 7, -20, 102, 'spend', 'video_call', NULL, NULL, 68, '2026-01-20 05:32:05', NULL, NULL),
(125, 7, -11, 91, 'spend', 'audio_call', NULL, NULL, 69, '2026-01-20 05:54:41', NULL, NULL),
(126, 7, -8, 83, 'spend', 'audio_call', NULL, NULL, 70, '2026-01-20 05:54:41', NULL, NULL),
(127, 7, -8, 75, 'spend', 'audio_call', NULL, NULL, 71, '2026-01-20 05:55:06', NULL, NULL),
(128, 7, -11, 64, 'spend', 'audio_call', NULL, NULL, 72, '2026-01-20 05:55:06', NULL, NULL),
(129, 7, -8, 56, 'spend', 'audio_call', NULL, NULL, 73, '2026-01-20 05:55:56', NULL, NULL),
(130, 7, -8, 48, 'spend', 'audio_call', NULL, NULL, 74, '2026-01-20 05:55:57', NULL, NULL),
(133, 12, 10, 20, 'bonus', 'welcome_bonus', NULL, NULL, NULL, '2026-01-21 02:07:30', NULL, NULL),
(134, 12, -20, 0, 'spend', 'video_call', NULL, NULL, 75, '2026-01-21 02:09:24', NULL, NULL),
(135, 12, 500, 500, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-21 02:11:32', NULL, NULL),
(136, 12, 500, 1000, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-21 02:12:38', NULL, NULL),
(137, 12, -15, 985, 'spend', 'video_call', NULL, NULL, 76, '2026-01-21 02:13:15', NULL, NULL),
(138, 12, -15, 970, 'spend', 'video_call', NULL, NULL, 77, '2026-01-21 02:21:08', NULL, NULL),
(139, 12, -1, 969, 'spend', 'send_message', NULL, NULL, 829, '2026-01-21 02:22:52', NULL, NULL),
(140, 12, -1, 968, 'spend', 'send_message', NULL, NULL, 830, '2026-01-21 02:23:03', NULL, NULL),
(141, 12, -15, 953, 'spend', 'video_call', NULL, NULL, 78, '2026-01-21 03:18:23', NULL, NULL),
(142, 12, -20, 933, 'spend', 'video_call', NULL, NULL, 79, '2026-01-21 03:18:23', NULL, NULL),
(143, 12, -15, 918, 'spend', 'video_call', NULL, NULL, 80, '2026-01-21 03:20:27', NULL, NULL),
(144, 12, -15, 903, 'spend', 'video_call', NULL, NULL, 81, '2026-01-21 03:20:28', NULL, NULL),
(145, 12, -15, 888, 'spend', 'video_call', NULL, NULL, 82, '2026-01-21 03:34:48', NULL, NULL),
(146, 12, -20, 868, 'spend', 'video_call', NULL, NULL, 83, '2026-01-21 03:34:49', NULL, NULL),
(147, 12, -20, 848, 'spend', 'video_call', NULL, NULL, 84, '2026-01-21 03:35:40', NULL, NULL),
(148, 12, -20, 828, 'spend', 'video_call', NULL, NULL, 85, '2026-01-21 03:35:40', NULL, NULL),
(149, 12, -105, 723, 'spend', 'send_gift', NULL, NULL, 1, '2026-01-21 04:07:00', NULL, NULL),
(150, 12, -1, 722, 'spend', 'send_message', NULL, NULL, 849, '2026-01-21 04:07:16', NULL, NULL),
(151, 12, -1, 721, 'spend', 'send_message', NULL, NULL, 850, '2026-01-21 04:07:31', NULL, NULL),
(152, 12, -105, 616, 'spend', 'send_gift', NULL, NULL, 2, '2026-01-21 04:07:49', NULL, NULL),
(153, 12, -3, 613, 'spend', 'view_bot_story', NULL, NULL, 1, '2026-01-21 04:42:15', NULL, NULL),
(154, 12, -3, 610, 'spend', 'view_bot_story', NULL, NULL, 32, '2026-01-21 04:43:12', NULL, NULL),
(155, 12, -3, 607, 'spend', 'view_bot_story', NULL, NULL, 32, '2026-01-21 04:43:22', NULL, NULL),
(156, 12, -3, 604, 'spend', 'view_bot_story', NULL, NULL, 23, '2026-01-21 04:43:26', NULL, NULL),
(157, 12, -11, 593, 'spend', 'audio_call', NULL, NULL, 86, '2026-01-21 04:43:46', NULL, NULL),
(158, 12, -11, 582, 'spend', 'audio_call', NULL, NULL, 87, '2026-01-21 04:43:46', NULL, NULL),
(159, 12, -11, 571, 'spend', 'audio_call', NULL, NULL, 88, '2026-01-21 04:47:47', NULL, NULL),
(160, 12, -11, 560, 'spend', 'audio_call', NULL, NULL, 89, '2026-01-21 04:47:48', NULL, NULL),
(161, 12, -8, 552, 'spend', 'audio_call', NULL, NULL, 90, '2026-01-21 04:51:26', NULL, NULL),
(162, 12, -11, 541, 'spend', 'audio_call', NULL, NULL, 91, '2026-01-21 04:51:26', NULL, NULL),
(163, 12, -8, 533, 'spend', 'audio_call', NULL, NULL, 92, '2026-01-21 04:52:52', NULL, NULL),
(164, 12, -8, 525, 'spend', 'audio_call', NULL, NULL, 93, '2026-01-21 04:52:53', NULL, NULL),
(165, 12, -105, 420, 'spend', 'send_gift', NULL, NULL, 3, '2026-01-21 04:52:59', NULL, NULL),
(166, 12, -20, 400, 'spend', 'story_upload', NULL, NULL, 4, '2026-01-21 06:28:13', NULL, NULL),
(167, 7, -20, 28, 'spend', 'video_call', NULL, NULL, 94, '2026-01-22 15:10:30', NULL, NULL),
(168, 7, -15, 13, 'spend', 'video_call', NULL, NULL, 95, '2026-01-22 15:10:31', NULL, NULL),
(169, 2, 5000, 5000, 'earn', 'admin_gift', 'benden olsun', NULL, NULL, '2026-01-23 20:20:44', NULL, NULL),
(170, 2, -3, 4997, 'spend', 'view_bot_story', NULL, NULL, 32, '2026-01-23 20:22:12', NULL, NULL),
(171, 2, -3, 4994, 'spend', 'view_bot_story', NULL, NULL, 23, '2026-01-23 20:22:17', NULL, NULL),
(172, 2, -3, 4991, 'spend', 'view_bot_story', NULL, NULL, 13, '2026-01-23 20:22:20', NULL, NULL),
(173, 2, -3, 4988, 'spend', 'view_bot_story', NULL, NULL, 7, '2026-01-23 20:22:24', NULL, NULL),
(174, 2, -3, 4985, 'spend', 'view_bot_story', NULL, NULL, 3, '2026-01-23 20:22:29', NULL, NULL),
(175, 2, -3, 4982, 'spend', 'view_bot_story', NULL, NULL, 1, '2026-01-23 20:22:31', NULL, NULL),
(176, 2, -5, 4977, 'spend', 'photo_upload', NULL, NULL, 16, '2026-01-23 20:24:43', NULL, NULL),
(177, 2, -5, 4972, 'spend', 'photo_upload', NULL, NULL, 17, '2026-01-23 20:25:05', NULL, NULL),
(178, 2, -5, 4967, 'spend', 'photo_upload', NULL, NULL, 18, '2026-01-23 20:25:53', NULL, NULL),
(179, 2, -20, 4947, 'spend', 'story_upload', NULL, NULL, 5, '2026-01-23 20:27:38', NULL, NULL),
(180, 2, -20, 4927, 'spend', 'story_upload', NULL, NULL, 6, '2026-01-23 20:28:51', NULL, NULL),
(181, 2, -5, 4922, 'spend', 'photo_upload', NULL, NULL, 19, '2026-01-23 20:29:56', NULL, NULL),
(182, 2, -3, 4919, 'spend', 'view_bot_story', NULL, NULL, 32, '2026-01-23 20:30:28', NULL, NULL),
(183, 2, -3, 4916, 'spend', 'view_bot_story', NULL, NULL, 23, '2026-01-23 20:30:29', NULL, NULL),
(184, 2, -3, 4913, 'spend', 'view_bot_story', NULL, NULL, 13, '2026-01-23 20:30:34', NULL, NULL),
(185, 2, -1, 4912, 'spend', 'send_message', NULL, NULL, 1130, '2026-01-23 20:32:54', NULL, NULL),
(186, 2, -1, 4911, 'spend', 'send_message', NULL, NULL, 1132, '2026-01-23 20:34:25', NULL, NULL),
(187, 2, -1, 4910, 'spend', 'send_message', NULL, NULL, 1134, '2026-01-23 20:35:09', NULL, NULL),
(189, 2, -105, 4805, 'spend', 'send_gift', NULL, NULL, 5, '2026-01-23 20:37:34', NULL, NULL),
(190, 2, -105, 4700, 'spend', 'send_gift', NULL, NULL, 6, '2026-01-23 20:37:56', NULL, NULL),
(192, 2, -105, 4595, 'spend', 'send_gift', NULL, NULL, 8, '2026-01-23 20:38:24', NULL, NULL),
(193, 2, -105, 4490, 'spend', 'send_gift', NULL, NULL, 9, '2026-01-23 20:38:32', NULL, NULL),
(194, 2, -105, 4385, 'spend', 'send_gift', NULL, NULL, 10, '2026-01-23 20:38:45', NULL, NULL),
(195, 2, -1, 4384, 'spend', 'send_message', NULL, NULL, 1144, '2026-01-23 20:45:22', NULL, NULL),
(196, 2, -1, 4383, 'spend', 'send_message', NULL, NULL, 1147, '2026-01-23 20:46:47', NULL, NULL),
(198, 2, -105, 4278, 'spend', 'send_gift', NULL, NULL, 12, '2026-01-23 20:47:54', NULL, NULL),
(199, 2, -105, 4173, 'spend', 'send_gift', NULL, NULL, 13, '2026-01-23 20:48:33', NULL, NULL),
(200, 2, -1, 4172, 'spend', 'send_message', NULL, NULL, 1149, '2026-01-23 20:50:01', NULL, NULL),
(201, 2, 0, 4172, 'spend', 'send_message', NULL, NULL, 1150, '2026-01-23 20:50:58', NULL, NULL),
(202, 2, -11, 4161, 'spend', 'audio_call', NULL, NULL, 96, '2026-01-23 20:53:22', NULL, NULL),
(203, 2, -11, 4150, 'spend', 'audio_call', NULL, NULL, 97, '2026-01-23 20:53:23', NULL, NULL),
(204, 2, -15, 4135, 'spend', 'video_call', NULL, NULL, 98, '2026-01-23 20:53:55', NULL, NULL),
(205, 2, -20, 4115, 'spend', 'video_call', NULL, NULL, 99, '2026-01-23 20:53:55', NULL, NULL),
(206, 2, -11, 4104, 'spend', 'audio_call', NULL, NULL, 100, '2026-01-23 20:54:28', NULL, NULL),
(207, 2, -8, 4096, 'spend', 'audio_call', NULL, NULL, 101, '2026-01-23 20:54:28', NULL, NULL),
(208, 2, -15, 4081, 'spend', 'video_call', NULL, NULL, 102, '2026-01-23 20:55:03', NULL, NULL),
(209, 2, -15, 4066, 'spend', 'video_call', NULL, NULL, 103, '2026-01-23 20:55:03', NULL, NULL),
(210, 2, -105, 3961, 'spend', 'send_gift', NULL, NULL, 14, '2026-01-23 20:55:29', NULL, NULL),
(211, 2, -50, 3911, 'spend', 'highlight_profile', NULL, NULL, NULL, '2026-01-23 20:56:19', NULL, NULL),
(212, 2, -5, 3906, 'spend', 'photo_upload', NULL, NULL, 20, '2026-01-23 20:57:31', NULL, NULL),
(213, 2, -11, 3895, 'spend', 'audio_call', NULL, NULL, 104, '2026-01-23 20:58:10', NULL, NULL),
(214, 2, -8, 3887, 'spend', 'audio_call', NULL, NULL, 105, '2026-01-23 20:58:10', NULL, NULL),
(215, 2, -15, 3872, 'spend', 'video_call', NULL, NULL, 106, '2026-01-23 20:59:59', NULL, NULL),
(216, 2, -15, 3857, 'spend', 'video_call', NULL, NULL, 107, '2026-01-23 20:59:59', NULL, NULL),
(217, 2, -20, 3837, 'spend', 'video_call', NULL, NULL, 108, '2026-01-23 21:00:50', NULL, NULL),
(218, 2, -20, 3817, 'spend', 'video_call', NULL, NULL, 109, '2026-01-23 21:00:50', NULL, NULL),
(219, 2, -11, 3806, 'spend', 'audio_call', NULL, NULL, 110, '2026-01-23 21:02:22', NULL, NULL),
(220, 2, -8, 3798, 'spend', 'audio_call', NULL, NULL, 111, '2026-01-23 21:02:23', NULL, NULL),
(221, 2, -105, 3693, 'spend', 'send_gift', NULL, NULL, 15, '2026-01-23 21:02:40', NULL, NULL),
(222, 2, -20, 3673, 'spend', 'video_call', NULL, NULL, 112, '2026-01-23 21:08:05', NULL, NULL),
(223, 2, -20, 3653, 'spend', 'video_call', NULL, NULL, 113, '2026-01-23 21:08:06', NULL, NULL),
(224, 2, 0, 3653, 'spend', 'send_message', NULL, NULL, 1152, '2026-01-23 21:09:32', NULL, NULL),
(225, 2, -20, 3633, 'spend', 'video_call', NULL, NULL, 114, '2026-01-23 21:24:13', NULL, NULL),
(226, 2, -20, 3613, 'spend', 'video_call', NULL, NULL, 115, '2026-01-23 21:24:13', NULL, NULL),
(227, 2, -11, 3602, 'spend', 'audio_call', NULL, NULL, 116, '2026-01-23 21:25:11', NULL, NULL),
(228, 2, -11, 3591, 'spend', 'audio_call', NULL, NULL, 117, '2026-01-23 21:25:12', NULL, NULL),
(229, 2, -105, 3486, 'spend', 'send_gift', NULL, NULL, 16, '2026-01-23 21:27:21', NULL, NULL),
(230, 2, -1, 3485, 'spend', 'send_message', NULL, NULL, 1156, '2026-01-23 21:28:09', NULL, NULL),
(231, 2, -1, 3484, 'spend', 'send_message', NULL, NULL, 1158, '2026-01-23 21:28:43', NULL, NULL),
(232, 2, -105, 3379, 'spend', 'send_gift', NULL, NULL, 17, '2026-01-23 21:30:47', NULL, NULL),
(233, 2, -1, 3378, 'spend', 'send_message', NULL, NULL, 1163, '2026-01-23 21:32:15', NULL, NULL),
(234, 2, -1, 3377, 'spend', 'send_message', NULL, NULL, 1164, '2026-01-23 21:32:54', NULL, NULL),
(235, 2, -1, 3376, 'spend', 'send_message', NULL, NULL, 1165, '2026-01-23 21:33:02', NULL, NULL),
(236, 2, -1, 3375, 'spend', 'send_message', NULL, NULL, 1168, '2026-01-23 21:34:13', NULL, NULL),
(237, 2, -1, 3374, 'spend', 'send_message', NULL, NULL, 1170, '2026-01-23 21:34:39', NULL, NULL),
(238, 2, -1, 3373, 'spend', 'send_message', NULL, NULL, 1171, '2026-01-23 21:34:56', NULL, NULL),
(239, 2, -1, 3372, 'spend', 'send_message', NULL, NULL, 1172, '2026-01-23 21:35:13', NULL, NULL),
(240, 2, -1, 3371, 'spend', 'send_message', NULL, NULL, 1173, '2026-01-23 21:35:35', NULL, NULL),
(241, 2, -1, 3370, 'spend', 'send_message', NULL, NULL, 1174, '2026-01-23 21:36:45', NULL, NULL),
(243, 2, -3, 3367, 'spend', 'view_bot_story', NULL, NULL, 39, '2026-01-23 21:39:55', NULL, NULL),
(244, 2, -3, 3364, 'spend', 'view_bot_story', NULL, NULL, 39, '2026-01-23 21:40:13', NULL, NULL),
(245, 2, -3, 3361, 'spend', 'view_bot_story', NULL, NULL, 39, '2026-01-23 21:40:22', NULL, NULL),
(246, 2, -1, 3360, 'spend', 'send_message', NULL, NULL, 1177, '2026-01-23 21:48:44', NULL, NULL),
(247, 2, -1, 3359, 'spend', 'send_message', NULL, NULL, 1181, '2026-01-23 22:02:39', NULL, NULL),
(248, 2, -105, 3254, 'spend', 'send_gift', NULL, NULL, 19, '2026-01-23 22:03:20', NULL, NULL),
(249, 2, -3, 3251, 'spend', 'view_bot_story', NULL, NULL, 39, '2026-01-23 22:06:10', NULL, NULL),
(250, 14, 10, 20, 'bonus', 'welcome_bonus', NULL, NULL, NULL, '2026-01-24 05:07:15', NULL, NULL),
(251, 14, -10, 10, 'spend', 'add_biography', NULL, NULL, NULL, '2026-01-24 05:08:42', NULL, NULL),
(252, 14, -10, 0, 'spend', 'video_call', NULL, NULL, 118, '2026-01-24 05:11:53', NULL, NULL),
(253, 14, 1500, 1500, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-24 09:24:11', NULL, NULL),
(254, 14, -5, 1495, 'spend', 'unlock_message', NULL, NULL, 1212, '2026-01-24 09:24:51', NULL, NULL),
(255, 14, -1, 1494, 'spend', 'send_message', NULL, NULL, 1217, '2026-01-24 09:32:25', NULL, NULL),
(258, 7, 500, 513, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-24 10:41:25', NULL, NULL),
(259, 7, 500, 593, 'earn', 'admin_gift', 'Admin hediyesi', NULL, NULL, '2026-01-24 11:02:08', NULL, NULL);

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

--
-- Tablo döküm verisi `customer_stories`
--

INSERT INTO `customer_stories` (`id`, `user_id`, `media_type`, `media_path`, `caption`, `credits_spent`, `status`, `admin_id`, `admin_note`, `reviewed_at`, `expires_at`, `view_count`, `created_at`) VALUES
(1, 7, 'photo', 'stories/7/6967f0f6de5ee5.84897188_1768419574.jpg', NULL, 20, 'approved', 1, NULL, '2026-01-15 13:40:29', '2026-01-16 10:40:29', 0, '2026-01-14 19:39:34'),
(2, 7, 'photo', 'stories/7/6967f1de901cb7.78157391_1768419806.jpg', NULL, 20, 'pending', NULL, NULL, NULL, NULL, 0, '2026-01-14 19:43:26'),
(3, 7, 'photo', 'stories/7/6967f1f0c8c532.88001026_1768419824.jpg', NULL, 20, 'pending', NULL, NULL, NULL, NULL, 0, '2026-01-14 19:43:44'),
(4, 12, 'photo', 'stories/12/697071fdaaa3e9.64033814_1768976893.png', NULL, 20, 'approved', 1, NULL, '2026-01-21 06:28:22', '2026-01-22 03:28:22', 0, '2026-01-21 06:28:13'),
(5, 2, 'photo', 'stories/2/6973d9b9d20d49.20574545_1769200057.jpg', NULL, 20, 'approved', 1, NULL, '2026-01-23 20:28:07', '2026-01-24 17:28:07', 0, '2026-01-23 20:27:37'),
(6, 2, 'video', 'stories/2/6973da0393aa65.38785308_1769200131.mp4', NULL, 20, 'approved', 1, NULL, '2026-01-23 20:29:32', '2026-01-24 17:29:32', 0, '2026-01-23 20:28:51');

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
(41, 'error', 'Call to undefined function App\\Services\\finfo_open()', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Services/MediaService.php', 239, '#0 /home/kuzeyazi/public_html/datingtp/Services/MediaService.php(25): App\\Services\\MediaService->validateFile(Array, Array)\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/MediaController.php(50): App\\Services\\MediaService->uploadImage(Array, \'profiles/7\', 7)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\MediaController->uploadPhoto(Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-12 00:22:13'),
(42, 'error', 'Call to undefined function App\\Services\\mime_content_type()', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Services/MediaService.php', 240, '#0 /home/kuzeyazi/public_html/datingtp/Services/MediaService.php(25): App\\Services\\MediaService->validateFile(Array, Array)\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/MediaController.php(50): App\\Services\\MediaService->uploadImage(Array, \'profiles/7\', 7)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\MediaController->uploadPhoto(Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-12 00:26:56'),
(43, 'error', 'Call to undefined function App\\Services\\mime_content_type()', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Services/MediaService.php', 240, '#0 /home/kuzeyazi/public_html/datingtp/Services/MediaService.php(25): App\\Services\\MediaService->validateFile(Array, Array)\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/MediaController.php(50): App\\Services\\MediaService->uploadImage(Array, \'profiles/7\', 7)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\MediaController->uploadPhoto(Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-12 00:27:38'),
(44, 'error', 'Call to undefined function App\\Services\\mime_content_type()', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Services/MediaService.php', 64, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/MediaController.php(50): App\\Services\\MediaService->uploadImage(Array, \'profiles/7\', 7)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\MediaController->uploadPhoto(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-12 00:30:33'),
(45, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'description\' in \'INSERT INTO\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'INSERT INTO cre...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/UserController.php(854): App\\Core\\Database->query(\'INSERT INTO cre...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\UserController->highlight(Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-14 19:39:12'),
(46, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'description\' in \'INSERT INTO\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'INSERT INTO cre...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/UserController.php(854): App\\Core\\Database->query(\'INSERT INTO cre...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\UserController->highlight(Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-14 19:44:22'),
(47, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:25'),
(48, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 23)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:27'),
(49, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 1)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:39'),
(50, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 3)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:41'),
(51, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 7)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:43'),
(52, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 13)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:05:45'),
(53, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:07:44'),
(54, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:10:34'),
(55, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:12:22'),
(56, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 3)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:12:25'),
(57, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 02:12:49'),
(58, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:01:08'),
(59, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:08'),
(60, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 23)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:09'),
(61, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 13)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:14'),
(62, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 7)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:15'),
(63, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 3)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:17'),
(64, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(257): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 1)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:08:18'),
(65, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 7)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:19:48'),
(66, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 32)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:20:00'),
(67, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 1)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:25:12'),
(68, 'error', 'Class \"App\\Controllers\\Api\\V1\\StoryController\" not found', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Router.php', 162, '#0 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#1 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#2 {main}', '2026-01-21 04:36:11'),
(69, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 1)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:36:29'),
(70, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 3)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:36:31'),
(71, 'error', 'SQLSTATE[42S22]: Column not found: 1054 Unknown column \'viewer_id\' in \'WHERE\'', '{\"code\":\"42S22\"}', '/home/kuzeyazi/public_html/datingtp/Core/Database.php', 104, '#0 /home/kuzeyazi/public_html/datingtp/Core/Database.php(104): PDO->prepare(\'SELECT id FROM ...\')\n#1 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/StoryController.php(258): App\\Core\\Database->query(\'SELECT id FROM ...\', Array)\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\StoryController->view(Object(App\\Core\\Request), 7)\n#3 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#4 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#5 {main}', '2026-01-21 04:36:32'),
(72, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 210', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(210): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:37:06'),
(73, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 210', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(210): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:42:58'),
(74, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 210', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(210): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:45:28'),
(75, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 210', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(210): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:45:51'),
(76, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 164', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(164): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:48:40'),
(77, 'error', 'App\\Core\\Response::error(): Argument #1 ($message) must be of type string, array given, called in /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php on line 164', '{\"code\":0}', '/home/kuzeyazi/public_html/datingtp/Core/Response.php', 46, '#0 /home/kuzeyazi/public_html/datingtp/Controllers/Api/V1/GiftController.php(164): App\\Core\\Response::error(Array, 500)\n#1 /home/kuzeyazi/public_html/datingtp/Core/Router.php(164): App\\Controllers\\Api\\V1\\GiftController->send(Object(App\\Core\\Request))\n#2 /home/kuzeyazi/public_html/datingtp/Core/Router.php(138): App\\Core\\Router->callHandler(Array, Object(App\\Core\\Request))\n#3 /home/kuzeyazi/public_html/datingtp/api/v1/index.php(88): App\\Core\\Router->dispatch(Object(App\\Core\\Request))\n#4 {main}', '2026-01-24 10:48:51');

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

--
-- Tablo döküm verisi `favorites`
--

INSERT INTO `favorites` (`id`, `user_id`, `favorite_user_id`, `created_at`) VALUES
(3, 7, 3, '2026-01-05 19:25:24'),
(6, 7, 10, '2026-01-18 02:43:39'),
(9, 12, 9, '2026-01-21 05:28:06'),
(15, 2, 3, '2026-01-23 21:05:28'),
(16, 2, 13, '2026-01-23 21:27:05'),
(17, 2, 5, '2026-01-23 21:45:11'),
(18, 2, 8, '2026-01-23 21:45:39');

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
-- Tablo için tablo yapısı `gift_transactions`
--

CREATE TABLE `gift_transactions` (
  `id` int(10) UNSIGNED NOT NULL,
  `sender_id` int(10) UNSIGNED NOT NULL,
  `receiver_id` int(10) UNSIGNED NOT NULL,
  `gift_id` int(10) UNSIGNED NOT NULL,
  `credits_spent` int(11) NOT NULL DEFAULT 0,
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `gift_transactions`
--

INSERT INTO `gift_transactions` (`id`, `sender_id`, `receiver_id`, `gift_id`, `credits_spent`, `sent_by_admin_id`, `created_at`) VALUES
(1, 3, 7, 2, 0, NULL, '2026-01-11 15:30:07'),
(2, 3, 7, 2, 0, NULL, '2026-01-11 22:56:57'),
(3, 2, 9, 2, 0, NULL, '2026-01-23 20:45:07'),
(4, 2, 9, 2, 0, NULL, '2026-01-23 20:45:07'),
(5, 2, 8, 2, 0, NULL, '2026-01-23 20:45:37'),
(6, 2, 8, 2, 0, NULL, '2026-01-23 20:46:13'),
(7, 9, 14, 2, 0, NULL, '2026-01-24 10:32:22');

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
(1, 'tr', 'Türkçe', 'Türkçe', 'ltr', 1, 0, 1, '2025-12-21 10:18:53'),
(2, 'en', 'English', 'English', 'ltr', 1, 1, 2, '2025-12-21 10:18:53'),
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
  `is_locked` tinyint(1) DEFAULT 0,
  `unlock_price` int(11) DEFAULT 0,
  `gift_id` int(10) UNSIGNED DEFAULT NULL,
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `read_at` timestamp NULL DEFAULT NULL,
  `credits_spent` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Harcanan kredi',
  `credits_earned` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Admin kazancı',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `admin_assigned_id` int(10) UNSIGNED DEFAULT NULL,
  `is_from_reminder_bot` tinyint(1) DEFAULT 0 COMMENT 'Hatırlatma botundan mı?',
  `is_from_welcome_bot` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `messages`
--

INSERT INTO `messages` (`id`, `conversation_id`, `sender_id`, `receiver_id`, `message_type`, `content`, `media_path`, `is_locked`, `unlock_price`, `gift_id`, `sent_by_admin_id`, `is_read`, `read_at`, `credits_spent`, `credits_earned`, `created_at`, `admin_assigned_id`, `is_from_reminder_bot`, `is_from_welcome_bot`) VALUES
(10, 3, 7, 3, 'text', 'Selam', NULL, 0, 0, NULL, NULL, 1, '2026-01-06 12:53:06', 1, 0, '2026-01-06 12:52:55', NULL, 0, 0),
(11, 3, 3, 7, 'photo', 'messages/695d05ba72150.jpg', NULL, 0, 0, NULL, 1, 1, '2026-01-06 12:53:52', 0, 0, '2026-01-06 12:53:14', NULL, 0, 0),
(12, 3, 3, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-06 12:53:52', 0, 0, '2026-01-06 12:53:36', NULL, 0, 0),
(13, 3, 3, 7, 'audio', 'messages/695d06072655d.mp3', NULL, 0, 0, NULL, 1, 1, '2026-01-06 13:02:53', 0, 0, '2026-01-06 12:54:31', NULL, 0, 0),
(15, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:48', 0, 0, '2026-01-07 11:12:49', NULL, 1, 0),
(16, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:48', 0, 0, '2026-01-07 11:12:49', NULL, 1, 0),
(18, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:44', 0, 0, '2026-01-07 11:12:50', NULL, 1, 0),
(22, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:44', 0, 0, '2026-01-07 11:18:03', NULL, 1, 0),
(23, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:44', 0, 0, '2026-01-07 11:20:00', NULL, 0, 1),
(26, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:48', 0, 0, '2026-01-07 11:20:00', NULL, 0, 1),
(27, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:20:48', 0, 0, '2026-01-07 11:20:00', NULL, 0, 1),
(29, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:21:08', 0, 0, '2026-01-07 11:20:44', NULL, 1, 0),
(31, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:21:08', 0, 0, '2026-01-07 11:20:59', NULL, 1, 0),
(33, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:21:08', 0, 0, '2026-01-07 11:20:59', NULL, 1, 0),
(35, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:22:14', NULL, 1, 0),
(36, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:24:19', 0, 0, '2026-01-07 11:22:17', NULL, 1, 0),
(37, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:24:19', 0, 0, '2026-01-07 11:23:39', NULL, 1, 0),
(39, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-07 11:24:19', 0, 0, '2026-01-07 11:23:56', NULL, 1, 0),
(41, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:23:56', NULL, 1, 0),
(42, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:23:56', NULL, 1, 0),
(44, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:24:02', NULL, 1, 0),
(45, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:24:39', NULL, 1, 0),
(47, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:25:25', NULL, 1, 0),
(49, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:27:05', NULL, 1, 0),
(50, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:27:05', NULL, 1, 0),
(51, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:27:47', NULL, 1, 0),
(53, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:29:05', NULL, 1, 0),
(55, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:29:30', NULL, 1, 0),
(56, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:29:45', NULL, 1, 0),
(57, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:30:22', NULL, 1, 0),
(58, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:30:54', NULL, 1, 0),
(60, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:31:00', NULL, 1, 0),
(62, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:32:30', NULL, 1, 0),
(64, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 11:33:37', NULL, 1, 0),
(68, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:40:02', NULL, 0, 1),
(69, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 11:55:02', NULL, 0, 1),
(70, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 14:30:01', NULL, 1, 0),
(71, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 14:45:01', NULL, 1, 0),
(72, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 15:00:01', NULL, 1, 0),
(73, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 15:15:01', NULL, 1, 0),
(74, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 15:30:02', NULL, 1, 0),
(75, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 15:45:02', NULL, 1, 0),
(76, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 16:00:02', NULL, 1, 0),
(77, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 16:15:02', NULL, 1, 0),
(78, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 16:30:01', NULL, 1, 0),
(79, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 16:45:01', NULL, 1, 0),
(80, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 17:00:01', NULL, 1, 0),
(81, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 17:15:02', NULL, 1, 0),
(82, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 17:30:02', NULL, 1, 0),
(83, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 17:45:01', NULL, 1, 0),
(84, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 18:00:01', NULL, 1, 0),
(85, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 18:15:02', NULL, 1, 0),
(86, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 18:30:01', NULL, 1, 0),
(87, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 18:40:01', NULL, 0, 1),
(88, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 18:45:02', NULL, 0, 1),
(89, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 19:00:02', NULL, 0, 1),
(90, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 19:10:02', NULL, 0, 1),
(91, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 19:25:01', NULL, 0, 1),
(92, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 19:55:01', NULL, 0, 1),
(93, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 20:10:01', NULL, 0, 1),
(94, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 20:25:01', NULL, 0, 1),
(95, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 23:00:02', NULL, 1, 0),
(96, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 23:15:01', NULL, 1, 0),
(97, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 23:30:02', NULL, 1, 0),
(98, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-07 23:40:01', NULL, 0, 1),
(99, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-07 23:55:02', NULL, 0, 1),
(100, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 00:10:02', NULL, 0, 1),
(101, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 02:45:02', NULL, 1, 0),
(102, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 03:00:02', NULL, 1, 0),
(103, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 03:15:01', NULL, 1, 0),
(104, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 03:30:02', NULL, 1, 0),
(105, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 03:45:02', NULL, 1, 0),
(106, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 04:00:02', NULL, 1, 0),
(107, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 04:15:01', NULL, 1, 0),
(108, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 04:30:01', NULL, 1, 0),
(109, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 04:45:02', NULL, 1, 0),
(110, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 05:00:02', NULL, 1, 0),
(111, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 05:15:01', NULL, 1, 0),
(112, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 05:30:02', NULL, 1, 0),
(113, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 05:45:01', NULL, 1, 0),
(114, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 06:00:01', NULL, 1, 0),
(115, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 06:15:01', NULL, 1, 0),
(116, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 06:30:02', NULL, 1, 0),
(117, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 06:45:02', NULL, 1, 0),
(118, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 07:00:01', NULL, 1, 0),
(119, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 07:15:02', NULL, 1, 0),
(120, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 07:30:01', NULL, 1, 0),
(121, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 07:45:01', NULL, 1, 0),
(122, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 08:00:01', NULL, 1, 0),
(123, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 08:15:01', NULL, 1, 0),
(124, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 08:30:01', NULL, 1, 0),
(125, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 11:45:01', NULL, 1, 0),
(126, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 12:00:01', NULL, 1, 0),
(127, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 12:15:02', NULL, 1, 0),
(128, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 12:30:01', NULL, 1, 0),
(129, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 12:45:01', NULL, 1, 0),
(130, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 13:00:01', NULL, 1, 0),
(131, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 13:15:01', NULL, 1, 0),
(132, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 13:30:01', NULL, 1, 0),
(133, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 13:45:01', NULL, 1, 0),
(134, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-08 14:00:01', NULL, 1, 0),
(135, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 14:15:01', NULL, 1, 0),
(136, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-08 14:30:01', NULL, 1, 0),
(137, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 14:50:02', NULL, 0, 1),
(138, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-11 14:55:01', NULL, 0, 1),
(139, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:10', 0, 0, '2026-01-11 15:05:02', NULL, 0, 1),
(140, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 15:15:01', NULL, 0, 1),
(141, 3, 7, 3, 'text', 'selam', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 15:29:24', 1, 0, '2026-01-11 15:29:18', NULL, 0, 0),
(142, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-11 15:29:45', 0, 0, '2026-01-11 15:29:35', NULL, 0, 0),
(143, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 15:30:02', NULL, 0, 1),
(144, 3, 3, 7, 'gift', '{\"gift_id\":2,\"gift_name\":\"kalp\"}', NULL, 0, 0, NULL, 1, 1, '2026-01-11 15:30:15', 0, 0, '2026-01-11 15:30:07', NULL, 0, 0),
(145, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 15:35:01', NULL, 0, 1),
(146, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 15:50:02', NULL, 0, 1),
(147, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 16:48:21', 0, 0, '2026-01-11 16:05:01', NULL, 0, 1),
(148, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:49:02', 0, 0, '2026-01-11 16:48:45', NULL, 0, 0),
(149, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:52:20', 0, 0, '2026-01-11 16:49:11', NULL, 0, 0),
(150, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:52:20', 0, 0, '2026-01-11 16:49:23', NULL, 0, 0),
(151, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 16:50:01', NULL, 0, 1),
(152, 3, 3, 7, 'photo', 'messages/6963d5375bcac.png', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:52:20', 0, 0, '2026-01-11 16:52:07', NULL, 0, 0),
(153, 3, 3, 7, 'video', 'messages/6963d58e896c4.mp4', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:53:44', 0, 0, '2026-01-11 16:53:34', NULL, 0, 0),
(154, 3, 3, 7, 'audio', 'messages/6963d5baa78ab.mp3', NULL, 0, 0, NULL, 1, 1, '2026-01-11 16:54:25', 0, 0, '2026-01-11 16:54:18', NULL, 0, 0),
(155, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 16:55:01', NULL, 0, 1),
(156, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 17:00:02', NULL, 0, 1),
(157, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 17:10:01', NULL, 0, 1),
(158, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 17:15:01', NULL, 0, 1),
(159, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 17:20:01', NULL, 0, 1),
(160, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 17:25:02', NULL, 0, 1),
(161, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 17:35:01', NULL, 0, 1),
(162, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 17:50:02', NULL, 0, 1),
(163, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 20:30:01', NULL, 1, 0),
(164, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 20:55:59', 0, 0, '2026-01-11 20:45:02', NULL, 1, 0),
(165, 3, 3, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-11 20:57:59', 0, 0, '2026-01-11 20:57:45', NULL, 0, 0),
(166, 3, 3, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-11 20:58:09', 0, 0, '2026-01-11 20:58:06', NULL, 0, 0),
(167, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 21:28:07', 0, 0, '2026-01-11 21:00:01', NULL, 0, 1),
(168, 3, 3, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-11 21:28:07', 0, 0, '2026-01-11 21:01:27', NULL, 0, 0),
(169, 3, 3, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-11 21:28:07', 0, 0, '2026-01-11 21:01:40', NULL, 0, 0),
(170, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 21:05:01', NULL, 0, 1),
(171, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 21:10:02', NULL, 0, 1),
(172, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 21:28:07', 0, 0, '2026-01-11 21:25:02', NULL, 0, 1),
(173, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 21:30:02', NULL, 0, 1),
(174, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 21:35:01', NULL, 0, 1),
(175, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:45:19', 0, 0, '2026-01-11 21:40:01', NULL, 0, 1),
(176, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:45:19', 0, 0, '2026-01-11 21:45:02', NULL, 0, 1),
(177, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:45:19', 0, 0, '2026-01-11 21:50:01', NULL, 0, 1),
(178, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:00:01', NULL, 0, 1),
(179, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:05:01', NULL, 0, 1),
(180, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:45:19', 0, 0, '2026-01-11 22:10:02', NULL, 0, 1),
(181, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:45:19', 0, 0, '2026-01-11 22:15:01', NULL, 0, 1),
(182, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:20:01', NULL, 0, 1),
(183, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:25:01', NULL, 0, 1),
(184, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:30:02', NULL, 0, 1),
(185, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:35:01', NULL, 0, 1),
(186, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:40:01', NULL, 0, 1),
(187, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 22:45:02', NULL, 0, 1),
(188, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:50:03', 0, 0, '2026-01-11 22:50:01', NULL, 0, 1),
(189, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 22:55:03', 0, 0, '2026-01-11 22:55:01', NULL, 0, 1),
(190, 3, 3, 7, 'gift', '{\"gift_id\":2,\"gift_name\":\"kalp\"}', NULL, 0, 0, NULL, 1, 1, '2026-01-11 22:56:58', 0, 0, '2026-01-11 22:56:57', NULL, 0, 0),
(191, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 23:00:03', 0, 0, '2026-01-11 23:00:02', NULL, 0, 1),
(192, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:05:02', NULL, 0, 1),
(193, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 23:10:56', 0, 0, '2026-01-11 23:10:01', NULL, 0, 1),
(194, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-11 23:21:37', 0, 0, '2026-01-11 23:15:01', NULL, 0, 1),
(195, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:20:02', NULL, 0, 1),
(196, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:25:01', NULL, 0, 1),
(197, 5, 5, 7, 'text', 'selsassfsdfsdfsdf', NULL, 0, 0, NULL, 1, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:36:39', NULL, 0, 0),
(198, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:40:01', NULL, 0, 1),
(199, 5, 5, 7, 'text', 'aasdasdasdasdasdada', NULL, 0, 0, NULL, 1, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:41:14', NULL, 0, 0),
(200, 5, 5, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:41:35', NULL, 0, 0),
(201, 5, 5, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:42:00', NULL, 0, 0),
(202, 5, 5, 7, 'text', 'sdfsdsdfsdfsdfsdfsdfsdfsdf', NULL, 0, 0, NULL, 1, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:42:14', NULL, 0, 0),
(203, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-11 23:45:01', NULL, 0, 1),
(204, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-12 00:34:24', 0, 0, '2026-01-11 23:50:01', NULL, 0, 1),
(205, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-12 00:34:24', 0, 0, '2026-01-12 00:00:01', NULL, 0, 1),
(206, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-12 00:34:24', 0, 0, '2026-01-12 00:10:02', NULL, 0, 1),
(207, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 00:15:01', NULL, 0, 1),
(208, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-12 00:34:24', 0, 0, '2026-01-12 00:20:01', NULL, 0, 1),
(209, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 00:25:02', NULL, 0, 1),
(210, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 00:30:02', NULL, 0, 1),
(211, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 00:35:01', NULL, 0, 1),
(212, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 00:40:02', NULL, 0, 1),
(213, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 00:50:01', NULL, 0, 1),
(214, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 01:05:02', NULL, 0, 1),
(215, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 03:45:02', NULL, 1, 0),
(216, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 04:00:02', NULL, 1, 0),
(217, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 04:15:01', NULL, 1, 0),
(218, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 04:30:01', NULL, 1, 0),
(219, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 04:45:02', NULL, 1, 0),
(220, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 05:00:01', NULL, 1, 0),
(221, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 05:15:01', NULL, 1, 0),
(222, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 05:30:01', NULL, 1, 0),
(223, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 05:45:01', NULL, 1, 0),
(224, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 06:00:01', NULL, 1, 0),
(225, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 06:15:01', NULL, 1, 0),
(226, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 06:30:01', NULL, 1, 0),
(227, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 06:45:02', NULL, 1, 0),
(228, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 07:00:02', NULL, 1, 0),
(229, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 07:15:01', NULL, 1, 0),
(230, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 07:30:01', NULL, 1, 0),
(231, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 07:45:01', NULL, 1, 0),
(232, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 08:00:01', NULL, 1, 0),
(233, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 08:15:01', NULL, 1, 0),
(234, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 08:30:01', NULL, 1, 0),
(235, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 08:45:01', NULL, 1, 0),
(236, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 09:00:02', NULL, 1, 0),
(237, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 09:15:01', NULL, 1, 0),
(238, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 09:30:01', NULL, 1, 0),
(239, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 12:45:01', NULL, 1, 0),
(240, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 13:00:01', NULL, 1, 0),
(241, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 13:15:01', NULL, 1, 0),
(242, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 13:30:02', NULL, 1, 0),
(243, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 13:45:01', NULL, 1, 0),
(244, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 14:00:01', NULL, 1, 0),
(245, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 14:15:01', NULL, 1, 0),
(246, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 14:30:01', NULL, 1, 0),
(247, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 14:45:01', NULL, 1, 0),
(248, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 15:00:01', NULL, 1, 0),
(249, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-12 15:15:02', NULL, 1, 0),
(250, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-12 15:30:01', NULL, 1, 0),
(251, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 19:35:01', NULL, 0, 1),
(252, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 19:40:01', NULL, 0, 1),
(253, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 19:45:01', NULL, 0, 1),
(254, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-14 20:00:02', NULL, 0, 1),
(255, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 20:15:01', NULL, 0, 1),
(256, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-14 22:45:02', NULL, 1, 0),
(257, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 23:00:01', NULL, 1, 0),
(258, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 23:15:01', NULL, 1, 0),
(259, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-14 23:30:01', NULL, 1, 0),
(260, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-14 23:45:01', NULL, 1, 0),
(261, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 00:00:02', NULL, 1, 0),
(262, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 00:15:01', NULL, 1, 0),
(263, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 00:30:01', NULL, 1, 0),
(264, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 00:45:02', NULL, 1, 0),
(265, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 01:00:01', NULL, 1, 0),
(266, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 01:15:02', NULL, 1, 0),
(267, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 01:30:02', NULL, 1, 0),
(268, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 01:45:01', NULL, 1, 0),
(269, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 02:00:01', NULL, 1, 0),
(270, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 02:15:01', NULL, 1, 0),
(271, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 02:30:01', NULL, 1, 0),
(272, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 02:45:02', NULL, 1, 0),
(273, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 03:00:01', NULL, 1, 0),
(274, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 03:15:01', NULL, 1, 0),
(275, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 03:30:01', NULL, 1, 0),
(276, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 03:45:02', NULL, 1, 0),
(277, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 04:00:01', NULL, 1, 0),
(278, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 04:15:01', NULL, 1, 0),
(279, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 04:30:02', NULL, 1, 0),
(280, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 07:45:01', NULL, 1, 0),
(281, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 08:00:01', NULL, 1, 0),
(282, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 08:15:02', NULL, 1, 0),
(283, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 08:30:02', NULL, 1, 0),
(284, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 08:45:02', NULL, 1, 0),
(285, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 09:00:02', NULL, 1, 0),
(286, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 09:15:01', NULL, 1, 0),
(287, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 09:30:01', NULL, 1, 0),
(288, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 09:45:01', NULL, 1, 0),
(289, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 10:00:02', NULL, 1, 0),
(290, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 10:15:01', NULL, 1, 0),
(291, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 10:30:01', NULL, 1, 0),
(292, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 12:40:01', NULL, 0, 1),
(293, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 12:50:02', NULL, 0, 1),
(294, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 13:00:01', NULL, 0, 1),
(295, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 13:05:01', NULL, 0, 1),
(296, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 13:10:01', NULL, 0, 1),
(297, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 13:15:02', NULL, 0, 1),
(298, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 13:20:02', NULL, 0, 1),
(299, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 13:25:01', NULL, 0, 1),
(300, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 13:35:01', NULL, 0, 1),
(301, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 13:45:01', NULL, 0, 1),
(302, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:52:08', 0, 0, '2026-01-15 13:50:01', NULL, 0, 1),
(303, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-15 13:55:02', 0, 0, '2026-01-15 13:55:01', NULL, 0, 1),
(304, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 14:00:01', NULL, 0, 1),
(305, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 14:10:01', NULL, 0, 1),
(306, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 14:15:02', NULL, 0, 1),
(307, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 14:25:01', NULL, 0, 1),
(308, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 14:40:02', NULL, 0, 1),
(309, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 17:15:02', NULL, 1, 0),
(310, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 17:30:02', NULL, 1, 0),
(311, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 17:45:01', NULL, 1, 0),
(312, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 18:00:01', NULL, 1, 0),
(313, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 18:15:02', NULL, 1, 0),
(314, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 18:30:01', NULL, 1, 0),
(315, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 18:45:01', NULL, 1, 0),
(316, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 19:00:02', NULL, 1, 0),
(317, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 19:15:02', NULL, 1, 0),
(318, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 19:30:02', NULL, 1, 0),
(319, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 19:45:01', NULL, 1, 0),
(320, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 20:00:01', NULL, 1, 0),
(321, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 20:15:01', NULL, 1, 0),
(322, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 20:30:02', NULL, 1, 0),
(323, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 20:45:01', NULL, 1, 0),
(324, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 21:00:02', NULL, 1, 0),
(325, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 21:15:01', NULL, 1, 0),
(326, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 21:30:01', NULL, 1, 0),
(327, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 21:45:02', NULL, 1, 0),
(328, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 22:00:02', NULL, 1, 0),
(329, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 22:15:02', NULL, 1, 0),
(330, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 22:30:01', NULL, 1, 0),
(331, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 22:45:01', NULL, 1, 0),
(332, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 23:00:01', NULL, 1, 0),
(333, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 23:15:02', NULL, 0, 1),
(334, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 23:20:01', NULL, 0, 1),
(335, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-15 23:30:01', NULL, 0, 1),
(336, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 23:40:01', NULL, 0, 1),
(337, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 23:50:01', NULL, 0, 1),
(338, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-15 23:55:01', NULL, 0, 1),
(339, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 00:10:01', NULL, 0, 1),
(340, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 00:25:02', NULL, 0, 1),
(341, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 00:30:01', NULL, 0, 1),
(342, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 00:35:02', NULL, 0, 1),
(343, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 00:45:01', NULL, 0, 1),
(344, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 01:00:01', NULL, 0, 1),
(345, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 03:45:01', NULL, 1, 0),
(346, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 04:00:02', NULL, 1, 0),
(347, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 04:15:01', NULL, 1, 0),
(348, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 04:30:01', NULL, 1, 0),
(349, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 04:45:02', NULL, 1, 0),
(350, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 05:00:01', NULL, 1, 0),
(351, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 05:15:02', NULL, 1, 0),
(352, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 05:30:02', NULL, 1, 0),
(353, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 05:45:01', NULL, 1, 0),
(354, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 06:00:01', NULL, 1, 0),
(355, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 06:15:02', NULL, 1, 0),
(356, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 06:30:02', NULL, 1, 0),
(357, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 06:45:01', NULL, 1, 0),
(358, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 07:00:01', NULL, 1, 0),
(359, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 07:15:01', NULL, 1, 0),
(360, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 07:30:01', NULL, 1, 0),
(361, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 07:45:02', NULL, 1, 0),
(362, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 08:00:01', NULL, 1, 0),
(363, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 08:15:01', NULL, 1, 0),
(364, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 08:30:01', NULL, 1, 0),
(365, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 08:45:01', NULL, 1, 0),
(366, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 09:00:02', NULL, 1, 0),
(367, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 09:15:01', NULL, 1, 0),
(368, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 09:30:01', NULL, 1, 0),
(369, 6, 5, 10, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 12:25:01', NULL, 0, 1),
(370, 7, 3, 10, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 12:40:02', NULL, 0, 1),
(371, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 12:45:01', NULL, 1, 0),
(374, 7, 3, 10, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 12:55:01', NULL, 0, 1),
(376, 11, 9, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 13:00:02', NULL, 1, 0),
(377, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 13:05:01', NULL, 0, 1),
(381, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 13:15:01', NULL, 0, 1),
(384, 11, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 13:30:02', NULL, 0, 1),
(389, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 16:15:01', NULL, 1, 0),
(390, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 16:30:01', NULL, 1, 0),
(391, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 16:45:01', NULL, 1, 0);
INSERT INTO `messages` (`id`, `conversation_id`, `sender_id`, `receiver_id`, `message_type`, `content`, `media_path`, `is_locked`, `unlock_price`, `gift_id`, `sent_by_admin_id`, `is_read`, `read_at`, `credits_spent`, `credits_earned`, `created_at`, `admin_assigned_id`, `is_from_reminder_bot`, `is_from_welcome_bot`) VALUES
(392, 14, 9, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 16:45:01', NULL, 1, 0),
(394, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 17:00:02', NULL, 1, 0),
(395, 15, 8, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 17:00:02', NULL, 1, 0),
(397, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 17:15:01', NULL, 1, 0),
(398, 7, 3, 10, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 17:15:01', NULL, 1, 0),
(400, 11, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 17:30:01', NULL, 1, 0),
(401, 7, 3, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 17:30:01', NULL, 1, 0),
(403, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 17:45:01', NULL, 1, 0),
(404, 15, 8, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 17:45:01', NULL, 1, 0),
(406, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 18:00:02', NULL, 1, 0),
(407, 6, 5, 10, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 18:00:02', NULL, 1, 0),
(409, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 18:15:02', NULL, 1, 0),
(410, 15, 8, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 18:15:02', NULL, 1, 0),
(412, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 18:30:01', NULL, 1, 0),
(413, 6, 5, 10, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 18:30:01', NULL, 1, 0),
(415, 16, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-16 18:45:01', NULL, 1, 0),
(416, 6, 5, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 18:45:01', NULL, 1, 0),
(418, 11, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 19:00:02', NULL, 1, 0),
(419, 14, 9, 10, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 19:00:02', NULL, 1, 0),
(421, 14, 9, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 19:15:01', NULL, 1, 0),
(423, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 19:15:01', NULL, 1, 0),
(424, 14, 9, 10, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 19:30:01', NULL, 1, 0),
(426, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 19:30:01', NULL, 1, 0),
(427, 16, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-16 19:45:01', NULL, 1, 0),
(428, 7, 3, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 19:45:01', NULL, 1, 0),
(430, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 20:00:02', NULL, 1, 0),
(431, 7, 3, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 20:00:02', NULL, 1, 0),
(433, 11, 9, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 20:15:02', NULL, 1, 0),
(434, 14, 9, 10, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 20:15:02', NULL, 1, 0),
(436, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 20:30:01', NULL, 1, 0),
(437, 14, 9, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 20:30:01', NULL, 1, 0),
(439, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-16 20:45:01', NULL, 1, 0),
(440, 7, 3, 10, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 20:45:01', NULL, 1, 0),
(442, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 21:00:02', NULL, 1, 0),
(443, 7, 3, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 21:00:02', NULL, 1, 0),
(445, 16, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-16 21:15:01', NULL, 1, 0),
(446, 15, 8, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 21:15:01', NULL, 1, 0),
(448, 16, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-16 21:30:02', NULL, 1, 0),
(449, 15, 8, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 21:30:02', NULL, 1, 0),
(451, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-16 21:45:01', NULL, 1, 0),
(452, 6, 5, 10, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 21:45:01', NULL, 1, 0),
(454, 11, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-16 22:00:02', NULL, 1, 0),
(455, 14, 9, 10, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 22:00:02', NULL, 1, 0),
(457, 7, 3, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 22:15:01', NULL, 1, 0),
(459, 14, 9, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-16 22:30:01', NULL, 1, 0),
(461, 11, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 01:15:02', NULL, 1, 0),
(462, 11, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 01:30:02', NULL, 1, 0),
(463, 16, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 01:45:02', NULL, 1, 0),
(464, 7, 3, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 01:45:02', NULL, 1, 0),
(466, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 02:00:01', NULL, 1, 0),
(467, 15, 8, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 02:00:01', NULL, 1, 0),
(469, 11, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 02:15:02', NULL, 1, 0),
(470, 14, 9, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 02:15:02', NULL, 1, 0),
(472, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 02:30:01', NULL, 1, 0),
(473, 6, 5, 10, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 02:30:01', NULL, 1, 0),
(475, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 02:45:02', NULL, 1, 0),
(476, 14, 9, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 02:45:02', NULL, 1, 0),
(478, 11, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 03:00:01', NULL, 1, 0),
(479, 6, 5, 10, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 03:00:01', NULL, 1, 0),
(481, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 03:15:01', NULL, 1, 0),
(482, 6, 5, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 03:15:01', NULL, 1, 0),
(484, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 03:30:01', NULL, 1, 0),
(485, 7, 3, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 03:30:01', NULL, 1, 0),
(487, 11, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 03:45:02', NULL, 1, 0),
(488, 6, 5, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 03:45:02', NULL, 1, 0),
(490, 16, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 04:00:01', NULL, 1, 0),
(491, 7, 3, 10, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 04:00:01', NULL, 1, 0),
(493, 7, 3, 10, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 04:15:02', NULL, 1, 0),
(495, 14, 9, 10, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 04:30:02', NULL, 1, 0),
(497, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 17:35:02', NULL, 0, 1),
(498, 11, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 17:50:01', NULL, 0, 1),
(499, 11, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 17:55:01', NULL, 0, 1),
(500, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 18:05:02', NULL, 0, 1),
(501, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 18:10:02', NULL, 0, 1),
(502, 16, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 18:20:01', NULL, 0, 1),
(503, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 18:25:02', NULL, 0, 1),
(504, 16, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 18:30:01', NULL, 0, 1),
(505, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 18:35:01', NULL, 0, 1),
(506, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 18:40:01', NULL, 0, 1),
(507, 11, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 18:48:50', 0, 0, '2026-01-17 18:45:01', NULL, 0, 1),
(508, 11, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:02:04', 0, 0, '2026-01-17 18:50:02', NULL, 0, 1),
(509, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 18:55:02', NULL, 0, 1),
(510, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 19:00:01', NULL, 0, 1),
(511, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 19:15:02', NULL, 0, 1),
(512, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 19:30:02', NULL, 0, 1),
(513, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 19:40:01', NULL, 0, 1),
(514, 16, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 19:45:02', NULL, 0, 1),
(515, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 19:50:01', NULL, 0, 1),
(516, 16, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 19:55:02', NULL, 0, 1),
(517, 16, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:03:57', 0, 0, '2026-01-17 20:00:01', NULL, 0, 1),
(518, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:07:46', 0, 0, '2026-01-17 20:05:02', NULL, 0, 1),
(519, 16, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:29:12', 0, 0, '2026-01-17 20:10:01', NULL, 0, 1),
(520, 16, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:29:12', 0, 0, '2026-01-17 20:15:02', NULL, 0, 1),
(521, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:29:57', 0, 0, '2026-01-17 20:20:02', NULL, 0, 1),
(522, 16, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 20:29:12', 0, 0, '2026-01-17 20:25:01', NULL, 0, 1),
(523, 11, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:02:04', 0, 0, '2026-01-17 20:30:01', NULL, 0, 1),
(524, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 20:35:01', NULL, 0, 1),
(525, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 20:40:01', NULL, 0, 1),
(526, 11, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:02:04', 0, 0, '2026-01-17 20:55:01', NULL, 0, 1),
(527, 16, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 21:05:01', NULL, 0, 1),
(528, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:12:06', 0, 0, '2026-01-17 21:10:01', NULL, 0, 1),
(529, 11, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 22:43:23', 0, 0, '2026-01-17 21:15:02', NULL, 0, 1),
(530, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-17 21:20:01', NULL, 0, 1),
(531, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-17 21:25:01', NULL, 0, 1),
(532, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:40:41', 0, 0, '2026-01-17 21:30:01', NULL, 0, 1),
(533, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 21:40:41', 0, 0, '2026-01-17 21:35:01', NULL, 0, 1),
(534, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-17 21:45:01', NULL, 0, 1),
(535, 17, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-17 21:55:01', NULL, 0, 1),
(536, 11, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 22:43:23', 0, 0, '2026-01-17 22:10:01', NULL, 0, 1),
(537, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-17 22:35:01', NULL, 0, 1),
(538, 11, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-17 22:43:23', 0, 0, '2026-01-17 22:40:01', NULL, 0, 1),
(539, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-17 22:45:01', NULL, 0, 1),
(540, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-17 22:50:02', NULL, 0, 1),
(541, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-17 22:55:01', NULL, 0, 1),
(542, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-17 23:00:01', NULL, 0, 1),
(543, 11, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 23:05:01', NULL, 0, 1),
(544, 11, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-17 23:10:02', NULL, 0, 1),
(545, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-17 23:20:01', NULL, 0, 1),
(546, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-17 23:30:02', NULL, 0, 1),
(547, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-17 23:45:01', NULL, 0, 1),
(548, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-17 23:55:02', NULL, 0, 1),
(549, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 00:00:02', NULL, 0, 1),
(550, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 00:05:01', NULL, 0, 1),
(551, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 00:15:01', NULL, 0, 1),
(552, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 00:25:01', NULL, 0, 1),
(553, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 00:30:02', NULL, 0, 1),
(554, 11, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-18 00:40:01', NULL, 0, 1),
(555, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 00:45:01', NULL, 0, 1),
(556, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 00:50:02', NULL, 0, 1),
(557, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 00:55:01', NULL, 0, 1),
(558, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 01:05:02', NULL, 0, 1),
(559, 11, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-18 01:10:01', NULL, 0, 1),
(560, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 01:20:01', NULL, 0, 1),
(561, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 01:35:02', NULL, 0, 1),
(562, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 01:50:01', NULL, 0, 1),
(563, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 02:05:02', NULL, 0, 1),
(564, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 02:45:02', NULL, 0, 1),
(565, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 03:00:02', NULL, 0, 1),
(566, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 03:15:02', NULL, 0, 1),
(567, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 05:45:02', NULL, 1, 0),
(568, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 06:00:02', NULL, 1, 0),
(569, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 06:15:01', NULL, 1, 0),
(570, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 06:30:01', NULL, 1, 0),
(571, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 06:45:01', NULL, 1, 0),
(572, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 07:00:01', NULL, 1, 0),
(573, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 07:15:02', NULL, 1, 0),
(574, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 07:30:02', NULL, 1, 0),
(575, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 07:45:01', NULL, 1, 0),
(576, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 08:00:01', NULL, 1, 0),
(577, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 08:15:01', NULL, 1, 0),
(578, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 08:30:01', NULL, 1, 0),
(579, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 08:45:01', NULL, 1, 0),
(580, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 09:00:02', NULL, 1, 0),
(581, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 09:15:01', NULL, 1, 0),
(582, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 09:30:01', NULL, 1, 0),
(583, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 09:45:01', NULL, 1, 0),
(584, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 10:00:01', NULL, 1, 0),
(585, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 10:15:02', NULL, 1, 0),
(586, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 10:30:01', NULL, 1, 0),
(587, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 10:45:02', NULL, 1, 0),
(588, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 11:00:02', NULL, 1, 0),
(589, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 11:15:01', NULL, 1, 0),
(590, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 11:30:02', NULL, 1, 0),
(591, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 14:45:01', NULL, 1, 0),
(592, 19, 9, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 15:00:02', NULL, 1, 0),
(593, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 15:15:02', NULL, 1, 0),
(594, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 15:30:02', NULL, 1, 0),
(595, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 15:45:01', NULL, 1, 0),
(596, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 16:00:02', NULL, 1, 0),
(597, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 16:15:01', NULL, 1, 0),
(598, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:39:28', 0, 0, '2026-01-18 16:30:01', NULL, 1, 0),
(599, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 16:45:02', NULL, 1, 0),
(600, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 17:00:02', NULL, 1, 0),
(601, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 17:15:01', NULL, 1, 0),
(602, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-18 17:30:01', NULL, 1, 0),
(603, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-18 19:40:14', 0, 0, '2026-01-18 19:40:01', NULL, 0, 1),
(604, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 19:45:01', NULL, 0, 1),
(605, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 19:50:02', NULL, 0, 1),
(606, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 19:55:01', NULL, 0, 1),
(607, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 20:05:01', NULL, 0, 1),
(608, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 20:20:02', NULL, 0, 1),
(609, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 23:00:02', NULL, 1, 0),
(610, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-18 23:15:02', NULL, 1, 0),
(611, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 23:30:01', NULL, 1, 0),
(612, 19, 9, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-18 23:45:02', NULL, 1, 0),
(613, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 00:00:02', NULL, 1, 0),
(614, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 00:15:02', NULL, 1, 0),
(615, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 00:30:02', NULL, 1, 0),
(616, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 00:45:02', NULL, 1, 0),
(617, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 01:00:02', NULL, 1, 0),
(618, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 01:15:02', NULL, 1, 0),
(619, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 01:30:02', NULL, 1, 0),
(620, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 01:45:01', NULL, 1, 0),
(621, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 02:00:01', NULL, 1, 0),
(622, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 02:15:01', NULL, 1, 0),
(623, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 02:30:01', NULL, 1, 0),
(624, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 02:45:01', NULL, 1, 0),
(625, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 03:00:02', NULL, 1, 0),
(626, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 03:15:01', NULL, 1, 0),
(627, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 03:30:02', NULL, 1, 0),
(628, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 03:45:02', NULL, 1, 0),
(629, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 04:00:01', NULL, 1, 0),
(630, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 04:15:01', NULL, 1, 0),
(631, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 04:30:01', NULL, 1, 0),
(632, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 04:45:01', NULL, 1, 0),
(633, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 08:00:02', NULL, 1, 0),
(634, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 08:15:02', NULL, 1, 0),
(635, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 08:30:02', NULL, 1, 0),
(636, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 08:45:01', NULL, 1, 0),
(637, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 09:00:02', NULL, 1, 0),
(638, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 09:15:01', NULL, 1, 0),
(639, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 09:30:01', NULL, 1, 0),
(640, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 09:45:01', NULL, 1, 0),
(641, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 10:00:02', NULL, 1, 0),
(642, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 10:15:02', NULL, 1, 0),
(643, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 10:30:02', NULL, 1, 0),
(644, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 10:45:01', NULL, 1, 0),
(645, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 15:55:01', NULL, 0, 1),
(668, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 19:00:01', NULL, 1, 0),
(669, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 19:15:01', NULL, 1, 0),
(670, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 19:30:01', NULL, 1, 0),
(671, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 19:45:02', NULL, 1, 0),
(672, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 20:00:01', NULL, 1, 0),
(673, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 20:15:02', NULL, 1, 0),
(674, 17, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 20:30:02', NULL, 1, 0),
(675, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 20:45:02', NULL, 1, 0),
(677, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 21:00:02', NULL, 1, 0),
(679, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 21:15:01', NULL, 1, 0),
(681, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 21:30:01', NULL, 1, 0),
(683, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 21:45:01', NULL, 1, 0),
(686, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-19 22:00:01', NULL, 1, 0),
(688, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 22:15:01', NULL, 1, 0),
(690, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 22:30:01', NULL, 1, 0),
(692, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 22:45:02', NULL, 1, 0),
(694, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-19 23:00:02', NULL, 1, 0),
(696, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-19 23:15:02', NULL, 1, 0),
(698, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 23:30:01', NULL, 1, 0),
(699, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-19 23:45:02', NULL, 1, 0),
(701, 17, 8, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 00:00:02', NULL, 1, 0),
(703, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-20 00:15:02', NULL, 1, 0),
(705, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 00:30:02', NULL, 1, 0),
(707, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 00:45:01', NULL, 1, 0),
(716, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 02:45:01', NULL, 0, 1),
(717, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 03:00:02', NULL, 0, 1),
(718, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-20 03:24:59', 0, 0, '2026-01-20 03:15:01', NULL, 0, 1),
(719, 17, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 03:25:01', NULL, 0, 1),
(720, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 03:30:01', NULL, 0, 1),
(721, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 03:35:01', NULL, 0, 1),
(722, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 03:45:01', NULL, 0, 1),
(723, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 03:55:01', NULL, 0, 1),
(724, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 04:05:02', NULL, 0, 1),
(725, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 04:15:01', NULL, 0, 1),
(726, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 04:20:02', NULL, 0, 1),
(727, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 04:30:01', NULL, 0, 1),
(728, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 04:45:01', NULL, 0, 1),
(729, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 04:50:01', NULL, 0, 1),
(730, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 05:00:01', NULL, 0, 1),
(731, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 05:15:02', NULL, 0, 1),
(732, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 05:20:01', NULL, 0, 1),
(733, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 05:35:01', NULL, 0, 1),
(735, 17, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 05:50:02', NULL, 0, 1),
(736, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 05:55:01', NULL, 0, 1),
(737, 19, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 06:00:01', NULL, 0, 1),
(739, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 06:05:02', NULL, 0, 1),
(740, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 06:10:01', NULL, 0, 1),
(742, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 06:20:01', NULL, 0, 1),
(744, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 06:30:01', NULL, 0, 1),
(745, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 06:40:02', NULL, 0, 1),
(747, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 06:50:01', NULL, 0, 1),
(748, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 06:55:01', NULL, 0, 1),
(750, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 07:10:01', NULL, 0, 1),
(752, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 07:25:02', NULL, 0, 1),
(754, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 07:40:02', NULL, 0, 1),
(759, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 10:15:01', NULL, 1, 0),
(760, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 10:30:01', NULL, 1, 0),
(761, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 10:45:02', NULL, 1, 0),
(762, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 11:00:02', NULL, 1, 0),
(763, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 11:15:01', NULL, 1, 0),
(764, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 11:30:01', NULL, 1, 0),
(765, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 11:45:01', NULL, 1, 0),
(766, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 12:00:01', NULL, 1, 0),
(767, 5, 5, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 12:15:01', NULL, 1, 0),
(768, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 12:30:01', NULL, 1, 0),
(769, 17, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 12:45:02', NULL, 1, 0),
(770, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-20 13:00:01', NULL, 1, 0),
(771, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 13:15:01', NULL, 1, 0),
(772, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 13:30:02', NULL, 1, 0),
(773, 19, 9, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 13:45:02', NULL, 1, 0),
(774, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 14:00:01', NULL, 1, 0),
(775, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 14:15:01', NULL, 1, 0),
(776, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 14:30:01', NULL, 1, 0),
(777, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 14:45:01', NULL, 1, 0),
(778, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 15:00:02', NULL, 1, 0),
(779, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 15:15:01', NULL, 1, 0),
(780, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 15:30:01', NULL, 1, 0),
(781, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 15:45:01', NULL, 1, 0),
(782, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 16:00:01', NULL, 1, 0),
(795, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 19:15:01', NULL, 1, 0),
(797, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 19:30:01', NULL, 1, 0),
(799, 17, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 19:45:02', NULL, 1, 0),
(800, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 20:00:02', NULL, 1, 0),
(801, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 20:15:01', NULL, 1, 0),
(802, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 20:30:01', NULL, 1, 0),
(803, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 20:45:02', NULL, 1, 0),
(804, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 21:00:02', NULL, 1, 0),
(806, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 21:15:01', NULL, 1, 0),
(808, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-20 21:30:01', NULL, 1, 0),
(810, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-20 21:45:01', NULL, 1, 0),
(811, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-20 22:00:02', NULL, 1, 0),
(817, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 01:25:01', NULL, 0, 1),
(819, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 01:35:02', NULL, 0, 1),
(820, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 01:40:01', NULL, 0, 1),
(822, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 01:45:01', NULL, 0, 1),
(823, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 01:50:01', NULL, 0, 1),
(825, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 02:05:01', NULL, 0, 1),
(826, 21, 9, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 02:22:47', 0, 0, '2026-01-21 02:10:02', NULL, 0, 1),
(827, 22, 5, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 02:15:01', NULL, 0, 1),
(829, 21, 12, 9, 'text', 'selam', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 1, 0, '2026-01-21 02:22:52', NULL, 0, 0),
(830, 21, 12, 9, 'text', 'selam', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 1, 0, '2026-01-21 02:23:03', NULL, 0, 0),
(831, 23, 8, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:26', 0, 0, '2026-01-21 02:25:02', NULL, 0, 1),
(833, 22, 5, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 02:40:01', NULL, 0, 1),
(835, 23, 8, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:26', 0, 0, '2026-01-21 02:55:01', NULL, 0, 1),
(838, 21, 9, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:11', 0, 0, '2026-01-21 03:20:01', NULL, 0, 1),
(839, 23, 8, 12, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:26', 0, 0, '2026-01-21 03:25:01', NULL, 0, 1),
(841, 21, 9, 12, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:11', 0, 0, '2026-01-21 03:35:01', NULL, 0, 1),
(842, 23, 8, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:26', 0, 0, '2026-01-21 03:40:01', NULL, 0, 1),
(844, 24, 3, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 03:50:02', NULL, 0, 1),
(845, 21, 9, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:11', 0, 0, '2026-01-21 03:55:01', NULL, 0, 1),
(846, 24, 3, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 04:00:01', NULL, 0, 1),
(848, 23, 8, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 04:07:26', 0, 0, '2026-01-21 04:05:02', NULL, 0, 1),
(849, 21, 12, 9, 'text', 'SELAM', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 1, 0, '2026-01-21 04:07:16', NULL, 0, 0),
(850, 23, 12, 8, 'text', 'SELAÖ', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 1, 0, '2026-01-21 04:07:31', NULL, 0, 0),
(851, 23, 12, 8, 'gift', 'kalp', NULL, 0, 0, 2, NULL, 1, '2026-01-23 21:33:19', 105, 0, '2026-01-21 04:07:49', NULL, 0, 0),
(852, 22, 5, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 04:10:02', NULL, 0, 1),
(854, 24, 3, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 04:20:01', NULL, 0, 1),
(855, 21, 9, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:45:22', 0, 0, '2026-01-21 04:25:02', NULL, 0, 1),
(857, 21, 9, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:45:22', 0, 0, '2026-01-21 04:30:01', NULL, 0, 1),
(858, 22, 5, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 04:40:02', NULL, 0, 1),
(859, 24, 3, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 04:45:01', NULL, 0, 1),
(861, 24, 3, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 04:50:01', NULL, 0, 1),
(862, 23, 8, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:37:50', 0, 0, '2026-01-21 04:55:01', NULL, 0, 1),
(863, 23, 8, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:37:50', 0, 0, '2026-01-21 05:00:01', NULL, 0, 1),
(865, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 05:15:01', NULL, 1, 0),
(866, 22, 5, 12, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 05:15:01', NULL, 0, 1),
(868, 5, 5, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 05:30:01', NULL, 1, 0),
(870, 22, 5, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 05:30:01', NULL, 0, 1),
(871, 24, 3, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 05:40:01', NULL, 0, 1),
(872, 22, 5, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 05:45:02', NULL, 0, 1),
(873, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 05:45:02', NULL, 1, 0),
(875, 19, 9, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 06:00:01', NULL, 1, 0);
INSERT INTO `messages` (`id`, `conversation_id`, `sender_id`, `receiver_id`, `message_type`, `content`, `media_path`, `is_locked`, `unlock_price`, `gift_id`, `sent_by_admin_id`, `is_read`, `read_at`, `credits_spent`, `credits_earned`, `created_at`, `admin_assigned_id`, `is_from_reminder_bot`, `is_from_welcome_bot`) VALUES
(876, 23, 8, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:37:50', 0, 0, '2026-01-21 06:00:01', NULL, 0, 1),
(878, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 06:15:01', NULL, 1, 0),
(879, 22, 5, 12, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 06:15:01', NULL, 0, 1),
(880, 22, 5, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:29:10', 0, 0, '2026-01-21 06:25:02', NULL, 0, 1),
(881, 24, 3, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 06:30:01', NULL, 0, 1),
(882, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 06:30:01', NULL, 1, 0),
(883, 23, 8, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:37:50', 0, 0, '2026-01-21 06:35:01', NULL, 0, 1),
(884, 21, 9, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-21 06:45:22', 0, 0, '2026-01-21 06:40:01', NULL, 0, 1),
(885, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 06:45:01', NULL, 1, 0),
(886, 21, 9, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 06:50:01', NULL, 0, 1),
(887, 22, 5, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 06:55:01', NULL, 0, 1),
(888, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 07:00:01', NULL, 1, 0),
(889, 23, 8, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 07:05:02', NULL, 0, 1),
(890, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 07:15:01', NULL, 1, 0),
(891, 22, 5, 12, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 07:20:02', NULL, 0, 1),
(892, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 07:30:01', NULL, 1, 0),
(893, 21, 9, 12, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 07:35:02', NULL, 0, 1),
(894, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 07:45:02', NULL, 1, 0),
(895, 21, 9, 12, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 07:50:02', NULL, 0, 1),
(896, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 08:00:02', NULL, 1, 0),
(897, 24, 3, 12, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 08:05:02', NULL, 0, 1),
(898, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 08:15:01', NULL, 1, 0),
(899, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 08:30:01', NULL, 1, 0),
(900, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 08:45:02', NULL, 1, 0),
(901, 19, 9, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 09:00:02', NULL, 1, 0),
(902, 5, 5, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 09:15:01', NULL, 1, 0),
(904, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 09:30:01', NULL, 1, 0),
(906, 19, 9, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 09:45:02', NULL, 1, 0),
(908, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 10:00:02', NULL, 1, 0),
(910, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 10:15:01', NULL, 1, 0),
(912, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 10:30:01', NULL, 1, 0),
(914, 23, 8, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 10:45:01', NULL, 1, 0),
(915, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 10:45:01', NULL, 1, 0),
(917, 22, 5, 12, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 11:00:01', NULL, 1, 0),
(918, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 11:00:01', NULL, 1, 0),
(920, 24, 3, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 11:15:02', NULL, 1, 0),
(922, 24, 3, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 11:30:02', NULL, 1, 0),
(924, 24, 3, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 11:45:02', NULL, 1, 0),
(926, 24, 3, 12, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 12:00:01', NULL, 1, 0),
(928, 24, 3, 12, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 12:15:02', NULL, 1, 0),
(929, 24, 3, 12, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 12:30:02', NULL, 1, 0),
(930, 21, 9, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 12:45:02', NULL, 1, 0),
(931, 23, 8, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 13:00:01', NULL, 1, 0),
(932, 21, 9, 12, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 13:15:01', NULL, 1, 0),
(933, 24, 3, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 13:30:01', NULL, 1, 0),
(934, 23, 8, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 13:45:02', NULL, 1, 0),
(935, 24, 3, 12, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 14:00:02', NULL, 1, 0),
(936, 23, 8, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 14:15:01', NULL, 1, 0),
(937, 3, 3, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 14:15:01', NULL, 1, 0),
(938, 24, 3, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 14:30:01', NULL, 1, 0),
(939, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 14:30:01', NULL, 1, 0),
(940, 23, 8, 12, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 14:45:01', NULL, 1, 0),
(941, 3, 3, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 14:45:01', NULL, 1, 0),
(942, 23, 8, 12, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 15:00:01', NULL, 1, 0),
(943, 19, 9, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 15:00:01', NULL, 1, 0),
(944, 24, 3, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 15:15:01', NULL, 1, 0),
(945, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 15:15:01', NULL, 1, 0),
(946, 23, 8, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 15:30:01', NULL, 1, 0),
(947, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 15:30:01', NULL, 1, 0),
(948, 23, 8, 12, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 15:45:01', NULL, 1, 0),
(949, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-21 15:45:01', NULL, 1, 0),
(950, 22, 5, 12, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 16:00:02', NULL, 1, 0),
(951, 5, 5, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 16:00:02', NULL, 1, 0),
(952, 21, 9, 12, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 16:15:02', NULL, 1, 0),
(953, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-21 16:15:02', NULL, 1, 0),
(954, 21, 9, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 16:30:02', NULL, 1, 0),
(955, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 16:30:02', NULL, 1, 0),
(956, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-21 16:45:01', NULL, 1, 0),
(957, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-21 17:00:02', NULL, 1, 0),
(958, 21, 9, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 19:45:01', NULL, 1, 0),
(959, 21, 9, 12, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 20:00:02', NULL, 1, 0),
(960, 24, 3, 12, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 20:15:02', NULL, 1, 0),
(961, 23, 8, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 20:30:01', NULL, 1, 0),
(962, 21, 9, 12, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 20:45:01', NULL, 1, 0),
(963, 22, 5, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 21:00:01', NULL, 1, 0),
(964, 24, 3, 12, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 21:15:01', NULL, 1, 0),
(965, 23, 8, 12, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 21:30:02', NULL, 1, 0),
(966, 21, 9, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 21:45:01', NULL, 1, 0),
(967, 24, 3, 12, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-21 22:00:01', NULL, 1, 0),
(968, 23, 8, 12, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:33:19', 0, 0, '2026-01-21 22:15:01', NULL, 1, 0),
(969, 21, 9, 12, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 07:23:35', 0, 0, '2026-01-21 22:30:02', NULL, 1, 0),
(970, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 13:05:01', NULL, 0, 1),
(971, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 13:15:01', NULL, 0, 1),
(972, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 13:30:01', NULL, 0, 1),
(973, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-22 14:25:01', NULL, 0, 1),
(974, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 14:35:02', NULL, 0, 1),
(975, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 14:50:01', NULL, 0, 1),
(976, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 15:00:02', NULL, 0, 1),
(977, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 15:10:01', NULL, 0, 1),
(978, 19, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-22 15:15:01', NULL, 0, 1),
(979, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 15:25:02', NULL, 0, 1),
(980, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 15:40:01', NULL, 0, 1),
(981, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 18:15:01', NULL, 1, 0),
(982, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-22 18:30:01', NULL, 1, 0),
(983, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 18:45:01', NULL, 1, 0),
(984, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 19:00:01', NULL, 1, 0),
(985, 17, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 19:15:01', NULL, 1, 0),
(986, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 19:30:01', NULL, 1, 0),
(987, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 19:45:01', NULL, 1, 0),
(988, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 20:00:01', NULL, 1, 0),
(989, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 20:15:01', NULL, 1, 0),
(990, 19, 9, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-22 20:30:01', NULL, 1, 0),
(991, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 20:45:02', NULL, 1, 0),
(992, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 21:00:02', NULL, 1, 0),
(993, 17, 8, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 21:15:01', NULL, 1, 0),
(994, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 21:30:01', NULL, 1, 0),
(995, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 21:45:01', NULL, 1, 0),
(996, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 22:00:02', NULL, 1, 0),
(997, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-22 22:15:01', NULL, 1, 0),
(998, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 22:30:02', NULL, 1, 0),
(999, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 22:45:01', NULL, 1, 0),
(1000, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-22 23:00:02', NULL, 1, 0),
(1001, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-22 23:15:01', NULL, 1, 0),
(1002, 3, 3, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 23:30:01', NULL, 1, 0),
(1003, 3, 3, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-22 23:45:01', NULL, 1, 0),
(1004, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 00:00:01', NULL, 1, 0),
(1005, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 03:15:01', NULL, 1, 0),
(1006, 3, 3, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 03:30:01', NULL, 1, 0),
(1007, 17, 8, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 03:45:01', NULL, 1, 0),
(1008, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:00:02', NULL, 1, 0),
(1009, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:05:02', NULL, 0, 1),
(1010, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 04:10:02', NULL, 0, 1),
(1011, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 04:11:38', NULL, 1, 0),
(1012, 6, 5, 10, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 04:11:39', NULL, 1, 0),
(1015, 14, 9, 10, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 04:11:42', NULL, 1, 0),
(1016, 22, 5, 12, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 04:11:42', NULL, 1, 0),
(1018, 19, 9, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 04:12:04', 0, 0, '2026-01-23 04:11:42', NULL, 1, 0),
(1019, 7, 3, 10, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 04:11:42', NULL, 1, 0),
(1020, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 04:15:01', NULL, 0, 1),
(1021, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 04:20:02', NULL, 0, 1),
(1022, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:30:01', NULL, 0, 1),
(1023, 17, 8, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:32:31', NULL, 0, 0),
(1024, 17, 8, 7, 'text', 'naber sdfsdfsdfsdfsdf', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:32:46', NULL, 0, 0),
(1025, 17, 8, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:33:10', NULL, 0, 0),
(1026, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:35:02', NULL, 0, 1),
(1027, 5, 5, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:36:28', NULL, 0, 0),
(1028, 5, 5, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:38:41', NULL, 0, 0),
(1029, 5, 5, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:49:48', NULL, 0, 0),
(1030, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:50:02', NULL, 0, 1),
(1031, 5, 5, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:50:03', NULL, 0, 0),
(1032, 5, 5, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:54:01', NULL, 0, 0),
(1033, 5, 5, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:54:13', NULL, 0, 0),
(1034, 5, 5, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:54:35', NULL, 0, 0),
(1035, 5, 5, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 04:54:44', NULL, 0, 0),
(1036, 17, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:55:01', NULL, 0, 1),
(1037, 17, 8, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:58:54', NULL, 0, 0),
(1038, 17, 8, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:59:39', NULL, 0, 0),
(1039, 17, 8, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 04:59:59', NULL, 0, 0),
(1040, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:00:02', NULL, 0, 1),
(1041, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:15:01', NULL, 0, 1),
(1042, 5, 5, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:18:57', NULL, 0, 0),
(1043, 5, 5, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:19:10', NULL, 0, 0),
(1044, 5, 5, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:19:22', NULL, 0, 0),
(1045, 5, 5, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:19:37', NULL, 0, 0),
(1046, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 05:20:01', NULL, 0, 1),
(1047, 5, 5, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:21:01', NULL, 0, 0),
(1048, 5, 5, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 05:21:13', NULL, 0, 0),
(1049, 17, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:25:02', NULL, 0, 1),
(1050, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 05:35:01', NULL, 0, 1),
(1051, 19, 9, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 05:42:59', NULL, 0, 0),
(1052, 19, 9, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 05:43:17', NULL, 0, 0),
(1053, 19, 9, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 05:43:25', NULL, 0, 0),
(1054, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 05:45:01', NULL, 0, 1),
(1055, 3, 3, 7, 'text', 'sdadasdasdasdasdasdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 05:54:03', NULL, 0, 0),
(1056, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:55:01', NULL, 0, 1),
(1057, 17, 8, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:56:24', NULL, 0, 0),
(1058, 17, 8, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:56:39', NULL, 0, 0),
(1059, 17, 8, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:56:48', NULL, 0, 0),
(1060, 17, 8, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 05:56:54', NULL, 0, 0),
(1061, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 06:00:02', NULL, 0, 1),
(1062, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 06:10:02', NULL, 0, 1),
(1063, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 06:25:02', NULL, 0, 1),
(1064, 3, 3, 7, 'text', 'SELAM DFDGDFGDFGDFGDFGFDG', NULL, 0, 0, NULL, 1, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 06:25:21', NULL, 0, 0),
(1065, 17, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 06:35:01', NULL, 0, 1),
(1066, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 06:45:02', NULL, 0, 1),
(1067, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 06:55:02', NULL, 0, 1),
(1068, 3, 3, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 07:10:01', NULL, 0, 1),
(1069, 3, 3, 7, 'text', 'selam asdasdasdasdasd', NULL, 0, 0, NULL, 1, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 07:23:49', NULL, 0, 0),
(1070, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 07:25:02', NULL, 0, 1),
(1071, 5, 5, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 07:40:01', NULL, 0, 1),
(1072, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 07:55:01', NULL, 0, 1),
(1073, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 08:35:02', NULL, 0, 1),
(1074, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 08:40:01', NULL, 0, 1),
(1075, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 08:45:01', NULL, 0, 1),
(1076, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 08:55:01', NULL, 0, 1),
(1077, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 09:06:55', 0, 0, '2026-01-23 09:05:02', NULL, 0, 1),
(1078, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 09:10:01', NULL, 0, 1),
(1079, 19, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 09:25:02', NULL, 0, 1),
(1080, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 09:40:02', NULL, 0, 1),
(1081, 19, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 10:25:01', NULL, 0, 1),
(1082, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 10:30:02', NULL, 0, 1),
(1083, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 10:35:01', NULL, 0, 1),
(1084, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 10:40:01', NULL, 0, 1),
(1085, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 10:50:01', NULL, 0, 1),
(1086, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 11:05:01', NULL, 0, 1),
(1087, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 12:30:01', NULL, 0, 1),
(1088, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 12:35:01', NULL, 0, 1),
(1089, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 12:50:02', NULL, 0, 1),
(1090, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:05:55', 0, 0, '2026-01-23 12:55:01', NULL, 0, 1),
(1091, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 13:10:01', NULL, 0, 1),
(1092, 19, 9, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 13:15:01', NULL, 0, 1),
(1093, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 13:20:02', NULL, 0, 1),
(1094, 5, 5, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:25:09', 0, 0, '2026-01-23 13:25:01', NULL, 0, 1),
(1095, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 13:30:01', NULL, 0, 1),
(1096, 17, 8, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 13:35:02', NULL, 0, 1),
(1097, 17, 8, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 13:40:01', NULL, 0, 1),
(1098, 19, 9, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 13:45:01', NULL, 0, 1),
(1099, 19, 9, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-23 13:49:12', 0, 0, '2026-01-23 13:49:01', NULL, 0, 0),
(1100, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 13:50:02', NULL, 0, 1),
(1101, 19, 9, 7, 'text', 'sen nasılsın iyimi sin', NULL, 0, 0, NULL, 1, 1, '2026-01-23 14:00:52', 0, 0, '2026-01-23 13:50:07', NULL, 0, 0),
(1102, 17, 8, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 13:58:23', 0, 0, '2026-01-23 13:55:01', NULL, 0, 1),
(1103, 19, 9, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:00:52', 0, 0, '2026-01-23 14:00:02', NULL, 0, 1),
(1104, 19, 9, 7, 'text', 'selam nasılsın', NULL, 0, 0, NULL, 1, 1, '2026-01-23 14:02:04', 0, 0, '2026-01-23 14:01:54', NULL, 0, 0),
(1105, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 14:05:01', NULL, 0, 1),
(1106, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-23 14:08:33', 0, 0, '2026-01-23 14:08:22', NULL, 0, 0),
(1107, 3, 3, 7, 'text', 'selam nasılsınız', NULL, 0, 0, NULL, 1, 1, '2026-01-23 14:09:08', 0, 0, '2026-01-23 14:09:00', NULL, 0, 0),
(1108, 17, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 14:10:02', NULL, 0, 1),
(1109, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 14:15:01', NULL, 0, 1),
(1110, 5, 5, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 14:20:01', NULL, 0, 1),
(1111, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 14:25:01', NULL, 0, 1),
(1112, 3, 3, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 14:30:08', 0, 0, '2026-01-23 14:30:02', NULL, 0, 1),
(1113, 5, 5, 7, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 14:35:02', NULL, 0, 1),
(1114, 17, 8, 7, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 14:40:02', NULL, 0, 1),
(1115, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:56:05', 0, 0, '2026-01-23 14:45:02', NULL, 0, 1),
(1116, 3, 3, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:56:05', 0, 0, '2026-01-23 15:00:02', NULL, 0, 1),
(1117, 19, 9, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 15:15:01', NULL, 0, 1),
(1118, 5, 5, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 17:45:01', NULL, 1, 0),
(1119, 19, 9, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 18:00:02', NULL, 1, 0),
(1120, 5, 5, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 18:15:02', NULL, 1, 0),
(1121, 17, 8, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 18:30:01', NULL, 1, 0),
(1122, 17, 8, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 18:45:01', NULL, 1, 0),
(1123, 19, 9, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 19:00:01', NULL, 1, 0),
(1124, 17, 8, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 19:15:01', NULL, 1, 0),
(1125, 5, 5, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 19:30:01', NULL, 1, 0),
(1126, 17, 8, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 19:45:02', NULL, 1, 0),
(1127, 17, 8, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 20:00:01', NULL, 1, 0),
(1128, 17, 8, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 20:15:01', NULL, 1, 0),
(1129, 19, 9, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 20:30:02', NULL, 1, 0),
(1132, 26, 2, 8, 'text', 'selam', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 20:34:25', NULL, 0, 0),
(1133, 26, 2, 8, 'text', 'selamın aleykum', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 20:34:55', NULL, 0, 0),
(1134, 27, 2, 5, 'text', 'nbr', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 20:35:09', NULL, 0, 0),
(1135, 26, 2, 8, 'text', 'as nber la yapraağam', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 20:35:27', NULL, 0, 0),
(1141, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 20:45:02', NULL, 1, 0),
(1144, 26, 2, 8, 'text', 'alo', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 20:45:22', NULL, 0, 0),
(1145, 26, 2, 8, 'gift', '{\"gift_id\":2,\"gift_name\":\"kalp\"}', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 20:45:37', NULL, 0, 0),
(1146, 26, 2, 8, 'gift', '{\"gift_id\":2,\"gift_name\":\"kalp\"}', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 20:46:13', NULL, 0, 0),
(1147, 26, 2, 8, 'text', 'heyy', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 20:46:47', NULL, 0, 0),
(1149, 28, 2, 9, 'text', 'selam', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 20:50:01', NULL, 0, 0),
(1150, 29, 2, 1, 'text', 'hi', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:03:40', 0, 0, '2026-01-23 20:50:58', NULL, 0, 0),
(1151, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 21:00:02', NULL, 1, 0),
(1152, 29, 2, 1, 'text', 'hey', NULL, 0, 0, NULL, NULL, 1, '2026-01-23 21:09:48', 0, 0, '2026-01-23 21:09:32', NULL, 0, 0),
(1153, 29, 1, 2, 'text', 'ne amk ne ne', NULL, 0, 0, NULL, 1, 1, '2026-01-23 21:09:58', 0, 0, '2026-01-23 21:09:57', NULL, 0, 0),
(1154, 28, 2, 9, 'text', 'selammmmmmmmmmmmmmmmmmmm', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:10:20', NULL, 0, 0),
(1155, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 21:15:01', NULL, 1, 0),
(1156, 30, 2, 13, 'text', 'kız nbr', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:28:09', NULL, 0, 0),
(1157, 30, 2, 13, 'text', 'iyi kız senden nbr', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:28:33', NULL, 0, 0),
(1158, 30, 2, 13, 'text', 'jeyyy', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:28:43', NULL, 0, 0),
(1159, 30, 2, 13, 'text', 'tey teyyyyyyyy', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:29:00', NULL, 0, 0),
(1160, 28, 2, 9, 'text', 'selammmmmmmmmmmmmmmmmmmmmmmm', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:29:28', NULL, 0, 0),
(1161, 19, 9, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 21:30:01', NULL, 1, 0),
(1162, 28, 2, 9, 'text', 'maşşşşşşşşşşşşşşşşşşşşşşşşş', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:31:04', NULL, 0, 0),
(1163, 30, 2, 13, 'text', 'broooo', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:32:15', NULL, 0, 0),
(1164, 30, 2, 13, 'text', 'hey', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:32:54', NULL, 0, 0),
(1165, 30, 2, 13, 'text', 'pişt', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:33:02', NULL, 0, 0),
(1166, 30, 2, 13, 'text', 'nevar nevar nevatrrr', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:33:37', NULL, 0, 0),
(1167, 30, 2, 13, 'text', 'ne varrrrrrrrrrrrrrrrrrrrrrrrrrrrr', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:33:55', NULL, 0, 0),
(1168, 28, 2, 9, 'text', 'hey', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:34:13', NULL, 0, 0),
(1169, 30, 2, 13, 'text', 'heydsdvfgffggg', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:34:32', NULL, 0, 0),
(1170, 30, 2, 13, 'text', 'huu', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:34:39', NULL, 0, 0),
(1171, 30, 2, 13, 'text', 'mayday', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:34:56', NULL, 0, 0),
(1172, 26, 2, 8, 'text', 'pilot', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:35:13', NULL, 0, 0),
(1173, 27, 2, 5, 'text', 'yavru', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:35:35', NULL, 0, 0),
(1174, 27, 2, 5, 'text', 'hi', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:36:45', NULL, 0, 0),
(1176, 5, 5, 7, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 21:45:01', NULL, 1, 0),
(1177, 26, 2, 8, 'text', 'hey', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 21:48:44', NULL, 0, 0),
(1178, 26, 2, 8, 'text', 'heyyyyyyyyhyyyy', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:49:02', NULL, 0, 0),
(1179, 27, 2, 5, 'text', 'selammmmmmmmmmmmmmmm', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-23 21:49:28', NULL, 0, 0),
(1180, 3, 3, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:56:05', 0, 0, '2026-01-23 22:00:01', NULL, 1, 0),
(1181, 27, 2, 5, 'text', 'heyyy', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-23 22:02:39', NULL, 0, 0),
(1182, 31, 13, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 22:15:02', NULL, 1, 0),
(1183, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 22:30:01', NULL, 1, 0),
(1184, 5, 5, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-23 22:45:02', NULL, 1, 0),
(1185, 31, 13, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-23 23:00:01', NULL, 1, 0),
(1186, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-23 23:15:01', NULL, 1, 0),
(1187, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-23 23:30:01', NULL, 1, 0),
(1188, 5, 5, 7, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:42:03', 0, 0, '2026-01-24 02:45:01', NULL, 1, 0),
(1189, 3, 3, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:56:05', 0, 0, '2026-01-24 03:00:01', NULL, 1, 0),
(1190, 31, 13, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 03:15:01', NULL, 1, 0),
(1191, 17, 8, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-24 03:30:02', NULL, 1, 0),
(1192, 19, 9, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-24 03:45:01', NULL, 1, 0),
(1193, 17, 8, 7, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-24 04:00:02', NULL, 1, 0),
(1194, 19, 9, 7, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-24 04:15:01', NULL, 1, 0),
(1195, 17, 8, 7, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-24 04:30:01', NULL, 1, 0),
(1196, 17, 8, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:48:39', 0, 0, '2026-01-24 04:45:02', NULL, 1, 0),
(1197, 31, 13, 7, 'text', 'Seninle konuşmak istiyorum 💬', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 05:00:01', NULL, 1, 0),
(1198, 32, 9, 14, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:39:56', 0, 0, '2026-01-24 05:10:01', NULL, 0, 1),
(1199, 32, 9, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:39:56', 0, 0, '2026-01-24 05:15:01', NULL, 0, 1),
(1200, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-24 05:15:01', NULL, 1, 0),
(1201, 19, 9, 7, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:40:58', 0, 0, '2026-01-24 05:30:01', NULL, 1, 0),
(1202, 33, 3, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 05:30:01', NULL, 0, 1),
(1203, 33, 3, 14, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 05:45:01', NULL, 0, 1),
(1204, 34, 8, 14, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 08:15:02', NULL, 1, 0),
(1205, 35, 5, 14, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 08:33:09', 0, 0, '2026-01-24 08:30:02', NULL, 1, 0),
(1206, 35, 5, 14, 'photo', 'messages/697483b0c08c1.png', NULL, 0, 0, NULL, 1, 1, '2026-01-24 08:33:09', 0, 0, '2026-01-24 08:32:48', NULL, 0, 0),
(1207, 33, 3, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 08:35:01', NULL, 0, 1),
(1208, 36, 13, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 08:40:02', NULL, 0, 1),
(1209, 33, 3, 14, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 08:45:01', NULL, 0, 1),
(1210, 34, 8, 14, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 08:50:02', NULL, 0, 1),
(1211, 35, 5, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:10:01', 0, 0, '2026-01-24 08:55:01', NULL, 0, 1),
(1212, 35, 5, 14, 'photo', 'messages/69748c3fa3fcd.png', NULL, 1, 5, NULL, 1, 1, '2026-01-24 09:10:01', 0, 0, '2026-01-24 09:09:19', NULL, 0, 0),
(1213, 34, 8, 14, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 09:10:02', NULL, 0, 1),
(1214, 35, 5, 14, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:20:07', 0, 0, '2026-01-24 09:20:01', NULL, 0, 1),
(1215, 32, 9, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:39:56', 0, 0, '2026-01-24 09:25:01', NULL, 0, 1),
(1216, 33, 3, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 09:30:01', NULL, 0, 1),
(1217, 35, 14, 5, 'text', 'gjjggjg', NULL, 0, 0, NULL, NULL, 0, NULL, 1, 0, '2026-01-24 09:32:25', NULL, 0, 0),
(1218, 32, 9, 14, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 09:39:56', 0, 0, '2026-01-24 09:35:01', NULL, 0, 1),
(1219, 34, 8, 14, 'text', 'Hey! Seni görmek güzel 🌟', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 09:40:01', NULL, 0, 1),
(1220, 34, 8, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 09:45:01', NULL, 0, 1),
(1221, 35, 5, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 09:50:01', NULL, 0, 1),
(1222, 36, 13, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 09:55:01', NULL, 0, 1),
(1225, 36, 13, 14, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 10:00:02', NULL, 0, 1),
(1226, 34, 8, 14, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:05:24', 0, 0, '2026-01-24 10:05:01', NULL, 0, 1),
(1227, 35, 5, 14, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 10:10:01', NULL, 0, 1),
(1228, 34, 8, 14, 'text', 'Merhaba! Hoş geldin 💕', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:26:45', 0, 0, '2026-01-24 10:20:01', NULL, 0, 1),
(1229, 32, 9, 14, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 10:30:01', NULL, 0, 1),
(1230, 32, 9, 14, 'gift', '{\"gift_id\":2,\"gift_name\":\"kalp\"}', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-24 10:32:22', NULL, 0, 0),
(1231, 36, 13, 14, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 10:35:01', NULL, 0, 1),
(1232, 36, 13, 14, 'photo', 'messages/6974a168ccde7.png', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-24 10:39:36', NULL, 0, 0),
(1233, 36, 13, 14, 'audio', 'messages/6974a17f41805.mp3', NULL, 1, 5, NULL, 1, 0, NULL, 0, 0, '2026-01-24 10:39:59', NULL, 0, 0),
(1234, 36, 13, 14, 'video', 'messages/6974a190f41cc.mp4', NULL, 0, 0, NULL, 1, 0, NULL, 0, 0, '2026-01-24 10:40:17', NULL, 0, 0),
(1235, 5, 5, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:45:26', 0, 0, '2026-01-24 10:45:01', NULL, 0, 1),
(1236, 37, 13, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 11:01:44', 0, 0, '2026-01-24 10:50:01', NULL, 0, 1),
(1237, 3, 3, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 10:56:05', 0, 0, '2026-01-24 10:55:01', NULL, 0, 1),
(1238, 17, 7, 8, 'gift', 'kalp', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 11:06:45', 105, 0, '2026-01-24 10:55:53', NULL, 0, 0),
(1239, 3, 7, 3, 'gift', 'kalp', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 11:06:52', 105, 0, '2026-01-24 10:56:13', NULL, 0, 0),
(1240, 3, 7, 3, 'gift', 'kalp', NULL, 0, 0, NULL, NULL, 1, '2026-01-24 11:06:52', 105, 0, '2026-01-24 10:56:38', NULL, 0, 0),
(1241, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 11:00:02', NULL, 0, 1),
(1242, 37, 7, 13, 'gift', 'kalp', NULL, 0, 0, NULL, NULL, 0, NULL, 105, 0, '2026-01-24 11:03:56', NULL, 0, 0),
(1243, 17, 8, 7, 'text', 'Merhaba, tanışmak ister misin?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 11:05:01', NULL, 0, 1),
(1244, 3, 3, 7, 'text', 'Selam, nasılsın? 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 11:20:01', NULL, 0, 1),
(1245, 19, 9, 7, 'text', 'Selam yakışıklı, nasılsın? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 11:35:01', NULL, 0, 1),
(1246, 33, 3, 14, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 13:45:01', NULL, 1, 0),
(1247, 32, 9, 14, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:00:02', NULL, 1, 0),
(1248, 3, 3, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:15:01', NULL, 1, 0),
(1249, 34, 8, 14, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:15:02', NULL, 1, 0),
(1250, 3, 3, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:30:02', NULL, 1, 0),
(1251, 36, 13, 14, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:30:02', NULL, 1, 0),
(1252, 37, 13, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:45:01', NULL, 1, 0),
(1253, 34, 8, 14, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 14:45:02', NULL, 1, 0),
(1254, 3, 3, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:00:01', NULL, 1, 0),
(1255, 36, 13, 14, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:00:02', NULL, 1, 0),
(1256, 19, 9, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:15:01', NULL, 1, 0),
(1257, 32, 9, 14, 'text', 'Seni düşünüyordum... 💭', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:15:02', NULL, 1, 0),
(1258, 17, 8, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:30:01', NULL, 1, 0),
(1259, 36, 13, 14, 'text', 'Selam! Bugün nasıl geçiyor?', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:30:02', NULL, 1, 0),
(1260, 5, 5, 7, 'text', 'Hey! You haven\'t been around for a while, I missed you 🥺', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:45:01', NULL, 1, 0);
INSERT INTO `messages` (`id`, `conversation_id`, `sender_id`, `receiver_id`, `message_type`, `content`, `media_path`, `is_locked`, `unlock_price`, `gift_id`, `sent_by_admin_id`, `is_read`, `read_at`, `credits_spent`, `credits_earned`, `created_at`, `admin_assigned_id`, `is_from_reminder_bot`, `is_from_welcome_bot`) VALUES
(1261, 34, 8, 14, 'text', 'Hey, uzun zamandır görüşemedik 😊', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 15:45:02', NULL, 1, 0),
(1262, 19, 9, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:00:01', NULL, 1, 0),
(1263, 32, 9, 14, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:00:02', NULL, 1, 0),
(1264, 3, 3, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:15:01', NULL, 1, 0),
(1265, 36, 13, 14, 'text', 'Merhaba, nasılsın? Seni özledim 💕', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:15:02', NULL, 1, 0),
(1266, 3, 3, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:30:01', NULL, 1, 0),
(1267, 34, 8, 14, 'text', 'Selam yakışıklı, neredesin? 😍', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:30:03', NULL, 1, 0),
(1268, 38, 15, 7, 'text', 'Where have you been? Come chat with me!', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:45:01', NULL, 1, 0),
(1269, 33, 3, 14, 'text', 'Ne yapıyorsun? Merak ettim...', NULL, 0, 0, NULL, NULL, 0, NULL, 0, 0, '2026-01-24 16:45:02', NULL, 1, 0);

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
  `priority` enum('low','normal','high') DEFAULT 'normal',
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

--
-- Tablo döküm verisi `notifications`
--

INSERT INTO `notifications` (`id`, `user_id`, `type`, `priority`, `title`, `body`, `data`, `reference_type`, `reference_id`, `is_read`, `read_at`, `push_sent`, `push_sent_at`, `created_at`) VALUES
(1, 3, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 2, 0, NULL, 0, NULL, '2025-12-22 12:40:58'),
(2, 3, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 3, 0, NULL, 0, NULL, '2025-12-22 12:41:10'),
(3, 3, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 4, 0, NULL, 0, NULL, '2025-12-22 12:42:11'),
(4, 3, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 6, 0, NULL, 0, NULL, '2025-12-22 12:58:20'),
(5, 3, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 7, 0, NULL, 0, NULL, '2025-12-22 13:08:42'),
(6, 1, 'message', 'normal', 'Yeni Mesaj', 'testt size mesaj gönderdi', NULL, 'message', 8, 0, NULL, 0, NULL, '2025-12-27 16:00:04'),
(7, 3, 'message', 'normal', 'Yeni Mesaj', 'KuzeyTest size mesaj gönderdi', NULL, 'message', 10, 0, NULL, 0, NULL, '2026-01-06 12:52:55'),
(9, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 0, NULL, '2026-01-11 14:59:41'),
(11, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 0, NULL, '2026-01-11 15:02:15'),
(13, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 15:06:52', '2026-01-11 15:06:51'),
(15, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 15:07:10', '2026-01-11 15:07:10'),
(17, 7, 'admin_broadcast', 'normal', 'test3', 'test3', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 15:07:15', '2026-01-11 15:07:15'),
(19, 7, 'admin_broadcast', 'normal', 'test4', 'test4', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 15:16:03', '2026-01-11 15:16:03'),
(20, 3, 'message', 'high', '💬 KuzeyTest', 'selam', '{\"sender_id\":\"7\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-11 15:29:18'),
(21, 7, 'message', 'high', '💬 testbot', 'selam nasılsınız', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:48:45', '2026-01-11 16:48:45'),
(22, 7, 'message', 'high', '💬 testbot', 'selam nasılsınız', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:49:11', '2026-01-11 16:49:11'),
(23, 7, 'message', 'high', '💬 testbot', 'selam nasılsınız', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:49:23', '2026-01-11 16:49:23'),
(24, 7, 'message', 'high', '💬 testbot', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:52:07', '2026-01-11 16:52:07'),
(25, 7, 'message', 'high', '💬 testbot', '🎥 Video gönderdi', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:53:35', '2026-01-11 16:53:34'),
(26, 7, 'message', 'high', '💬 testbot', '🎤 Sesli mesaj gönderdi', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 16:54:19', '2026-01-11 16:54:18'),
(27, 7, 'message', 'high', '💬 testbot', 'selam asdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 20:57:46', '2026-01-11 20:57:45'),
(28, 7, 'message', 'high', '💬 testbot', 'selam asdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 20:58:07', '2026-01-11 20:58:06'),
(29, 7, 'message', 'high', '💬 testbot', 'selam asdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 21:01:28', '2026-01-11 21:01:27'),
(30, 7, 'message', 'high', '💬 testbot', 'selam asdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 21:01:41', '2026-01-11 21:01:40'),
(32, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 22:06:47', '2026-01-11 22:06:47'),
(33, 7, 'message', 'high', '💬 test3', 'selsassfsdfsdfsdf', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-11 23:41:01', 1, '2026-01-11 23:36:39', '2026-01-11 23:36:39'),
(34, 7, 'message', 'high', '💬 test3', 'aasdasdasdasdasdada', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-14 19:32:14', 1, '2026-01-11 23:41:14', '2026-01-11 23:41:14'),
(35, 7, 'message', 'high', '💬 test3', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-14 19:32:14', 1, '2026-01-11 23:41:36', '2026-01-11 23:41:35'),
(36, 7, 'message', 'high', '💬 test3', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-14 19:32:14', 1, '2026-01-11 23:42:00', '2026-01-11 23:42:00'),
(37, 7, 'message', 'high', '💬 test3', 'sdfsdsdfsdfsdfsdfsdfsdfsdf', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-14 19:32:14', 1, '2026-01-11 23:42:14', '2026-01-11 23:42:14'),
(39, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-14 19:32:14', 1, '2026-01-11 23:42:47', '2026-01-11 23:42:46'),
(40, 7, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-16 13:12:53'),
(41, 10, 'admin_broadcast', 'normal', 'test', 'test', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-16 13:12:53'),
(43, 1, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"9\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:05:14'),
(44, 5, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"10\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:16:55'),
(45, 1, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"9\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:17:20'),
(46, 1, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"9\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:17:33'),
(47, 1, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"9\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:17:57'),
(48, 8, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"12\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:18:08'),
(49, 9, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"13\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:19:00'),
(50, 1, 'message', 'high', '💬 ufff', 'hi', '{\"sender_id\":\"11\",\"conversation_id\":\"9\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:22:39'),
(51, 9, 'message', 'high', '💬 ufff', 'selam', '{\"sender_id\":\"11\",\"conversation_id\":\"13\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-19 17:23:04'),
(52, 9, 'message', 'high', '💬 ufff', 'sa', '{\"sender_id\":\"11\",\"conversation_id\":\"13\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-20 18:43:52'),
(57, 9, 'message', 'high', '💬 ufff', 'çayın altına şu geldi', '{\"sender_id\":\"11\",\"conversation_id\":\"13\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-20 18:48:53'),
(60, 9, 'message', 'high', '💬 kuzeyazilim', 'selam', '{\"sender_id\":\"12\",\"conversation_id\":\"21\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-21 02:22:52'),
(61, 9, 'message', 'high', '💬 kuzeyazilim', 'selam', '{\"sender_id\":\"12\",\"conversation_id\":\"21\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-21 02:23:03'),
(62, 8, 'gift', 'normal', 'Hediye Aldınız!', 'kuzeyazilim size 🎁 kalp gönderdi!', NULL, 'gift', 1, 0, NULL, 0, NULL, '2026-01-21 04:07:00'),
(63, 9, 'message', 'high', '💬 kuzeyazilim', 'SELAM', '{\"sender_id\":\"12\",\"conversation_id\":\"21\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-21 04:07:16'),
(64, 8, 'message', 'high', '💬 kuzeyazilim', 'SELAÖ', '{\"sender_id\":\"12\",\"conversation_id\":\"23\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-21 04:07:31'),
(65, 8, 'gift', 'normal', 'Hediye Aldınız!', 'kuzeyazilim size 🎁 kalp gönderdi!', NULL, 'gift', 2, 0, NULL, 0, NULL, '2026-01-21 04:07:49'),
(66, 9, 'gift', 'normal', 'Hediye Aldınız!', 'kuzeyazilim size 🎁 kalp gönderdi!', NULL, 'gift', 3, 0, NULL, 0, NULL, '2026-01-21 04:52:59'),
(67, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:00:02'),
(68, 7, 'message', 'high', '💬 Fatma', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:05:02'),
(69, 7, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:09:15', '2026-01-23 04:09:15'),
(70, 10, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:09:15'),
(72, 12, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:09:16'),
(73, 7, 'message', 'high', '💬 testbot', 'Selam, nasılsın? 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:10:02'),
(74, 7, 'message', 'high', '💬 testbot', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:11:39', '2026-01-23 04:11:38'),
(75, 10, 'message', 'high', '💬 Elena', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"6\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:11:39'),
(78, 10, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"14\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:11:42'),
(79, 12, 'message', 'high', '💬 Elena', 'Selam! Bugün nasıl geçiyor?', '{\"sender_id\":\"5\",\"conversation_id\":\"22\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:11:42'),
(81, 7, 'message', 'high', '💬 Ayşe', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:11:42', '2026-01-23 04:11:42'),
(82, 10, 'message', 'high', '💬 testbot', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"3\",\"conversation_id\":\"7\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:11:42'),
(83, 7, 'message', 'high', '💬 testbot', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:15:01'),
(84, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:20:02'),
(85, 7, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:30:01', '2026-01-23 04:30:01'),
(86, 7, 'message', 'high', '💬 Fatma', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:32:31', '2026-01-23 04:32:31'),
(87, 7, 'message', 'high', '💬 Fatma', 'naber sdfsdfsdfsdfsdf', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:32:46', '2026-01-23 04:32:46'),
(88, 7, 'message', 'high', '💬 Fatma', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:33:11', '2026-01-23 04:33:10'),
(89, 7, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:33:22', '2026-01-23 04:33:22'),
(90, 10, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:33:22'),
(92, 12, 'admin_broadcast', 'normal', '.', '.', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 04:33:23'),
(93, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:35:02', '2026-01-23 04:35:02'),
(94, 7, 'message', 'high', '💬 Elena', 'sen nasılsın iyimi sin', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:36:29', '2026-01-23 04:36:28'),
(95, 7, 'message', 'high', '💬 Elena', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:38:41', '2026-01-23 04:38:41'),
(96, 7, 'message', 'high', '💬 Elena', 'selam nasılsın', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:49:48'),
(97, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:50:02'),
(98, 7, 'message', 'high', '💬 Elena', 'selam asdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 04:50:03'),
(99, 7, 'message', 'high', '💬 Elena', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:54:01', '2026-01-23 04:54:01'),
(100, 7, 'message', 'high', '💬 Elena', 'sen nasılsın iyimi sin', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:54:14', '2026-01-23 04:54:13'),
(101, 7, 'message', 'high', '💬 Elena', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:54:35', '2026-01-23 04:54:35'),
(102, 7, 'message', 'high', '💬 Elena', 'selam nasılsın', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:54:45', '2026-01-23 04:54:44'),
(103, 7, 'message', 'high', '💬 Fatma', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:55:02', '2026-01-23 04:55:01'),
(104, 7, 'message', 'high', '💬 Fatma', 'sen nasılsın iyimi sin', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:58:54', '2026-01-23 04:58:54'),
(105, 7, 'message', 'high', '💬 Fatma', 'selam nasılsın', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:59:39', '2026-01-23 04:59:39'),
(106, 7, 'message', 'high', '💬 Fatma', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 04:59:59', '2026-01-23 04:59:59'),
(107, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:00:02', '2026-01-23 05:00:02'),
(108, 7, 'message', 'high', '💬 Elena', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:15:01'),
(109, 7, 'message', 'high', '💬 Elena', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:18:57'),
(110, 7, 'message', 'high', '💬 Elena', 'sen nasılsın iyimi sin', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:19:10'),
(111, 7, 'message', 'high', '💬 Elena', 'selam nasılsın', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:19:22'),
(112, 7, 'message', 'high', '💬 Elena', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:19:37'),
(113, 7, 'message', 'high', '💬 testbot', 'Selam, nasılsın? 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:20:01'),
(114, 7, 'message', 'high', '💬 Elena', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:21:02', '2026-01-23 05:21:01'),
(115, 7, 'message', 'high', '💬 Elena', 'selam asdasdasdasdasd', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:21:13', '2026-01-23 05:21:13'),
(116, 7, 'message', 'high', '💬 Fatma', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:25:02', '2026-01-23 05:25:02'),
(117, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:35:02', '2026-01-23 05:35:01'),
(118, 7, 'message', 'high', '💬 Ayşe', 'sen nasılsın iyimi sin', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:42:59', '2026-01-23 05:42:59'),
(119, 7, 'message', 'high', '💬 Ayşe', 'selam nasılsın', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:43:17', '2026-01-23 05:43:17'),
(120, 7, 'message', 'high', '💬 Ayşe', 'selam nasılsınız', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:43:25', '2026-01-23 05:43:25'),
(121, 7, 'message', 'high', '💬 testbot', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:45:02', '2026-01-23 05:45:01'),
(122, 7, 'message', 'high', '💬 testbot', 'sdadasdasdasdasdasdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:54:03'),
(123, 7, 'message', 'high', '💬 Fatma', 'Selam, nasılsın? 😊', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:55:01'),
(124, 7, 'message', 'high', '💬 Fatma', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 05:56:24'),
(125, 7, 'message', 'high', '💬 Fatma', 'selam asdasdasdasdasd', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:56:40', '2026-01-23 05:56:39'),
(126, 7, 'message', 'high', '💬 Fatma', 'sen nasılsın iyimi sin', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:56:48', '2026-01-23 05:56:48'),
(127, 7, 'message', 'high', '💬 Fatma', 'selam nasılsın', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 05:56:54', '2026-01-23 05:56:54'),
(128, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 1, '2026-01-23 06:00:02', '2026-01-23 06:00:02'),
(129, 7, 'message', 'high', '💬 Elena', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 06:22:19', 0, NULL, '2026-01-23 06:10:02'),
(130, 7, 'message', 'high', '💬 testbot', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 06:25:02', '2026-01-23 06:25:02'),
(131, 7, 'message', 'high', '💬 testbot', 'SELAM DFDGDFGDFGDFGDFGFDG', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 06:25:21', '2026-01-23 06:25:21'),
(132, 7, 'message', 'high', '💬 Fatma', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 06:35:02', '2026-01-23 06:35:01'),
(133, 7, 'message', 'high', '💬 Ayşe', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 06:45:02', '2026-01-23 06:45:02'),
(134, 7, 'message', 'high', '💬 Elena', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 06:55:02', '2026-01-23 06:55:02'),
(135, 7, 'message', 'high', '💬 testbot', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 07:23:12', 1, '2026-01-23 07:10:02', '2026-01-23 07:10:01'),
(136, 7, 'message', 'high', '💬 testbot', 'selam asdasdasdasdasd', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 07:23:49', '2026-01-23 07:23:49'),
(137, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 07:25:02', '2026-01-23 07:25:02'),
(138, 7, 'message', 'high', '💬 Elena', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 07:40:02', '2026-01-23 07:40:01'),
(139, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 07:55:02', '2026-01-23 07:55:01'),
(140, 7, 'message', 'high', '💬 Elena', 'Selam, nasılsın? 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 08:35:02', '2026-01-23 08:35:02'),
(141, 7, 'message', 'high', '💬 Ayşe', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 08:40:12', 1, '2026-01-23 08:40:02', '2026-01-23 08:40:01'),
(142, 7, 'message', 'high', '💬 Ayşe', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 08:45:02', '2026-01-23 08:45:01'),
(143, 7, 'message', 'high', '💬 Elena', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 08:55:02', '2026-01-23 08:55:01'),
(144, 7, 'message', 'high', '💬 testbot', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 09:05:02', '2026-01-23 09:05:02'),
(145, 7, 'message', 'high', '💬 testbot', 'Selam, nasılsın? 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 09:10:02', '2026-01-23 09:10:01'),
(146, 7, 'message', 'high', '💬 Ayşe', 'Selam, nasılsın? 😊', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 09:25:02', '2026-01-23 09:25:02'),
(147, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 09:40:02', '2026-01-23 09:40:02'),
(148, 7, 'message', 'high', '💬 Ayşe', 'Selam, nasılsın? 😊', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 10:25:02', '2026-01-23 10:25:01'),
(149, 7, 'message', 'high', '💬 testbot', 'Selam, nasılsın? 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 10:30:02'),
(150, 7, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 10:35:02', '2026-01-23 10:35:01'),
(151, 7, 'message', 'high', '💬 Ayşe', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 10:40:02', '2026-01-23 10:40:01'),
(152, 7, 'message', 'high', '💬 Elena', 'Selam, nasılsın? 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 10:50:02', '2026-01-23 10:50:01'),
(153, 7, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 11:05:02', '2026-01-23 11:05:01'),
(154, 7, 'message', 'high', '💬 testbot', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 12:30:02', '2026-01-23 12:30:01'),
(155, 7, 'message', 'high', '💬 testbot', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 12:35:02', '2026-01-23 12:35:01'),
(156, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 12:50:02', '2026-01-23 12:50:02'),
(157, 7, 'message', 'high', '💬 Elena', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 12:55:02', '2026-01-23 12:55:01'),
(158, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:10:02', '2026-01-23 13:10:01'),
(159, 7, 'message', 'high', '💬 Ayşe', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:15:02', '2026-01-23 13:15:01'),
(160, 7, 'message', 'high', '💬 testbot', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:20:02', '2026-01-23 13:20:02'),
(161, 7, 'message', 'high', '💬 Elena', 'Selam, nasılsın? 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:25:01', '2026-01-23 13:25:01'),
(162, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:30:01', '2026-01-23 13:30:01'),
(163, 7, 'message', 'high', '💬 Fatma', 'Selam, nasılsın? 😊', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:35:02', '2026-01-23 13:35:02'),
(164, 7, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:40:02', '2026-01-23 13:40:01'),
(165, 7, 'message', 'high', '💬 Ayşe', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 13:45:01'),
(166, 7, 'message', 'high', '💬 Ayşe', 'selam nasılsınız', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 13:49:01'),
(167, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 13:50:02'),
(168, 7, 'message', 'high', '💬 Ayşe', 'sen nasılsın iyimi sin', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 13:50:08'),
(169, 7, 'message', 'high', '💬 Fatma', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 13:55:02', '2026-01-23 13:55:01'),
(170, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:00:02', '2026-01-23 14:00:02'),
(171, 7, 'message', 'high', '💬 Ayşe', 'selam nasılsın', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:01:55', '2026-01-23 14:01:54'),
(172, 7, 'message', 'high', '💬 testbot', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:05:01', '2026-01-23 14:05:01'),
(173, 7, 'message', 'high', '💬 testbot', 'selam nasılsınız', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:08:23', '2026-01-23 14:08:22'),
(174, 7, 'message', 'high', '💬 testbot', 'selam nasılsınız', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:09:00', '2026-01-23 14:09:00'),
(175, 7, 'message', 'high', '💬 Fatma', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:10:02', '2026-01-23 14:10:02'),
(176, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:15:02', '2026-01-23 14:15:01'),
(177, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:20:02', '2026-01-23 14:20:01'),
(178, 7, 'message', 'high', '💬 Elena', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:25:01', '2026-01-23 14:25:01'),
(179, 7, 'message', 'high', '💬 testbot', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:30:05', '2026-01-23 14:30:02'),
(180, 7, 'message', 'high', '💬 Elena', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:35:02', '2026-01-23 14:35:02'),
(181, 7, 'message', 'high', '💬 Fatma', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:40:02', '2026-01-23 14:40:02'),
(182, 7, 'message', 'high', '💬 testbot', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 14:45:02', '2026-01-23 14:45:02'),
(183, 7, 'message', 'high', '💬 testbot', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 15:00:02', '2026-01-23 15:00:02'),
(184, 7, 'message', 'high', '💬 Ayşe', 'Selam, nasılsın? 😊', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 15:15:02', '2026-01-23 15:15:01'),
(185, 7, 'message', 'high', '💬 Elena', 'Where have you been? Come chat with me!', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 17:45:02', '2026-01-23 17:45:01'),
(186, 7, 'message', 'high', '💬 Ayşe', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 18:00:02', '2026-01-23 18:00:02'),
(187, 7, 'message', 'high', '💬 Elena', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 18:15:02', '2026-01-23 18:15:02'),
(188, 7, 'message', 'high', '💬 Fatma', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 18:30:02', '2026-01-23 18:30:01'),
(189, 7, 'message', 'high', '💬 Fatma', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 18:45:01', '2026-01-23 18:45:01'),
(190, 7, 'message', 'high', '💬 Ayşe', 'Where have you been? Come chat with me!', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 19:00:02', '2026-01-23 19:00:01'),
(191, 7, 'message', 'high', '💬 Fatma', 'Where have you been? Come chat with me!', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 19:15:01', '2026-01-23 19:15:01'),
(192, 7, 'message', 'high', '💬 Elena', 'Where have you been? Come chat with me!', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 19:30:02', '2026-01-23 19:30:01'),
(193, 7, 'message', 'high', '💬 Fatma', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 19:45:02', '2026-01-23 19:45:02'),
(194, 7, 'message', 'high', '💬 Fatma', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 20:00:02', '2026-01-23 20:00:01'),
(195, 7, 'message', 'high', '💬 Fatma', 'Where have you been? Come chat with me!', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 20:15:11', '2026-01-23 20:15:01'),
(196, 7, 'message', 'high', '💬 Ayşe', 'Where have you been? Come chat with me!', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 20:30:02', '2026-01-23 20:30:02'),
(197, 9, 'message', 'high', '💬 Admin1', 'selam', '{\"sender_id\":\"2\",\"conversation_id\":\"25\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:32:54'),
(198, 9, 'message', 'high', '💬 Admin1', 'selammmmmmmmm', '{\"sender_id\":\"2\",\"conversation_id\":\"25\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:33:40'),
(199, 8, 'message', 'high', '💬 Admin1', 'selam', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:34:25'),
(200, 8, 'message', 'high', '💬 Admin1', 'selamın aleykum', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:34:55'),
(201, 5, 'message', 'high', '💬 Admin1', 'nbr', '{\"sender_id\":\"2\",\"conversation_id\":\"27\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:35:09'),
(202, 8, 'message', 'high', '💬 Admin1', 'as nber la yapraağam', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:35:27'),
(203, 9, 'message', 'high', '💬 Admin1', 'la la la la la la la la', '{\"sender_id\":\"2\",\"conversation_id\":\"25\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:35:50'),
(204, 9, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 5, 0, NULL, 0, NULL, '2026-01-23 20:37:34'),
(205, 8, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 6, 0, NULL, 0, NULL, '2026-01-23 20:37:56'),
(206, 9, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 8, 0, NULL, 0, NULL, '2026-01-23 20:38:24'),
(207, 8, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 9, 0, NULL, 0, NULL, '2026-01-23 20:38:32'),
(208, 9, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 10, 0, NULL, 0, NULL, '2026-01-23 20:38:45'),
(209, 9, 'message', 'high', '💬 Admin1', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"2\",\"conversation_id\":\"25\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:39:58'),
(210, 9, 'message', 'high', '💬 Admin1', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"2\",\"conversation_id\":\"25\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:40:44'),
(211, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 20:45:02', '2026-01-23 20:45:02'),
(212, 8, 'message', 'high', '💬 Admin1', 'alo', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:45:22'),
(213, 8, 'message', 'high', '💬 Admin1', 'heyy', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:46:47'),
(214, 9, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 12, 0, NULL, 0, NULL, '2026-01-23 20:47:54'),
(215, 8, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 13, 0, NULL, 0, NULL, '2026-01-23 20:48:33'),
(216, 9, 'message', 'high', '💬 Admin1', 'selam', '{\"sender_id\":\"2\",\"conversation_id\":\"28\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:50:01'),
(217, 1, 'message', 'high', '💬 Admin1', 'hi', '{\"sender_id\":\"2\",\"conversation_id\":\"29\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 20:50:58'),
(218, 8, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 14, 0, NULL, 0, NULL, '2026-01-23 20:55:29'),
(219, 7, 'message', 'high', '💬 Ayşe', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:00:03', '2026-01-23 21:00:02'),
(220, 3, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 15, 0, NULL, 0, NULL, '2026-01-23 21:02:40'),
(221, 1, 'message', 'high', '💬 Admin1', 'hey', '{\"sender_id\":\"2\",\"conversation_id\":\"29\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:09:32'),
(222, 2, 'message', 'high', '💬 SuperAdmin', 'ne amk ne ne', '{\"sender_id\":\"1\",\"conversation_id\":\"29\",\"screen\":\"chat\"}', NULL, NULL, 1, '2026-01-23 21:11:37', 1, '2026-01-23 21:09:57', '2026-01-23 21:09:57'),
(223, 9, 'message', 'high', '💬 Admin1', 'selammmmmmmmmmmmmmmmmmmm', '{\"sender_id\":\"2\",\"conversation_id\":\"28\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:10:20'),
(224, 7, 'admin_broadcast', 'normal', 'heyyy', 'hey heyyyyy', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:11:23', '2026-01-23 21:11:23'),
(225, 10, 'admin_broadcast', 'normal', 'heyyy', 'hey heyyyyy', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:11:23'),
(226, 12, 'admin_broadcast', 'normal', 'heyyy', 'hey heyyyyy', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:11:23'),
(227, 7, 'admin_broadcast', 'normal', 'gel bakalım', 'gelsene gel gel', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:11:53', '2026-01-23 21:11:52'),
(228, 10, 'admin_broadcast', 'normal', 'gel bakalım', 'gelsene gel gel', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:11:53'),
(229, 12, 'admin_broadcast', 'normal', 'gel bakalım', 'gelsene gel gel', '{\"screen\":\"home\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:11:53'),
(230, 7, 'message', 'high', '💬 Ayşe', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:15:02', '2026-01-23 21:15:01'),
(231, 13, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 16, 0, NULL, 0, NULL, '2026-01-23 21:27:21'),
(232, 13, 'message', 'high', '💬 Admin1', 'kız nbr', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:28:09'),
(233, 13, 'message', 'high', '💬 Admin1', 'iyi kız senden nbr', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:28:33'),
(234, 13, 'message', 'high', '💬 Admin1', 'jeyyy', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:28:43'),
(235, 13, 'message', 'high', '💬 Admin1', 'tey teyyyyyyyy', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:29:00'),
(236, 9, 'message', 'high', '💬 Admin1', 'selammmmmmmmmmmmmmmmmmmmmmmm', '{\"sender_id\":\"2\",\"conversation_id\":\"28\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:29:28'),
(237, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:30:02', '2026-01-23 21:30:01'),
(238, 13, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 17, 0, NULL, 0, NULL, '2026-01-23 21:30:47'),
(239, 9, 'message', 'high', '💬 Admin1', 'maşşşşşşşşşşşşşşşşşşşşşşşşş', '{\"sender_id\":\"2\",\"conversation_id\":\"28\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:31:04'),
(240, 13, 'message', 'high', '💬 Admin1', 'broooo', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:32:15'),
(241, 13, 'message', 'high', '💬 Admin1', 'hey', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:32:54'),
(242, 13, 'message', 'high', '💬 Admin1', 'pişt', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:33:02'),
(243, 13, 'message', 'high', '💬 Admin1', 'nevar nevar nevatrrr', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:33:37'),
(244, 13, 'message', 'high', '💬 Admin1', 'ne varrrrrrrrrrrrrrrrrrrrrrrrrrrrr', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:33:55'),
(245, 9, 'message', 'high', '💬 Admin1', 'hey', '{\"sender_id\":\"2\",\"conversation_id\":\"28\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:34:13'),
(246, 13, 'message', 'high', '💬 Admin1', 'heydsdvfgffggg', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:34:32'),
(247, 13, 'message', 'high', '💬 Admin1', 'huu', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:34:39'),
(248, 13, 'message', 'high', '💬 Admin1', 'mayday', '{\"sender_id\":\"2\",\"conversation_id\":\"30\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:34:56'),
(249, 8, 'message', 'high', '💬 Admin1', 'pilot', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:35:13'),
(250, 5, 'message', 'high', '💬 Admin1', 'yavru', '{\"sender_id\":\"2\",\"conversation_id\":\"27\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:35:35'),
(251, 5, 'message', 'high', '💬 Admin1', 'hi', '{\"sender_id\":\"2\",\"conversation_id\":\"27\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:36:45'),
(252, 7, 'message', 'high', '💬 Elena', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 21:45:01', '2026-01-23 21:45:01'),
(253, 8, 'message', 'high', '💬 Admin1', 'hey', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:48:44'),
(254, 8, 'message', 'high', '💬 Admin1', 'heyyyyyyyyhyyyy', '{\"sender_id\":\"2\",\"conversation_id\":\"26\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:49:02'),
(255, 5, 'message', 'high', '💬 Admin1', 'selammmmmmmmmmmmmmmm', '{\"sender_id\":\"2\",\"conversation_id\":\"27\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 21:49:28'),
(256, 7, 'message', 'high', '💬 testbot', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 22:00:02', '2026-01-23 22:00:01'),
(257, 5, 'message', 'high', '💬 Admin1', 'heyyy', '{\"sender_id\":\"2\",\"conversation_id\":\"27\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-23 22:02:39'),
(258, 3, 'gift', 'normal', 'Hediye Aldınız!', 'Admin1 size 🎁 kalp gönderdi!', NULL, 'gift', 19, 0, NULL, 0, NULL, '2026-01-23 22:03:20'),
(259, 7, 'message', 'high', '💬 mersi', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"13\",\"conversation_id\":\"31\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 22:15:02', '2026-01-23 22:15:02'),
(260, 7, 'message', 'high', '💬 Fatma', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 22:30:02', '2026-01-23 22:30:01'),
(261, 7, 'message', 'high', '💬 Elena', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 22:45:02', '2026-01-23 22:45:02'),
(262, 7, 'message', 'high', '💬 mersi', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"13\",\"conversation_id\":\"31\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 23:00:01', '2026-01-23 23:00:01'),
(263, 7, 'message', 'high', '💬 Fatma', 'Selam! Bugün nasıl geçiyor?', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 23:15:02', '2026-01-23 23:15:01'),
(264, 7, 'message', 'high', '💬 Ayşe', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-23 23:30:02', '2026-01-23 23:30:01'),
(265, 7, 'message', 'high', '💬 Elena', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 02:45:02', '2026-01-24 02:45:01'),
(266, 7, 'message', 'high', '💬 testbot', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 03:00:02', '2026-01-24 03:00:01'),
(267, 7, 'message', 'high', '💬 mersi', 'Selam! Bugün nasıl geçiyor?', '{\"sender_id\":\"13\",\"conversation_id\":\"31\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 03:15:02', '2026-01-24 03:15:01'),
(268, 7, 'message', 'high', '💬 Fatma', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 03:30:02', '2026-01-24 03:30:02'),
(269, 7, 'message', 'high', '💬 Ayşe', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 03:45:02', '2026-01-24 03:45:01'),
(270, 7, 'message', 'high', '💬 Fatma', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 04:00:02', '2026-01-24 04:00:02'),
(271, 7, 'message', 'high', '💬 Ayşe', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 04:15:02', '2026-01-24 04:15:01'),
(272, 7, 'message', 'high', '💬 Fatma', 'Selam! Bugün nasıl geçiyor?', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 04:30:02', '2026-01-24 04:30:01'),
(273, 7, 'message', 'high', '💬 Fatma', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 04:45:02', '2026-01-24 04:45:02'),
(274, 7, 'message', 'high', '💬 mersi', 'Seninle konuşmak istiyorum 💬', '{\"sender_id\":\"13\",\"conversation_id\":\"31\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 05:00:02', '2026-01-24 05:00:01'),
(275, 14, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 05:10:01'),
(276, 14, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 05:15:01');
INSERT INTO `notifications` (`id`, `user_id`, `type`, `priority`, `title`, `body`, `data`, `reference_type`, `reference_id`, `is_read`, `read_at`, `push_sent`, `push_sent_at`, `created_at`) VALUES
(277, 7, 'message', 'high', '💬 Ayşe', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 05:15:01', '2026-01-24 05:15:01'),
(278, 7, 'message', 'high', '💬 Ayşe', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 05:30:02', '2026-01-24 05:30:01'),
(279, 14, 'message', 'high', '💬 testbot', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 05:30:01'),
(280, 14, 'message', 'high', '💬 testbot', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 05:45:01'),
(281, 14, 'message', 'high', '💬 Fatma', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:15:02'),
(282, 14, 'message', 'high', '💬 Elena', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:30:02'),
(283, 14, 'message', 'high', '💬 Elena', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:32:48'),
(284, 14, 'message', 'high', '💬 testbot', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:35:01'),
(285, 14, 'message', 'high', '💬 mersi', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:40:02'),
(286, 14, 'message', 'high', '💬 testbot', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:45:01'),
(287, 14, 'message', 'high', '💬 Fatma', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:50:02'),
(288, 14, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 08:55:01'),
(289, 14, 'message', 'high', '💬 Elena', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 09:09:19'),
(290, 14, 'message', 'high', '💬 Fatma', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:10:02', '2026-01-24 09:10:02'),
(291, 14, 'message', 'high', '💬 Elena', 'Selam, nasılsın? 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:20:02', '2026-01-24 09:20:01'),
(292, 14, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:25:02', '2026-01-24 09:25:01'),
(293, 14, 'message', 'high', '💬 testbot', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:30:01', '2026-01-24 09:30:01'),
(294, 5, 'message', 'high', '💬 kuzeytest1', 'gjjggjg', '{\"sender_id\":\"14\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 09:32:25'),
(295, 14, 'message', 'high', '💬 Ayşe', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:35:02', '2026-01-24 09:35:01'),
(296, 14, 'message', 'high', '💬 Fatma', 'Hey! Seni görmek güzel 🌟', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:40:02', '2026-01-24 09:40:01'),
(297, 14, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:45:02', '2026-01-24 09:45:01'),
(298, 14, 'message', 'high', '💬 Elena', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:50:02', '2026-01-24 09:50:01'),
(299, 14, 'message', 'high', '💬 mersi', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 09:55:01', '2026-01-24 09:55:01'),
(300, 14, 'message', 'high', '💬 mersi', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:00:02', '2026-01-24 10:00:02'),
(301, 14, 'message', 'high', '💬 Fatma', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:05:02', '2026-01-24 10:05:01'),
(302, 14, 'message', 'high', '💬 Elena', 'Selam, nasılsın? 😊', '{\"sender_id\":\"5\",\"conversation_id\":\"35\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:10:01', '2026-01-24 10:10:01'),
(303, 14, 'message', 'high', '💬 Fatma', 'Merhaba! Hoş geldin 💕', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:20:02', '2026-01-24 10:20:01'),
(304, 14, 'message', 'high', '💬 Ayşe', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:30:02', '2026-01-24 10:30:01'),
(305, 14, 'message', 'high', '💬 mersi', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:35:01', '2026-01-24 10:35:01'),
(306, 14, 'message', 'high', '💬 mersi', '📷 Fotoğraf gönderdi', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:39:37', '2026-01-24 10:39:36'),
(307, 14, 'message', 'high', '💬 mersi', '🎤 Sesli mesaj gönderdi', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:39:59', '2026-01-24 10:39:59'),
(308, 14, 'message', 'high', '💬 mersi', '🎥 Video gönderdi', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:40:17', '2026-01-24 10:40:17'),
(309, 7, 'message', 'high', '💬 Elena', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:45:02', '2026-01-24 10:45:01'),
(310, 7, 'message', 'high', '💬 mersi', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"13\",\"conversation_id\":\"37\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:50:02', '2026-01-24 10:50:01'),
(311, 7, 'message', 'high', '💬 testbot', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 10:55:01', '2026-01-24 10:55:01'),
(312, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 11:00:02', '2026-01-24 11:00:02'),
(313, 7, 'message', 'high', '💬 Fatma', 'Merhaba, tanışmak ister misin?', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 11:05:02', '2026-01-24 11:05:01'),
(314, 7, 'message', 'high', '💬 testbot', 'Selam, nasılsın? 😊', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 11:20:01', '2026-01-24 11:20:01'),
(315, 7, 'message', 'high', '💬 Ayşe', 'Selam yakışıklı, nasılsın? 😍', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 11:35:02', '2026-01-24 11:35:01'),
(316, 14, 'message', 'high', '💬 testbot', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 13:45:01'),
(317, 14, 'message', 'high', '💬 Ayşe', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 14:00:02'),
(318, 7, 'message', 'high', '💬 testbot', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 14:15:02', '2026-01-24 14:15:01'),
(319, 14, 'message', 'high', '💬 Fatma', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 14:15:02'),
(320, 7, 'message', 'high', '💬 testbot', 'Where have you been? Come chat with me!', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 14:30:02', '2026-01-24 14:30:02'),
(321, 14, 'message', 'high', '💬 mersi', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 14:30:02'),
(322, 7, 'message', 'high', '💬 mersi', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"13\",\"conversation_id\":\"37\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 14:45:02', '2026-01-24 14:45:01'),
(323, 14, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 14:45:02'),
(324, 7, 'message', 'high', '💬 testbot', 'Where have you been? Come chat with me!', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 15:00:02', '2026-01-24 15:00:01'),
(325, 14, 'message', 'high', '💬 mersi', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 15:00:02'),
(326, 7, 'message', 'high', '💬 Ayşe', 'Where have you been? Come chat with me!', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 15:15:02', '2026-01-24 15:15:01'),
(327, 14, 'message', 'high', '💬 Ayşe', 'Seni düşünüyordum... 💭', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 15:15:02'),
(328, 7, 'message', 'high', '💬 Fatma', 'Where have you been? Come chat with me!', '{\"sender_id\":\"8\",\"conversation_id\":\"17\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 15:30:02', '2026-01-24 15:30:01'),
(329, 14, 'message', 'high', '💬 mersi', 'Selam! Bugün nasıl geçiyor?', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 15:30:02'),
(330, 7, 'message', 'high', '💬 Elena', 'Hey! You haven\'t been around for a while, I missed', '{\"sender_id\":\"5\",\"conversation_id\":\"5\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 15:45:02', '2026-01-24 15:45:01'),
(331, 14, 'message', 'high', '💬 Fatma', 'Hey, uzun zamandır görüşemedik 😊', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 15:45:02'),
(332, 7, 'message', 'high', '💬 Ayşe', 'Where have you been? Come chat with me!', '{\"sender_id\":\"9\",\"conversation_id\":\"19\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 16:00:02', '2026-01-24 16:00:01'),
(333, 14, 'message', 'high', '💬 Ayşe', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"9\",\"conversation_id\":\"32\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 16:00:02'),
(334, 7, 'message', 'high', '💬 testbot', 'Where have you been? Come chat with me!', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 16:15:02', '2026-01-24 16:15:01'),
(335, 14, 'message', 'high', '💬 mersi', 'Merhaba, nasılsın? Seni özledim 💕', '{\"sender_id\":\"13\",\"conversation_id\":\"36\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 16:15:02'),
(336, 7, 'message', 'high', '💬 testbot', 'Where have you been? Come chat with me!', '{\"sender_id\":\"3\",\"conversation_id\":\"3\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 16:30:03', '2026-01-24 16:30:01'),
(337, 14, 'message', 'high', '💬 Fatma', 'Selam yakışıklı, neredesin? 😍', '{\"sender_id\":\"8\",\"conversation_id\":\"34\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 16:30:03'),
(338, 7, 'message', 'high', '💬 test', 'Where have you been? Come chat with me!', '{\"sender_id\":\"15\",\"conversation_id\":\"38\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 1, '2026-01-24 16:45:02', '2026-01-24 16:45:01'),
(339, 14, 'message', 'high', '💬 testbot', 'Ne yapıyorsun? Merak ettim...', '{\"sender_id\":\"3\",\"conversation_id\":\"33\",\"screen\":\"chat\"}', NULL, NULL, 0, NULL, 0, NULL, '2026-01-24 16:45:02');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `notification_settings`
--

CREATE TABLE `notification_settings` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL COMMENT 'Kullanıcı ID',
  `match_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Eşleşme bildirimleri',
  `message_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Mesaj bildirimleri',
  `like_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Beğeni bildirimleri',
  `gift_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Hediye bildirimleri',
  `call_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Arama bildirimleri',
  `story_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Story bildirimleri',
  `credit_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Kredi bildirimleri',
  `marketing_enabled` tinyint(1) UNSIGNED DEFAULT 0 COMMENT 'Pazarlama bildirimleri',
  `push_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Tüm push bildirimleri',
  `sound_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Bildirim sesi',
  `vibration_enabled` tinyint(1) UNSIGNED DEFAULT 1 COMMENT 'Titreşim',
  `quiet_hours_enabled` tinyint(1) UNSIGNED DEFAULT 0 COMMENT 'Sessiz saatler aktif mi',
  `quiet_start_time` time DEFAULT NULL COMMENT 'Sessiz saat başlangıç (örn: 22:00)',
  `quiet_end_time` time DEFAULT NULL COMMENT 'Sessiz saat bitiş (örn: 08:00)',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Kullanıcı bildirim tercihleri';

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
(71, 12, '5f29d4b8f69427ef6d4a02a58a39ae7264b599fc5323ef80da3a8bfe02e8e8dc', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36', '88.238.53.246', '2026-02-20 07:32:17', '2026-01-21 07:32:17'),
(72, 7, '16987e712075743268265033c6fda0a105d3e01a9ad755b697a806045cf0faba', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-21 13:00:10', '2026-01-22 13:00:10'),
(73, 7, 'dafd03e0dc40c684e3dd23b0ff8a080b7eeb85ecc05489c002cdf15af43b31b0', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-21 14:20:44', '2026-01-22 14:20:44'),
(74, 7, '6a903cfce10c981a623e3cd917e7b6fcbb556379bd5fd68ca4b9ba344f270f48', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-21 14:55:17', '2026-01-22 14:55:17'),
(76, 7, '0e2c98328470213462fce5730ad9742191321f0dea0876f63e6d8bb993dd60f0', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 04:03:34', '2026-01-23 04:03:34'),
(77, 7, 'e8778e9345b472a767c2cebbbe54bd46dbec0ab8185d25efc6a688e62a378842', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 04:48:54', '2026-01-23 04:48:54'),
(78, 7, '8e7802be8dc36a1ce06e0c4af3c0a60bdd07103712f46da4f076d233b26fe842', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 05:18:39', '2026-01-23 05:18:39'),
(79, 7, '7c318286a1fd6fb1599570686f3a5f4ae251f29622837a00873c4ea05ae3916c', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 05:53:46', '2026-01-23 05:53:46'),
(80, 7, '643058cc7f49ecbdd3f2730c40f8641136eb4d5e8bce6b5a08b4eff586abba82', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 05:56:16', '2026-01-23 05:56:16'),
(83, 7, 'd9c41d75ede1a79a17a6cdd1ac1e80aae7a60ea2e83752c57e3314709142de79', 'Dart/3.9 (dart:io)', '31.143.64.216', '2026-02-22 08:32:34', '2026-01-23 08:32:34'),
(85, 7, '052eafd4a3c93a60ba20c21155e82b1e56491b919ab6b72ec27467d1141c2771', 'Dart/3.9 (dart:io)', '88.238.53.246', '2026-02-22 10:24:45', '2026-01-23 10:24:45'),
(88, 7, '72f84c9b0b4975425affe401134e269ca697d6e6617994efe9183d37e95b7767', 'Dart/3.9 (dart:io)', '57.129.14.189', '2026-02-22 13:26:38', '2026-01-23 13:26:38'),
(93, 2, 'd2b9d3c9e901ccf5de9b71254dd3d8f849296d2d9aa39b6bd9433f7197241ca8', 'Dart/3.9 (dart:io)', '88.225.168.89', '2026-02-22 21:22:23', '2026-01-23 21:22:23'),
(94, 2, '612d2562ca0e489cc917b8daae627b69fa2bb72cda94817569bb821f168b527b', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '88.225.168.89', '2026-02-22 22:00:31', '2026-01-23 22:00:31'),
(95, 2, 'f76b6bcf320363eda25a1fabc1339f341c0611de0dddf4b3641c90dd87ec7c7f', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/144.0.0.0 Safari/537.36', '88.225.168.89', '2026-02-22 22:00:52', '2026-01-23 22:00:52'),
(96, 7, '844f10aa553d8ddb728dc3a7004b993b54b26873439a471bbc18518750980fae', 'Dart/3.9 (dart:io)', '5.24.116.237', '2026-02-23 05:06:18', '2026-01-24 05:06:18'),
(101, 7, '449f0212221a22a56c4acf7c1fc0e3a8ec27998405c6092e7d862e9d85d54b2c', 'Dart/3.9 (dart:io)', '141.95.53.116', '2026-02-23 10:40:39', '2026-01-24 10:40:39');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `reminder_logs`
--

CREATE TABLE `reminder_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL COMMENT 'Mesaj gönderilen müşteri ID',
  `bot_id` int(10) UNSIGNED NOT NULL COMMENT 'Mesajı gönderen bot ID',
  `setting_id` int(10) UNSIGNED NOT NULL COMMENT 'Hangi ayar tetikledi',
  `message_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Hangi mesaj şablonu kullanıldı',
  `conversation_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Hangi sohbete gönderildi',
  `messages_sent` int(11) NOT NULL DEFAULT 0 COMMENT 'Toplam gönderilen mesaj sayısı',
  `hours_inactive` int(11) NOT NULL COMMENT 'Müşteri kaç saattir inaktifti',
  `status` enum('success','failed','skipped') NOT NULL DEFAULT 'success' COMMENT 'İşlem durumu',
  `error_message` varchar(500) DEFAULT NULL COMMENT 'Hata mesajı (varsa)',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hatırlatma gönderim geçmişi ve logları';

--
-- Tablo döküm verisi `reminder_logs`
--

INSERT INTO `reminder_logs` (`id`, `customer_id`, `bot_id`, `setting_id`, `message_id`, `conversation_id`, `messages_sent`, `hours_inactive`, `status`, `error_message`, `created_at`) VALUES
(1, 6, 5, 1, 2, 4, 1, 45, 'success', NULL, '2026-01-07 11:12:49'),
(2, 7, 3, 1, 1, 3, 1, 22, 'success', NULL, '2026-01-07 11:12:49'),
(3, 6, 5, 1, 6, 4, 1, 45, 'success', NULL, '2026-01-07 11:12:50'),
(4, 7, 5, 1, 4, 5, 1, 22, 'success', NULL, '2026-01-07 11:12:50'),
(5, 6, 3, 1, 7, 1, 2, 0, 'success', NULL, '2026-01-07 11:18:03'),
(6, 7, 5, 1, 4, 5, 2, 0, 'success', NULL, '2026-01-07 11:20:44'),
(7, 7, 5, 1, 7, 5, 1, 0, 'success', NULL, '2026-01-07 11:20:59'),
(8, 6, 3, 1, 5, 1, 1, 0, 'success', NULL, '2026-01-07 11:20:59'),
(9, 6, 3, 2, 3, 1, 2, 0, 'success', NULL, '2026-01-07 11:22:14'),
(10, 6, 3, 1, 7, 1, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(11, 7, 5, 1, 3, 5, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(12, 6, 5, 2, 4, 4, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(13, 7, 3, 2, 7, 3, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(14, 7, 3, 3, 3, 3, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(15, 6, 5, 3, 2, 4, 1, 0, 'success', NULL, '2026-01-07 11:23:56'),
(16, 7, 5, 2, 1, 5, 4, 0, 'success', NULL, '2026-01-07 11:24:39'),
(17, 7, 3, 2, 6, 3, 4, 0, 'success', NULL, '2026-01-07 11:27:05'),
(18, 6, 3, 2, 7, 1, 4, 0, 'success', NULL, '2026-01-07 11:29:30'),
(19, 7, 5, 3, 7, 5, 5, 0, 'success', NULL, '2026-01-07 11:30:54'),
(20, 6, 5, 3, 7, 4, 3, 0, 'success', NULL, '2026-01-07 11:33:02'),
(21, 7, 5, 3, 6, 5, 5, 0, 'success', NULL, '2026-01-07 11:33:37'),
(22, 6, 3, 3, 2, 1, 3, 0, 'success', NULL, '2026-01-07 11:35:40'),
(23, 7, 5, 1, 3, 5, 1, 3, 'success', NULL, '2026-01-07 14:30:01'),
(24, 7, 5, 1, 7, 5, 1, 3, 'success', NULL, '2026-01-07 14:45:01'),
(25, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-07 15:00:01'),
(26, 7, 3, 1, 3, 3, 1, 3, 'success', NULL, '2026-01-07 15:15:01'),
(27, 7, 5, 1, 6, 5, 1, 4, 'success', NULL, '2026-01-07 15:30:02'),
(28, 7, 5, 1, 7, 5, 1, 4, 'success', NULL, '2026-01-07 15:45:02'),
(29, 7, 5, 1, 7, 5, 1, 4, 'success', NULL, '2026-01-07 16:00:02'),
(30, 7, 5, 1, 3, 5, 1, 4, 'success', NULL, '2026-01-07 16:15:02'),
(31, 7, 3, 1, 1, 3, 1, 5, 'success', NULL, '2026-01-07 16:30:01'),
(32, 7, 5, 1, 1, 5, 1, 5, 'success', NULL, '2026-01-07 16:45:01'),
(33, 7, 5, 1, 7, 5, 1, 5, 'success', NULL, '2026-01-07 17:00:01'),
(34, 7, 3, 1, 3, 3, 1, 5, 'success', NULL, '2026-01-07 17:15:02'),
(35, 7, 5, 2, 5, 5, 1, 6, 'success', NULL, '2026-01-07 17:30:02'),
(36, 7, 3, 2, 7, 3, 1, 6, 'success', NULL, '2026-01-07 17:45:01'),
(37, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-07 18:00:01'),
(38, 7, 5, 2, 1, 5, 1, 6, 'success', NULL, '2026-01-07 18:15:02'),
(39, 7, 5, 2, 4, 5, 1, 7, 'success', NULL, '2026-01-07 18:30:01'),
(40, 7, 5, 1, 6, 5, 1, 3, 'success', NULL, '2026-01-07 23:00:02'),
(41, 7, 5, 1, 4, 5, 1, 3, 'success', NULL, '2026-01-07 23:15:01'),
(42, 7, 3, 1, 6, 3, 1, 3, 'success', NULL, '2026-01-07 23:30:02'),
(43, 7, 5, 1, 1, 5, 1, 3, 'success', NULL, '2026-01-08 02:45:02'),
(44, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-08 03:00:02'),
(45, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-08 03:15:01'),
(46, 7, 3, 1, 3, 3, 1, 3, 'success', NULL, '2026-01-08 03:30:02'),
(47, 7, 3, 1, 2, 3, 1, 4, 'success', NULL, '2026-01-08 03:45:02'),
(48, 7, 3, 1, 2, 3, 1, 4, 'success', NULL, '2026-01-08 04:00:02'),
(49, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-08 04:15:01'),
(50, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-08 04:30:01'),
(51, 7, 5, 1, 5, 5, 1, 5, 'success', NULL, '2026-01-08 04:45:02'),
(52, 7, 3, 1, 6, 3, 1, 5, 'success', NULL, '2026-01-08 05:00:02'),
(53, 7, 5, 1, 6, 5, 1, 5, 'success', NULL, '2026-01-08 05:15:01'),
(54, 7, 5, 1, 2, 5, 1, 5, 'success', NULL, '2026-01-08 05:30:02'),
(55, 7, 3, 2, 7, 3, 1, 6, 'success', NULL, '2026-01-08 05:45:01'),
(56, 7, 5, 2, 4, 5, 1, 6, 'success', NULL, '2026-01-08 06:00:01'),
(57, 7, 5, 2, 5, 5, 1, 6, 'success', NULL, '2026-01-08 06:15:01'),
(58, 7, 3, 2, 4, 3, 1, 6, 'success', NULL, '2026-01-08 06:30:02'),
(59, 7, 3, 2, 2, 3, 1, 7, 'success', NULL, '2026-01-08 06:45:02'),
(60, 7, 5, 2, 7, 5, 1, 7, 'success', NULL, '2026-01-08 07:00:01'),
(61, 7, 5, 2, 1, 5, 1, 7, 'success', NULL, '2026-01-08 07:15:02'),
(62, 7, 5, 2, 4, 5, 1, 7, 'success', NULL, '2026-01-08 07:30:01'),
(63, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-08 07:45:01'),
(64, 7, 3, 2, 5, 3, 1, 8, 'success', NULL, '2026-01-08 08:00:01'),
(65, 7, 5, 2, 6, 5, 1, 8, 'success', NULL, '2026-01-08 08:15:01'),
(66, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-08 08:30:01'),
(67, 7, 5, 3, 5, 5, 1, 12, 'success', NULL, '2026-01-08 11:45:01'),
(68, 7, 3, 3, 3, 3, 1, 12, 'success', NULL, '2026-01-08 12:00:01'),
(69, 7, 5, 3, 4, 5, 1, 12, 'success', NULL, '2026-01-08 12:15:02'),
(70, 7, 3, 3, 2, 3, 1, 12, 'success', NULL, '2026-01-08 12:30:01'),
(71, 7, 5, 3, 1, 5, 1, 13, 'success', NULL, '2026-01-08 12:45:01'),
(72, 7, 3, 3, 2, 3, 1, 13, 'success', NULL, '2026-01-08 13:00:01'),
(73, 7, 3, 3, 2, 3, 1, 13, 'success', NULL, '2026-01-08 13:15:01'),
(74, 7, 5, 3, 5, 5, 1, 13, 'success', NULL, '2026-01-08 13:30:01'),
(75, 7, 3, 3, 2, 3, 1, 14, 'success', NULL, '2026-01-08 13:45:01'),
(76, 7, 5, 3, 5, 5, 1, 14, 'success', NULL, '2026-01-08 14:00:01'),
(77, 7, 3, 3, 1, 3, 1, 14, 'success', NULL, '2026-01-08 14:15:01'),
(78, 7, 3, 3, 6, 3, 1, 14, 'success', NULL, '2026-01-08 14:30:01'),
(79, 7, 3, 1, 7, 3, 1, 3, 'success', NULL, '2026-01-11 20:30:01'),
(80, 7, 3, 1, 6, 3, 1, 3, 'success', NULL, '2026-01-11 20:45:02'),
(81, 7, 3, 1, 1, 3, 1, 3, 'success', NULL, '2026-01-12 03:45:02'),
(82, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-12 04:00:02'),
(83, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-12 04:15:01'),
(84, 7, 3, 1, 5, 3, 1, 3, 'success', NULL, '2026-01-12 04:30:01'),
(85, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-12 04:45:02'),
(86, 7, 5, 1, 1, 5, 1, 4, 'success', NULL, '2026-01-12 05:00:01'),
(87, 7, 5, 1, 7, 5, 1, 4, 'success', NULL, '2026-01-12 05:15:01'),
(88, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-12 05:30:01'),
(89, 7, 3, 1, 6, 3, 1, 5, 'success', NULL, '2026-01-12 05:45:01'),
(90, 7, 5, 1, 6, 5, 1, 5, 'success', NULL, '2026-01-12 06:00:01'),
(91, 7, 3, 1, 2, 3, 1, 5, 'success', NULL, '2026-01-12 06:15:01'),
(92, 7, 5, 1, 4, 5, 1, 5, 'success', NULL, '2026-01-12 06:30:01'),
(93, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-12 06:45:02'),
(94, 7, 5, 2, 3, 5, 1, 6, 'success', NULL, '2026-01-12 07:00:02'),
(95, 7, 3, 2, 7, 3, 1, 6, 'success', NULL, '2026-01-12 07:15:01'),
(96, 7, 5, 2, 1, 5, 1, 6, 'success', NULL, '2026-01-12 07:30:01'),
(97, 7, 3, 2, 2, 3, 1, 7, 'success', NULL, '2026-01-12 07:45:01'),
(98, 7, 5, 2, 2, 5, 1, 7, 'success', NULL, '2026-01-12 08:00:01'),
(99, 7, 3, 2, 6, 3, 1, 7, 'success', NULL, '2026-01-12 08:15:01'),
(100, 7, 3, 2, 5, 3, 1, 7, 'success', NULL, '2026-01-12 08:30:01'),
(101, 7, 5, 2, 1, 5, 1, 8, 'success', NULL, '2026-01-12 08:45:01'),
(102, 7, 3, 2, 7, 3, 1, 8, 'success', NULL, '2026-01-12 09:00:02'),
(103, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-12 09:15:01'),
(104, 7, 5, 2, 7, 5, 1, 8, 'success', NULL, '2026-01-12 09:30:01'),
(105, 7, 5, 3, 3, 5, 1, 12, 'success', NULL, '2026-01-12 12:45:01'),
(106, 7, 5, 3, 4, 5, 1, 12, 'success', NULL, '2026-01-12 13:00:01'),
(107, 7, 3, 3, 7, 3, 1, 12, 'success', NULL, '2026-01-12 13:15:01'),
(108, 7, 5, 3, 6, 5, 1, 12, 'success', NULL, '2026-01-12 13:30:02'),
(109, 7, 5, 3, 1, 5, 1, 13, 'success', NULL, '2026-01-12 13:45:01'),
(110, 7, 5, 3, 4, 5, 1, 13, 'success', NULL, '2026-01-12 14:00:01'),
(111, 7, 5, 3, 3, 5, 1, 13, 'success', NULL, '2026-01-12 14:15:01'),
(112, 7, 3, 3, 7, 3, 1, 13, 'success', NULL, '2026-01-12 14:30:01'),
(113, 7, 5, 3, 4, 5, 1, 14, 'success', NULL, '2026-01-12 14:45:01'),
(114, 7, 5, 3, 3, 5, 1, 14, 'success', NULL, '2026-01-12 15:00:01'),
(115, 7, 3, 3, 1, 3, 1, 14, 'success', NULL, '2026-01-12 15:15:02'),
(116, 7, 5, 3, 3, 5, 1, 14, 'success', NULL, '2026-01-12 15:30:01'),
(117, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-14 22:45:02'),
(118, 7, 3, 1, 7, 3, 1, 3, 'success', NULL, '2026-01-14 23:00:01'),
(119, 7, 3, 1, 1, 3, 1, 3, 'success', NULL, '2026-01-14 23:15:01'),
(120, 7, 5, 1, 4, 5, 1, 3, 'success', NULL, '2026-01-14 23:30:01'),
(121, 7, 3, 1, 3, 3, 1, 4, 'success', NULL, '2026-01-14 23:45:01'),
(122, 7, 3, 1, 6, 3, 1, 4, 'success', NULL, '2026-01-15 00:00:02'),
(123, 7, 5, 1, 2, 5, 1, 4, 'success', NULL, '2026-01-15 00:15:01'),
(124, 7, 5, 1, 2, 5, 1, 4, 'success', NULL, '2026-01-15 00:30:01'),
(125, 7, 3, 1, 5, 3, 1, 5, 'success', NULL, '2026-01-15 00:45:02'),
(126, 7, 3, 1, 7, 3, 1, 5, 'success', NULL, '2026-01-15 01:00:01'),
(127, 7, 5, 1, 1, 5, 1, 5, 'success', NULL, '2026-01-15 01:15:02'),
(128, 7, 5, 1, 1, 5, 1, 5, 'success', NULL, '2026-01-15 01:30:02'),
(129, 7, 5, 2, 4, 5, 1, 6, 'success', NULL, '2026-01-15 01:45:01'),
(130, 7, 5, 2, 5, 5, 1, 6, 'success', NULL, '2026-01-15 02:00:01'),
(131, 7, 5, 2, 2, 5, 1, 6, 'success', NULL, '2026-01-15 02:15:01'),
(132, 7, 5, 2, 1, 5, 1, 6, 'success', NULL, '2026-01-15 02:30:01'),
(133, 7, 3, 2, 1, 3, 1, 7, 'success', NULL, '2026-01-15 02:45:02'),
(134, 7, 3, 2, 5, 3, 1, 7, 'success', NULL, '2026-01-15 03:00:01'),
(135, 7, 3, 2, 3, 3, 1, 7, 'success', NULL, '2026-01-15 03:15:01'),
(136, 7, 3, 2, 5, 3, 1, 7, 'success', NULL, '2026-01-15 03:30:01'),
(137, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-15 03:45:02'),
(138, 7, 5, 2, 7, 5, 1, 8, 'success', NULL, '2026-01-15 04:00:01'),
(139, 7, 3, 2, 3, 3, 1, 8, 'success', NULL, '2026-01-15 04:15:01'),
(140, 7, 5, 2, 2, 5, 1, 8, 'success', NULL, '2026-01-15 04:30:02'),
(141, 7, 3, 3, 7, 3, 1, 12, 'success', NULL, '2026-01-15 07:45:01'),
(142, 7, 3, 3, 4, 3, 1, 12, 'success', NULL, '2026-01-15 08:00:01'),
(143, 7, 3, 3, 4, 3, 1, 12, 'success', NULL, '2026-01-15 08:15:02'),
(144, 7, 5, 3, 6, 5, 1, 12, 'success', NULL, '2026-01-15 08:30:02'),
(145, 7, 5, 3, 4, 5, 1, 13, 'success', NULL, '2026-01-15 08:45:02'),
(146, 7, 3, 3, 6, 3, 1, 13, 'success', NULL, '2026-01-15 09:00:02'),
(147, 7, 5, 3, 1, 5, 1, 13, 'success', NULL, '2026-01-15 09:15:01'),
(148, 7, 3, 3, 1, 3, 1, 13, 'success', NULL, '2026-01-15 09:30:01'),
(149, 7, 5, 3, 5, 5, 1, 14, 'success', NULL, '2026-01-15 09:45:01'),
(150, 7, 3, 3, 1, 3, 1, 14, 'success', NULL, '2026-01-15 10:00:02'),
(151, 7, 5, 3, 6, 5, 1, 14, 'success', NULL, '2026-01-15 10:15:01'),
(152, 7, 3, 3, 4, 3, 1, 14, 'success', NULL, '2026-01-15 10:30:01'),
(153, 7, 5, 1, 5, 5, 1, 3, 'success', NULL, '2026-01-15 17:15:02'),
(154, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-15 17:30:02'),
(155, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-15 17:45:01'),
(156, 7, 3, 1, 4, 3, 1, 3, 'success', NULL, '2026-01-15 18:00:01'),
(157, 7, 5, 1, 3, 5, 1, 4, 'success', NULL, '2026-01-15 18:15:02'),
(158, 7, 5, 1, 7, 5, 1, 4, 'success', NULL, '2026-01-15 18:30:01'),
(159, 7, 5, 1, 1, 5, 1, 4, 'success', NULL, '2026-01-15 18:45:01'),
(160, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-15 19:00:02'),
(161, 7, 5, 1, 2, 5, 1, 5, 'success', NULL, '2026-01-15 19:15:02'),
(162, 7, 5, 1, 3, 5, 1, 5, 'success', NULL, '2026-01-15 19:30:02'),
(163, 7, 5, 1, 4, 5, 1, 5, 'success', NULL, '2026-01-15 19:45:01'),
(164, 7, 3, 1, 2, 3, 1, 5, 'success', NULL, '2026-01-15 20:00:01'),
(165, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-15 20:15:01'),
(166, 7, 5, 2, 5, 5, 1, 6, 'success', NULL, '2026-01-15 20:30:02'),
(167, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-15 20:45:01'),
(168, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-15 21:00:02'),
(169, 7, 5, 2, 5, 5, 1, 7, 'success', NULL, '2026-01-15 21:15:01'),
(170, 7, 3, 2, 2, 3, 1, 7, 'success', NULL, '2026-01-15 21:30:01'),
(171, 7, 5, 2, 4, 5, 1, 7, 'success', NULL, '2026-01-15 21:45:02'),
(172, 7, 3, 2, 1, 3, 1, 7, 'success', NULL, '2026-01-15 22:00:02'),
(173, 7, 3, 2, 5, 3, 1, 8, 'success', NULL, '2026-01-15 22:15:02'),
(174, 7, 3, 2, 4, 3, 1, 8, 'success', NULL, '2026-01-15 22:30:01'),
(175, 7, 5, 2, 7, 5, 1, 8, 'success', NULL, '2026-01-15 22:45:01'),
(176, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-15 23:00:01'),
(177, 7, 3, 1, 6, 3, 1, 3, 'success', NULL, '2026-01-16 03:45:01'),
(178, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-16 04:00:02'),
(179, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-16 04:15:01'),
(180, 7, 5, 1, 7, 5, 1, 3, 'success', NULL, '2026-01-16 04:30:01'),
(181, 7, 5, 1, 6, 5, 1, 4, 'success', NULL, '2026-01-16 04:45:02'),
(182, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-16 05:00:01'),
(183, 7, 5, 1, 6, 5, 1, 4, 'success', NULL, '2026-01-16 05:15:02'),
(184, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-16 05:30:02'),
(185, 7, 5, 1, 4, 5, 1, 5, 'success', NULL, '2026-01-16 05:45:01'),
(186, 7, 3, 1, 5, 3, 1, 5, 'success', NULL, '2026-01-16 06:00:01'),
(187, 7, 5, 1, 1, 5, 1, 5, 'success', NULL, '2026-01-16 06:15:02'),
(188, 7, 3, 1, 7, 3, 1, 5, 'success', NULL, '2026-01-16 06:30:02'),
(189, 7, 5, 2, 7, 5, 1, 6, 'success', NULL, '2026-01-16 06:45:01'),
(190, 7, 3, 2, 1, 3, 1, 6, 'success', NULL, '2026-01-16 07:00:01'),
(191, 7, 3, 2, 1, 3, 1, 6, 'success', NULL, '2026-01-16 07:15:01'),
(192, 7, 5, 2, 3, 5, 1, 6, 'success', NULL, '2026-01-16 07:30:01'),
(193, 7, 3, 2, 2, 3, 1, 7, 'success', NULL, '2026-01-16 07:45:02'),
(194, 7, 3, 2, 3, 3, 1, 7, 'success', NULL, '2026-01-16 08:00:01'),
(195, 7, 5, 2, 2, 5, 1, 7, 'success', NULL, '2026-01-16 08:15:01'),
(196, 7, 3, 2, 7, 3, 1, 7, 'success', NULL, '2026-01-16 08:30:01'),
(197, 7, 5, 2, 4, 5, 1, 8, 'success', NULL, '2026-01-16 08:45:01'),
(198, 7, 3, 2, 2, 3, 1, 8, 'success', NULL, '2026-01-16 09:00:02'),
(199, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-16 09:15:01'),
(200, 7, 3, 2, 2, 3, 1, 8, 'success', NULL, '2026-01-16 09:30:01'),
(201, 7, 3, 3, 7, 3, 1, 12, 'success', NULL, '2026-01-16 12:45:01'),
(202, 7, 9, 3, 1, 11, 1, 12, 'success', NULL, '2026-01-16 13:00:02'),
(203, 7, 5, 1, 1, 5, 1, 3, 'success', NULL, '2026-01-16 16:15:01'),
(204, 7, 3, 1, 6, 3, 1, 3, 'success', NULL, '2026-01-16 16:30:01'),
(205, 7, 5, 1, 1, 5, 1, 3, 'success', NULL, '2026-01-16 16:45:01'),
(206, 10, 9, 1, 7, 14, 1, 3, 'success', NULL, '2026-01-16 16:45:01'),
(207, 11, 3, 1, 7, 8, 1, 3, 'success', NULL, '2026-01-16 16:45:01'),
(208, 7, 5, 1, 3, 5, 1, 3, 'success', NULL, '2026-01-16 17:00:02'),
(209, 10, 8, 1, 2, 15, 1, 3, 'success', NULL, '2026-01-16 17:00:02'),
(210, 11, 8, 1, 4, 12, 1, 3, 'success', NULL, '2026-01-16 17:00:02'),
(211, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-16 17:15:01'),
(212, 10, 3, 1, 3, 7, 1, 3, 'success', NULL, '2026-01-16 17:15:01'),
(213, 11, 9, 1, 6, 13, 1, 3, 'success', NULL, '2026-01-16 17:15:02'),
(214, 7, 9, 1, 4, 11, 1, 4, 'success', NULL, '2026-01-16 17:30:01'),
(215, 10, 3, 1, 6, 7, 1, 3, 'success', NULL, '2026-01-16 17:30:01'),
(216, 11, 9, 1, 2, 13, 1, 3, 'success', NULL, '2026-01-16 17:30:01'),
(217, 7, 3, 1, 7, 3, 1, 4, 'success', NULL, '2026-01-16 17:45:01'),
(218, 10, 8, 1, 1, 15, 1, 4, 'success', NULL, '2026-01-16 17:45:01'),
(219, 11, 3, 1, 5, 8, 1, 4, 'success', NULL, '2026-01-16 17:45:02'),
(220, 7, 5, 1, 3, 5, 1, 4, 'success', NULL, '2026-01-16 18:00:02'),
(221, 10, 5, 1, 4, 6, 1, 4, 'success', NULL, '2026-01-16 18:00:02'),
(222, 11, 5, 1, 4, 10, 1, 4, 'success', NULL, '2026-01-16 18:00:02'),
(223, 7, 3, 1, 3, 3, 1, 5, 'success', NULL, '2026-01-16 18:15:02'),
(224, 10, 8, 1, 6, 15, 1, 4, 'success', NULL, '2026-01-16 18:15:02'),
(225, 11, 3, 1, 2, 8, 1, 4, 'success', NULL, '2026-01-16 18:15:02'),
(226, 7, 3, 1, 1, 3, 1, 5, 'success', NULL, '2026-01-16 18:30:01'),
(227, 10, 5, 1, 5, 6, 1, 4, 'success', NULL, '2026-01-16 18:30:01'),
(228, 11, 5, 1, 7, 10, 1, 4, 'success', NULL, '2026-01-16 18:30:01'),
(229, 7, 8, 1, 5, 16, 1, 5, 'success', NULL, '2026-01-16 18:45:01'),
(230, 10, 5, 1, 6, 6, 1, 5, 'success', NULL, '2026-01-16 18:45:01'),
(231, 11, 9, 1, 6, 13, 1, 5, 'success', NULL, '2026-01-16 18:45:01'),
(232, 7, 9, 1, 5, 11, 1, 5, 'success', NULL, '2026-01-16 19:00:02'),
(233, 10, 9, 1, 3, 14, 1, 5, 'success', NULL, '2026-01-16 19:00:02'),
(234, 11, 8, 1, 2, 12, 1, 5, 'success', NULL, '2026-01-16 19:00:02'),
(235, 10, 9, 1, 6, 14, 1, 5, 'success', NULL, '2026-01-16 19:15:01'),
(236, 11, 8, 1, 5, 12, 1, 5, 'success', NULL, '2026-01-16 19:15:01'),
(237, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-16 19:15:01'),
(238, 10, 9, 1, 3, 14, 1, 5, 'success', NULL, '2026-01-16 19:30:01'),
(239, 11, 8, 1, 5, 12, 1, 5, 'success', NULL, '2026-01-16 19:30:01'),
(240, 7, 5, 2, 6, 5, 1, 6, 'success', NULL, '2026-01-16 19:30:01'),
(241, 7, 8, 2, 3, 16, 1, 6, 'success', NULL, '2026-01-16 19:45:01'),
(242, 10, 3, 2, 1, 7, 1, 6, 'success', NULL, '2026-01-16 19:45:01'),
(243, 11, 9, 2, 1, 13, 1, 6, 'success', NULL, '2026-01-16 19:45:01'),
(244, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-16 20:00:02'),
(245, 10, 3, 2, 2, 7, 1, 6, 'success', NULL, '2026-01-16 20:00:02'),
(246, 11, 5, 2, 1, 10, 1, 6, 'success', NULL, '2026-01-16 20:00:02'),
(247, 7, 9, 2, 1, 11, 1, 7, 'success', NULL, '2026-01-16 20:15:02'),
(248, 10, 9, 2, 4, 14, 1, 6, 'success', NULL, '2026-01-16 20:15:02'),
(249, 11, 5, 2, 6, 10, 1, 6, 'success', NULL, '2026-01-16 20:15:02'),
(250, 7, 3, 2, 7, 3, 1, 7, 'success', NULL, '2026-01-16 20:30:01'),
(251, 10, 9, 2, 2, 14, 1, 6, 'success', NULL, '2026-01-16 20:30:01'),
(252, 11, 3, 2, 3, 8, 1, 6, 'success', NULL, '2026-01-16 20:30:01'),
(253, 7, 3, 2, 4, 3, 1, 7, 'success', NULL, '2026-01-16 20:45:01'),
(254, 10, 3, 2, 3, 7, 1, 7, 'success', NULL, '2026-01-16 20:45:01'),
(255, 11, 3, 2, 5, 8, 1, 7, 'success', NULL, '2026-01-16 20:45:01'),
(256, 7, 5, 2, 1, 5, 1, 7, 'success', NULL, '2026-01-16 21:00:02'),
(257, 10, 3, 2, 2, 7, 1, 7, 'success', NULL, '2026-01-16 21:00:02'),
(258, 11, 8, 2, 7, 12, 1, 7, 'success', NULL, '2026-01-16 21:00:02'),
(259, 7, 8, 2, 2, 16, 1, 8, 'success', NULL, '2026-01-16 21:15:01'),
(260, 10, 8, 2, 7, 15, 1, 7, 'success', NULL, '2026-01-16 21:15:01'),
(261, 11, 3, 2, 4, 8, 1, 7, 'success', NULL, '2026-01-16 21:15:01'),
(262, 7, 8, 2, 4, 16, 1, 8, 'success', NULL, '2026-01-16 21:30:02'),
(263, 10, 8, 2, 7, 15, 1, 7, 'success', NULL, '2026-01-16 21:30:02'),
(264, 11, 8, 2, 5, 12, 1, 7, 'success', NULL, '2026-01-16 21:30:02'),
(265, 7, 5, 2, 7, 5, 1, 8, 'success', NULL, '2026-01-16 21:45:01'),
(266, 10, 5, 2, 5, 6, 1, 8, 'success', NULL, '2026-01-16 21:45:01'),
(267, 11, 9, 2, 1, 13, 1, 8, 'success', NULL, '2026-01-16 21:45:01'),
(268, 7, 9, 2, 5, 11, 1, 8, 'success', NULL, '2026-01-16 22:00:02'),
(269, 10, 9, 2, 5, 14, 1, 8, 'success', NULL, '2026-01-16 22:00:02'),
(270, 11, 8, 2, 5, 12, 1, 8, 'success', NULL, '2026-01-16 22:00:02'),
(271, 10, 3, 2, 7, 7, 1, 8, 'success', NULL, '2026-01-16 22:15:01'),
(272, 11, 8, 2, 2, 12, 1, 8, 'success', NULL, '2026-01-16 22:15:01'),
(273, 10, 9, 2, 6, 14, 1, 8, 'success', NULL, '2026-01-16 22:30:01'),
(274, 11, 9, 2, 2, 13, 1, 8, 'success', NULL, '2026-01-16 22:30:01'),
(275, 7, 9, 3, 3, 11, 1, 12, 'success', NULL, '2026-01-17 01:15:02'),
(276, 7, 9, 3, 3, 11, 1, 12, 'success', NULL, '2026-01-17 01:30:02'),
(277, 7, 8, 3, 2, 16, 1, 12, 'success', NULL, '2026-01-17 01:45:02'),
(278, 10, 3, 3, 1, 7, 1, 12, 'success', NULL, '2026-01-17 01:45:02'),
(279, 11, 9, 3, 1, 13, 1, 12, 'success', NULL, '2026-01-17 01:45:02'),
(280, 7, 3, 3, 1, 3, 1, 12, 'success', NULL, '2026-01-17 02:00:01'),
(281, 10, 8, 3, 1, 15, 1, 12, 'success', NULL, '2026-01-17 02:00:01'),
(282, 11, 8, 3, 1, 12, 1, 12, 'success', NULL, '2026-01-17 02:00:01'),
(283, 7, 9, 3, 7, 11, 1, 13, 'success', NULL, '2026-01-17 02:15:02'),
(284, 10, 9, 3, 1, 14, 1, 12, 'success', NULL, '2026-01-17 02:15:02'),
(285, 11, 8, 3, 7, 12, 1, 12, 'success', NULL, '2026-01-17 02:15:02'),
(286, 7, 5, 3, 7, 5, 1, 13, 'success', NULL, '2026-01-17 02:30:01'),
(287, 10, 5, 3, 1, 6, 1, 12, 'success', NULL, '2026-01-17 02:30:01'),
(288, 11, 8, 3, 2, 12, 1, 12, 'success', NULL, '2026-01-17 02:30:01'),
(289, 7, 5, 3, 4, 5, 1, 13, 'success', NULL, '2026-01-17 02:45:02'),
(290, 10, 9, 3, 2, 14, 1, 13, 'success', NULL, '2026-01-17 02:45:02'),
(291, 11, 8, 3, 4, 12, 1, 13, 'success', NULL, '2026-01-17 02:45:02'),
(292, 7, 9, 3, 4, 11, 1, 13, 'success', NULL, '2026-01-17 03:00:01'),
(293, 10, 5, 3, 4, 6, 1, 13, 'success', NULL, '2026-01-17 03:00:01'),
(294, 11, 8, 3, 4, 12, 1, 13, 'success', NULL, '2026-01-17 03:00:01'),
(295, 7, 3, 3, 3, 3, 1, 14, 'success', NULL, '2026-01-17 03:15:01'),
(296, 10, 5, 3, 7, 6, 1, 13, 'success', NULL, '2026-01-17 03:15:01'),
(297, 11, 9, 3, 1, 13, 1, 13, 'success', NULL, '2026-01-17 03:15:01'),
(298, 7, 3, 3, 7, 3, 1, 14, 'success', NULL, '2026-01-17 03:30:01'),
(299, 10, 3, 3, 7, 7, 1, 13, 'success', NULL, '2026-01-17 03:30:01'),
(300, 11, 8, 3, 5, 12, 1, 13, 'success', NULL, '2026-01-17 03:30:01'),
(301, 7, 9, 3, 3, 11, 1, 14, 'success', NULL, '2026-01-17 03:45:02'),
(302, 10, 5, 3, 2, 6, 1, 14, 'success', NULL, '2026-01-17 03:45:02'),
(303, 11, 3, 3, 3, 8, 1, 14, 'success', NULL, '2026-01-17 03:45:02'),
(304, 7, 8, 3, 7, 16, 1, 14, 'success', NULL, '2026-01-17 04:00:01'),
(305, 10, 3, 3, 7, 7, 1, 14, 'success', NULL, '2026-01-17 04:00:01'),
(306, 11, 8, 3, 4, 12, 1, 14, 'success', NULL, '2026-01-17 04:00:01'),
(307, 10, 3, 3, 5, 7, 1, 14, 'success', NULL, '2026-01-17 04:15:02'),
(308, 11, 3, 3, 4, 8, 1, 14, 'success', NULL, '2026-01-17 04:15:02'),
(309, 10, 9, 3, 2, 14, 1, 14, 'success', NULL, '2026-01-17 04:30:02'),
(310, 11, 5, 3, 1, 10, 1, 14, 'success', NULL, '2026-01-17 04:30:02'),
(311, 7, 9, 1, 7, 19, 1, 3, 'success', NULL, '2026-01-18 05:45:02'),
(312, 7, 8, 1, 5, 17, 1, 3, 'success', NULL, '2026-01-18 06:00:02'),
(313, 7, 5, 1, 4, 5, 1, 3, 'success', NULL, '2026-01-18 06:15:01'),
(314, 7, 8, 1, 1, 17, 1, 3, 'success', NULL, '2026-01-18 06:30:01'),
(315, 7, 8, 1, 6, 17, 1, 4, 'success', NULL, '2026-01-18 06:45:01'),
(316, 7, 9, 1, 7, 19, 1, 4, 'success', NULL, '2026-01-18 07:00:01'),
(317, 7, 3, 1, 3, 3, 1, 4, 'success', NULL, '2026-01-18 07:15:02'),
(318, 7, 9, 1, 7, 19, 1, 4, 'success', NULL, '2026-01-18 07:30:02'),
(319, 7, 8, 1, 1, 17, 1, 5, 'success', NULL, '2026-01-18 07:45:01'),
(320, 7, 9, 1, 4, 19, 1, 5, 'success', NULL, '2026-01-18 08:00:01'),
(321, 7, 8, 1, 1, 17, 1, 5, 'success', NULL, '2026-01-18 08:15:01'),
(322, 7, 8, 1, 7, 17, 1, 5, 'success', NULL, '2026-01-18 08:30:01'),
(323, 7, 9, 2, 4, 19, 1, 6, 'success', NULL, '2026-01-18 08:45:01'),
(324, 7, 8, 2, 2, 17, 1, 6, 'success', NULL, '2026-01-18 09:00:02'),
(325, 7, 5, 2, 6, 5, 1, 6, 'success', NULL, '2026-01-18 09:15:01'),
(326, 7, 5, 2, 6, 5, 1, 6, 'success', NULL, '2026-01-18 09:30:01'),
(327, 7, 9, 2, 4, 19, 1, 7, 'success', NULL, '2026-01-18 09:45:01'),
(328, 7, 9, 2, 5, 19, 1, 7, 'success', NULL, '2026-01-18 10:00:01'),
(329, 7, 9, 2, 3, 19, 1, 7, 'success', NULL, '2026-01-18 10:15:02'),
(330, 7, 9, 2, 4, 19, 1, 7, 'success', NULL, '2026-01-18 10:30:01'),
(331, 7, 3, 2, 6, 3, 1, 8, 'success', NULL, '2026-01-18 10:45:02'),
(332, 7, 3, 2, 3, 3, 1, 8, 'success', NULL, '2026-01-18 11:00:02'),
(333, 7, 8, 2, 6, 17, 1, 8, 'success', NULL, '2026-01-18 11:15:01'),
(334, 7, 8, 2, 6, 17, 1, 8, 'success', NULL, '2026-01-18 11:30:02'),
(335, 7, 8, 3, 1, 17, 1, 12, 'success', NULL, '2026-01-18 14:45:01'),
(336, 7, 9, 3, 6, 19, 1, 12, 'success', NULL, '2026-01-18 15:00:02'),
(337, 7, 9, 3, 4, 19, 1, 12, 'success', NULL, '2026-01-18 15:15:02'),
(338, 7, 5, 3, 3, 5, 1, 12, 'success', NULL, '2026-01-18 15:30:02'),
(339, 7, 3, 3, 3, 3, 1, 13, 'success', NULL, '2026-01-18 15:45:01'),
(340, 7, 3, 3, 4, 3, 1, 13, 'success', NULL, '2026-01-18 16:00:02'),
(341, 7, 5, 3, 4, 5, 1, 13, 'success', NULL, '2026-01-18 16:15:01'),
(342, 7, 3, 3, 6, 3, 1, 13, 'success', NULL, '2026-01-18 16:30:01'),
(343, 7, 9, 3, 5, 19, 1, 14, 'success', NULL, '2026-01-18 16:45:02'),
(344, 7, 9, 3, 7, 19, 1, 14, 'success', NULL, '2026-01-18 17:00:02'),
(345, 7, 9, 3, 4, 19, 1, 14, 'success', NULL, '2026-01-18 17:15:01'),
(346, 7, 8, 3, 7, 17, 1, 14, 'success', NULL, '2026-01-18 17:30:01'),
(347, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-18 23:00:02'),
(348, 7, 5, 1, 6, 5, 1, 3, 'success', NULL, '2026-01-18 23:15:02'),
(349, 7, 9, 1, 2, 19, 1, 3, 'success', NULL, '2026-01-18 23:30:01'),
(350, 7, 9, 1, 6, 19, 1, 3, 'success', NULL, '2026-01-18 23:45:02'),
(351, 7, 8, 1, 7, 17, 1, 4, 'success', NULL, '2026-01-19 00:00:02'),
(352, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-19 00:15:02'),
(353, 7, 5, 1, 1, 5, 1, 4, 'success', NULL, '2026-01-19 00:30:02'),
(354, 7, 3, 1, 2, 3, 1, 4, 'success', NULL, '2026-01-19 00:45:02'),
(355, 7, 9, 1, 3, 19, 1, 5, 'success', NULL, '2026-01-19 01:00:02'),
(356, 7, 8, 1, 2, 17, 1, 5, 'success', NULL, '2026-01-19 01:15:02'),
(357, 7, 5, 1, 3, 5, 1, 5, 'success', NULL, '2026-01-19 01:30:02'),
(358, 7, 8, 1, 6, 17, 1, 5, 'success', NULL, '2026-01-19 01:45:01'),
(359, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-19 02:00:01'),
(360, 7, 3, 2, 7, 3, 1, 6, 'success', NULL, '2026-01-19 02:15:01'),
(361, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-19 02:30:01'),
(362, 7, 8, 2, 6, 17, 1, 6, 'success', NULL, '2026-01-19 02:45:01'),
(363, 7, 9, 2, 3, 19, 1, 7, 'success', NULL, '2026-01-19 03:00:02'),
(364, 7, 3, 2, 6, 3, 1, 7, 'success', NULL, '2026-01-19 03:15:01'),
(365, 7, 5, 2, 4, 5, 1, 7, 'success', NULL, '2026-01-19 03:30:02'),
(366, 7, 8, 2, 1, 17, 1, 7, 'success', NULL, '2026-01-19 03:45:02'),
(367, 7, 3, 2, 6, 3, 1, 8, 'success', NULL, '2026-01-19 04:00:01'),
(368, 7, 9, 2, 7, 19, 1, 8, 'success', NULL, '2026-01-19 04:15:01'),
(369, 7, 3, 2, 4, 3, 1, 8, 'success', NULL, '2026-01-19 04:30:01'),
(370, 7, 8, 2, 2, 17, 1, 8, 'success', NULL, '2026-01-19 04:45:01'),
(371, 7, 5, 3, 3, 5, 1, 12, 'success', NULL, '2026-01-19 08:00:02'),
(372, 7, 8, 3, 2, 17, 1, 12, 'success', NULL, '2026-01-19 08:15:02'),
(373, 7, 3, 3, 1, 3, 1, 12, 'success', NULL, '2026-01-19 08:30:02'),
(374, 7, 9, 3, 5, 19, 1, 12, 'success', NULL, '2026-01-19 08:45:01'),
(375, 7, 5, 3, 4, 5, 1, 13, 'success', NULL, '2026-01-19 09:00:02'),
(376, 7, 3, 3, 1, 3, 1, 13, 'success', NULL, '2026-01-19 09:15:01'),
(377, 7, 5, 3, 2, 5, 1, 13, 'success', NULL, '2026-01-19 09:30:01'),
(378, 7, 9, 3, 3, 19, 1, 13, 'success', NULL, '2026-01-19 09:45:01'),
(379, 7, 8, 3, 5, 17, 1, 14, 'success', NULL, '2026-01-19 10:00:02'),
(380, 7, 5, 3, 2, 5, 1, 14, 'success', NULL, '2026-01-19 10:15:02'),
(381, 7, 3, 3, 2, 3, 1, 14, 'success', NULL, '2026-01-19 10:30:02'),
(382, 7, 3, 3, 6, 3, 1, 14, 'success', NULL, '2026-01-19 10:45:01'),
(383, 7, 8, 1, 7, 17, 1, 3, 'success', NULL, '2026-01-19 19:00:01'),
(384, 7, 9, 1, 7, 19, 1, 3, 'success', NULL, '2026-01-19 19:15:01'),
(385, 7, 5, 1, 4, 5, 1, 3, 'success', NULL, '2026-01-19 19:30:01'),
(386, 7, 3, 1, 1, 3, 1, 3, 'success', NULL, '2026-01-19 19:45:02'),
(387, 7, 8, 1, 1, 17, 1, 4, 'success', NULL, '2026-01-19 20:00:01'),
(388, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-19 20:15:02'),
(389, 7, 8, 1, 4, 17, 1, 4, 'success', NULL, '2026-01-19 20:30:02'),
(390, 7, 8, 1, 3, 17, 1, 4, 'success', NULL, '2026-01-19 20:45:02'),
(391, 11, 3, 1, 5, 8, 1, 3, 'success', NULL, '2026-01-19 20:45:02'),
(392, 7, 5, 1, 3, 5, 1, 5, 'success', NULL, '2026-01-19 21:00:02'),
(393, 11, 8, 1, 2, 12, 1, 3, 'success', NULL, '2026-01-19 21:00:02'),
(394, 7, 5, 1, 6, 5, 1, 5, 'success', NULL, '2026-01-19 21:15:01'),
(395, 11, 3, 1, 5, 8, 1, 3, 'success', NULL, '2026-01-19 21:15:01'),
(396, 7, 9, 1, 3, 19, 1, 5, 'success', NULL, '2026-01-19 21:30:01'),
(397, 11, 8, 1, 5, 12, 1, 3, 'success', NULL, '2026-01-19 21:30:01'),
(398, 7, 3, 1, 7, 3, 1, 5, 'success', NULL, '2026-01-19 21:45:01'),
(399, 11, 3, 1, 4, 8, 1, 4, 'success', NULL, '2026-01-19 21:45:01'),
(400, 11, 5, 1, 6, 10, 1, 4, 'success', NULL, '2026-01-19 22:00:01'),
(401, 7, 8, 2, 1, 17, 1, 6, 'success', NULL, '2026-01-19 22:00:01'),
(402, 11, 3, 1, 3, 8, 1, 4, 'success', NULL, '2026-01-19 22:15:01'),
(403, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-19 22:15:01'),
(404, 11, 3, 1, 7, 8, 1, 4, 'success', NULL, '2026-01-19 22:30:01'),
(405, 7, 5, 2, 7, 5, 1, 6, 'success', NULL, '2026-01-19 22:30:01'),
(406, 11, 5, 1, 7, 10, 1, 5, 'success', NULL, '2026-01-19 22:45:02'),
(407, 7, 3, 2, 7, 3, 1, 6, 'success', NULL, '2026-01-19 22:45:02'),
(408, 11, 9, 1, 5, 13, 1, 5, 'success', NULL, '2026-01-19 23:00:02'),
(409, 7, 3, 2, 3, 3, 1, 7, 'success', NULL, '2026-01-19 23:00:02'),
(410, 11, 5, 1, 1, 10, 1, 5, 'success', NULL, '2026-01-19 23:15:02'),
(411, 7, 5, 2, 2, 5, 1, 7, 'success', NULL, '2026-01-19 23:15:02'),
(412, 11, 9, 1, 1, 13, 1, 5, 'success', NULL, '2026-01-19 23:30:01'),
(413, 7, 9, 2, 3, 19, 1, 7, 'success', NULL, '2026-01-19 23:30:01'),
(414, 7, 9, 2, 5, 19, 1, 7, 'success', NULL, '2026-01-19 23:45:02'),
(415, 11, 9, 2, 1, 13, 1, 6, 'success', NULL, '2026-01-19 23:45:02'),
(416, 7, 8, 2, 1, 17, 1, 8, 'success', NULL, '2026-01-20 00:00:02'),
(417, 11, 9, 2, 6, 13, 1, 6, 'success', NULL, '2026-01-20 00:00:02'),
(418, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-20 00:15:02'),
(419, 11, 5, 2, 5, 10, 1, 6, 'success', NULL, '2026-01-20 00:15:02'),
(420, 7, 8, 2, 3, 17, 1, 8, 'success', NULL, '2026-01-20 00:30:02'),
(421, 11, 3, 2, 1, 8, 1, 6, 'success', NULL, '2026-01-20 00:30:02'),
(422, 7, 5, 2, 7, 5, 1, 8, 'success', NULL, '2026-01-20 00:45:01'),
(423, 11, 5, 2, 3, 10, 1, 7, 'success', NULL, '2026-01-20 00:45:01'),
(424, 11, 3, 2, 6, 8, 1, 7, 'success', NULL, '2026-01-20 01:00:02'),
(425, 11, 9, 2, 2, 13, 1, 7, 'success', NULL, '2026-01-20 01:15:02'),
(426, 11, 9, 2, 1, 13, 1, 7, 'success', NULL, '2026-01-20 01:30:01'),
(427, 11, 3, 2, 1, 8, 1, 8, 'success', NULL, '2026-01-20 01:45:01'),
(428, 11, 9, 2, 6, 13, 1, 8, 'success', NULL, '2026-01-20 02:00:01'),
(429, 11, 8, 2, 5, 12, 1, 8, 'success', NULL, '2026-01-20 02:15:01'),
(430, 11, 8, 2, 4, 12, 1, 8, 'success', NULL, '2026-01-20 02:30:01'),
(431, 11, 9, 3, 6, 13, 1, 12, 'success', NULL, '2026-01-20 05:45:02'),
(432, 11, 5, 3, 1, 10, 1, 12, 'success', NULL, '2026-01-20 06:00:01'),
(433, 11, 3, 3, 4, 8, 1, 12, 'success', NULL, '2026-01-20 06:15:01'),
(434, 11, 9, 3, 1, 13, 1, 12, 'success', NULL, '2026-01-20 06:30:01'),
(435, 11, 5, 3, 7, 10, 1, 13, 'success', NULL, '2026-01-20 06:45:02'),
(436, 11, 8, 3, 3, 12, 1, 13, 'success', NULL, '2026-01-20 07:00:01'),
(437, 11, 5, 3, 6, 10, 1, 13, 'success', NULL, '2026-01-20 07:15:01'),
(438, 11, 5, 3, 1, 10, 1, 13, 'success', NULL, '2026-01-20 07:30:01'),
(439, 11, 5, 3, 7, 10, 1, 14, 'success', NULL, '2026-01-20 07:45:01'),
(440, 11, 9, 3, 4, 13, 1, 14, 'success', NULL, '2026-01-20 08:00:01'),
(441, 11, 8, 3, 3, 12, 1, 14, 'success', NULL, '2026-01-20 08:15:01'),
(442, 11, 5, 3, 5, 10, 1, 14, 'success', NULL, '2026-01-20 08:30:02'),
(443, 7, 3, 1, 7, 3, 1, 3, 'success', NULL, '2026-01-20 10:15:01'),
(444, 7, 8, 1, 7, 17, 1, 3, 'success', NULL, '2026-01-20 10:30:01'),
(445, 7, 5, 1, 5, 5, 1, 3, 'success', NULL, '2026-01-20 10:45:02'),
(446, 7, 5, 1, 5, 5, 1, 3, 'success', NULL, '2026-01-20 11:00:02'),
(447, 7, 9, 1, 2, 19, 1, 4, 'success', NULL, '2026-01-20 11:15:01'),
(448, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-20 11:30:01'),
(449, 7, 8, 1, 3, 17, 1, 4, 'success', NULL, '2026-01-20 11:45:01'),
(450, 7, 5, 1, 6, 5, 1, 4, 'success', NULL, '2026-01-20 12:00:01'),
(451, 7, 5, 1, 1, 5, 1, 5, 'success', NULL, '2026-01-20 12:15:01'),
(452, 7, 3, 1, 7, 3, 1, 5, 'success', NULL, '2026-01-20 12:30:01'),
(453, 7, 8, 1, 4, 17, 1, 5, 'success', NULL, '2026-01-20 12:45:02'),
(454, 7, 5, 1, 7, 5, 1, 5, 'success', NULL, '2026-01-20 13:00:01'),
(455, 7, 9, 2, 3, 19, 1, 6, 'success', NULL, '2026-01-20 13:15:01'),
(456, 7, 9, 2, 7, 19, 1, 6, 'success', NULL, '2026-01-20 13:30:02'),
(457, 7, 9, 2, 1, 19, 1, 6, 'success', NULL, '2026-01-20 13:45:02'),
(458, 7, 9, 2, 2, 19, 1, 6, 'success', NULL, '2026-01-20 14:00:01'),
(459, 7, 9, 2, 3, 19, 1, 7, 'success', NULL, '2026-01-20 14:15:01'),
(460, 7, 9, 2, 5, 19, 1, 7, 'success', NULL, '2026-01-20 14:30:01'),
(461, 7, 9, 2, 4, 19, 1, 7, 'success', NULL, '2026-01-20 14:45:01'),
(462, 7, 9, 2, 5, 19, 1, 7, 'success', NULL, '2026-01-20 15:00:02'),
(463, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-20 15:15:01'),
(464, 7, 9, 2, 3, 19, 1, 8, 'success', NULL, '2026-01-20 15:30:01'),
(465, 7, 8, 2, 3, 17, 1, 8, 'success', NULL, '2026-01-20 15:45:01'),
(466, 7, 9, 2, 5, 19, 1, 8, 'success', NULL, '2026-01-20 16:00:01'),
(467, 7, 3, 3, 6, 3, 1, 12, 'success', NULL, '2026-01-20 19:15:01'),
(468, 7, 3, 3, 2, 3, 1, 12, 'success', NULL, '2026-01-20 19:30:01'),
(469, 7, 8, 3, 4, 17, 1, 12, 'success', NULL, '2026-01-20 19:45:02'),
(470, 7, 8, 3, 2, 17, 1, 12, 'success', NULL, '2026-01-20 20:00:02'),
(471, 7, 8, 3, 6, 17, 1, 13, 'success', NULL, '2026-01-20 20:15:01'),
(472, 7, 8, 3, 2, 17, 1, 13, 'success', NULL, '2026-01-20 20:30:01'),
(473, 7, 9, 3, 2, 19, 1, 13, 'success', NULL, '2026-01-20 20:45:02'),
(474, 7, 8, 3, 5, 17, 1, 13, 'success', NULL, '2026-01-20 21:00:02'),
(475, 7, 8, 3, 7, 17, 1, 14, 'success', NULL, '2026-01-20 21:15:01'),
(476, 7, 8, 3, 6, 17, 1, 14, 'success', NULL, '2026-01-20 21:30:01'),
(477, 7, 9, 3, 3, 19, 1, 14, 'success', NULL, '2026-01-20 21:45:01'),
(478, 7, 3, 3, 1, 3, 1, 14, 'success', NULL, '2026-01-20 22:00:02'),
(479, 11, 8, 1, 3, 12, 1, 3, 'success', NULL, '2026-01-21 00:15:01'),
(480, 11, 9, 1, 3, 13, 1, 3, 'success', NULL, '2026-01-21 00:30:02'),
(481, 11, 5, 1, 6, 10, 1, 3, 'success', NULL, '2026-01-21 00:45:01'),
(482, 11, 5, 1, 6, 10, 1, 3, 'success', NULL, '2026-01-21 01:00:01'),
(483, 11, 8, 1, 5, 12, 1, 4, 'success', NULL, '2026-01-21 01:15:01'),
(484, 11, 3, 1, 2, 8, 1, 4, 'success', NULL, '2026-01-21 01:30:02'),
(485, 11, 3, 1, 3, 8, 1, 4, 'success', NULL, '2026-01-21 01:45:01'),
(486, 11, 5, 1, 1, 10, 1, 4, 'success', NULL, '2026-01-21 02:00:02'),
(487, 11, 5, 1, 2, 10, 1, 5, 'success', NULL, '2026-01-21 02:15:01'),
(488, 11, 5, 1, 7, 10, 1, 5, 'success', NULL, '2026-01-21 02:30:01'),
(489, 11, 3, 1, 7, 8, 1, 5, 'success', NULL, '2026-01-21 02:45:01'),
(490, 11, 3, 1, 5, 8, 1, 5, 'success', NULL, '2026-01-21 03:00:01'),
(491, 11, 3, 2, 2, 8, 1, 6, 'success', NULL, '2026-01-21 03:15:01'),
(492, 11, 3, 2, 6, 8, 1, 6, 'success', NULL, '2026-01-21 03:30:01'),
(493, 11, 5, 2, 2, 10, 1, 6, 'success', NULL, '2026-01-21 03:45:01'),
(494, 11, 9, 2, 5, 13, 1, 6, 'success', NULL, '2026-01-21 04:00:01'),
(495, 11, 3, 2, 1, 8, 1, 7, 'success', NULL, '2026-01-21 04:15:02'),
(496, 11, 8, 2, 4, 12, 1, 7, 'success', NULL, '2026-01-21 04:30:01'),
(497, 11, 5, 2, 7, 10, 1, 7, 'success', NULL, '2026-01-21 04:45:01'),
(498, 11, 3, 2, 2, 8, 1, 7, 'success', NULL, '2026-01-21 05:00:01'),
(499, 7, 8, 1, 5, 17, 1, 3, 'success', NULL, '2026-01-21 05:15:01'),
(500, 11, 9, 2, 6, 13, 1, 8, 'success', NULL, '2026-01-21 05:15:01'),
(501, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-21 05:30:01'),
(502, 11, 8, 2, 3, 12, 1, 8, 'success', NULL, '2026-01-21 05:30:01'),
(503, 7, 9, 1, 2, 19, 1, 3, 'success', NULL, '2026-01-21 05:45:02'),
(504, 11, 9, 2, 1, 13, 1, 8, 'success', NULL, '2026-01-21 05:45:02'),
(505, 7, 9, 1, 2, 19, 1, 3, 'success', NULL, '2026-01-21 06:00:01'),
(506, 11, 5, 2, 7, 10, 1, 8, 'success', NULL, '2026-01-21 06:00:01'),
(507, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-21 06:15:01'),
(508, 7, 5, 1, 5, 5, 1, 4, 'success', NULL, '2026-01-21 06:30:01'),
(509, 7, 5, 1, 6, 5, 1, 4, 'success', NULL, '2026-01-21 06:45:01'),
(510, 7, 3, 1, 7, 3, 1, 4, 'success', NULL, '2026-01-21 07:00:01'),
(511, 7, 9, 1, 4, 19, 1, 5, 'success', NULL, '2026-01-21 07:15:01'),
(512, 7, 3, 1, 5, 3, 1, 5, 'success', NULL, '2026-01-21 07:30:01'),
(513, 7, 3, 1, 1, 3, 1, 5, 'success', NULL, '2026-01-21 07:45:02'),
(514, 7, 3, 1, 4, 3, 1, 5, 'success', NULL, '2026-01-21 08:00:02'),
(515, 7, 8, 2, 2, 17, 1, 6, 'success', NULL, '2026-01-21 08:15:01'),
(516, 7, 8, 2, 5, 17, 1, 6, 'success', NULL, '2026-01-21 08:30:01'),
(517, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-21 08:45:02'),
(518, 7, 9, 2, 6, 19, 1, 6, 'success', NULL, '2026-01-21 09:00:02'),
(519, 7, 5, 2, 7, 5, 1, 7, 'success', NULL, '2026-01-21 09:15:01'),
(520, 11, 9, 3, 7, 13, 1, 12, 'success', NULL, '2026-01-21 09:15:01'),
(521, 7, 3, 2, 1, 3, 1, 7, 'success', NULL, '2026-01-21 09:30:01'),
(522, 11, 8, 3, 4, 12, 1, 12, 'success', NULL, '2026-01-21 09:30:01'),
(523, 7, 9, 2, 7, 19, 1, 7, 'success', NULL, '2026-01-21 09:45:02'),
(524, 11, 3, 3, 3, 8, 1, 12, 'success', NULL, '2026-01-21 09:45:02'),
(525, 7, 9, 2, 4, 19, 1, 7, 'success', NULL, '2026-01-21 10:00:02'),
(526, 11, 8, 3, 7, 12, 1, 12, 'success', NULL, '2026-01-21 10:00:02'),
(527, 7, 8, 2, 5, 17, 1, 8, 'success', NULL, '2026-01-21 10:15:01'),
(528, 11, 5, 3, 3, 10, 1, 13, 'success', NULL, '2026-01-21 10:15:01'),
(529, 7, 3, 2, 6, 3, 1, 8, 'success', NULL, '2026-01-21 10:30:01'),
(530, 11, 9, 3, 3, 13, 1, 13, 'success', NULL, '2026-01-21 10:30:01'),
(531, 12, 8, 1, 2, 23, 1, 3, 'success', NULL, '2026-01-21 10:45:01'),
(532, 7, 8, 2, 3, 17, 1, 8, 'success', NULL, '2026-01-21 10:45:01'),
(533, 11, 3, 3, 5, 8, 1, 13, 'success', NULL, '2026-01-21 10:45:01'),
(534, 12, 5, 1, 3, 22, 1, 3, 'success', NULL, '2026-01-21 11:00:01'),
(535, 7, 8, 2, 6, 17, 1, 8, 'success', NULL, '2026-01-21 11:00:01'),
(536, 11, 8, 3, 1, 12, 1, 13, 'success', NULL, '2026-01-21 11:00:02'),
(537, 12, 3, 1, 1, 24, 1, 3, 'success', NULL, '2026-01-21 11:15:02'),
(538, 11, 3, 3, 5, 8, 1, 14, 'success', NULL, '2026-01-21 11:15:02'),
(539, 12, 3, 1, 1, 24, 1, 3, 'success', NULL, '2026-01-21 11:30:02'),
(540, 11, 9, 3, 3, 13, 1, 14, 'success', NULL, '2026-01-21 11:30:02'),
(541, 12, 3, 1, 2, 24, 1, 4, 'success', NULL, '2026-01-21 11:45:02'),
(542, 11, 3, 3, 2, 8, 1, 14, 'success', NULL, '2026-01-21 11:45:02'),
(543, 12, 3, 1, 6, 24, 1, 4, 'success', NULL, '2026-01-21 12:00:01'),
(544, 11, 5, 3, 5, 10, 1, 14, 'success', NULL, '2026-01-21 12:00:01'),
(545, 12, 3, 1, 4, 24, 1, 4, 'success', NULL, '2026-01-21 12:15:02'),
(546, 12, 3, 1, 6, 24, 1, 4, 'success', NULL, '2026-01-21 12:30:02'),
(547, 12, 9, 1, 2, 21, 1, 5, 'success', NULL, '2026-01-21 12:45:02'),
(548, 12, 8, 1, 5, 23, 1, 5, 'success', NULL, '2026-01-21 13:00:01'),
(549, 12, 9, 1, 7, 21, 1, 5, 'success', NULL, '2026-01-21 13:15:01'),
(550, 12, 3, 1, 1, 24, 1, 5, 'success', NULL, '2026-01-21 13:30:01'),
(551, 12, 8, 2, 2, 23, 1, 6, 'success', NULL, '2026-01-21 13:45:02'),
(552, 12, 3, 2, 4, 24, 1, 6, 'success', NULL, '2026-01-21 14:00:02'),
(553, 12, 8, 2, 2, 23, 1, 6, 'success', NULL, '2026-01-21 14:15:01'),
(554, 7, 3, 3, 4, 3, 1, 12, 'success', NULL, '2026-01-21 14:15:01'),
(555, 12, 3, 2, 1, 24, 1, 6, 'success', NULL, '2026-01-21 14:30:01'),
(556, 7, 8, 3, 2, 17, 1, 12, 'success', NULL, '2026-01-21 14:30:01'),
(557, 12, 8, 2, 3, 23, 1, 7, 'success', NULL, '2026-01-21 14:45:01'),
(558, 7, 3, 3, 6, 3, 1, 12, 'success', NULL, '2026-01-21 14:45:01'),
(559, 12, 8, 2, 6, 23, 1, 7, 'success', NULL, '2026-01-21 15:00:01'),
(560, 7, 9, 3, 6, 19, 1, 12, 'success', NULL, '2026-01-21 15:00:01'),
(561, 12, 3, 2, 5, 24, 1, 7, 'success', NULL, '2026-01-21 15:15:01'),
(562, 7, 5, 3, 3, 5, 1, 13, 'success', NULL, '2026-01-21 15:15:01'),
(563, 12, 8, 2, 5, 23, 1, 7, 'success', NULL, '2026-01-21 15:30:01'),
(564, 7, 9, 3, 3, 19, 1, 13, 'success', NULL, '2026-01-21 15:30:01'),
(565, 12, 8, 2, 7, 23, 1, 8, 'success', NULL, '2026-01-21 15:45:01'),
(566, 7, 8, 3, 2, 17, 1, 13, 'success', NULL, '2026-01-21 15:45:01'),
(567, 12, 5, 2, 6, 22, 1, 8, 'success', NULL, '2026-01-21 16:00:02'),
(568, 7, 5, 3, 5, 5, 1, 13, 'success', NULL, '2026-01-21 16:00:02'),
(569, 12, 9, 2, 4, 21, 1, 8, 'success', NULL, '2026-01-21 16:15:02'),
(570, 7, 5, 3, 3, 5, 1, 14, 'success', NULL, '2026-01-21 16:15:02'),
(571, 12, 9, 2, 5, 21, 1, 8, 'success', NULL, '2026-01-21 16:30:02'),
(572, 7, 9, 3, 4, 19, 1, 14, 'success', NULL, '2026-01-21 16:30:02'),
(573, 7, 3, 3, 5, 3, 1, 14, 'success', NULL, '2026-01-21 16:45:01'),
(574, 7, 9, 3, 3, 19, 1, 14, 'success', NULL, '2026-01-21 17:00:02'),
(575, 12, 9, 3, 5, 21, 1, 12, 'success', NULL, '2026-01-21 19:45:01'),
(576, 12, 9, 3, 7, 21, 1, 12, 'success', NULL, '2026-01-21 20:00:02'),
(577, 12, 3, 3, 7, 24, 1, 12, 'success', NULL, '2026-01-21 20:15:02'),
(578, 12, 8, 3, 5, 23, 1, 12, 'success', NULL, '2026-01-21 20:30:01'),
(579, 12, 9, 3, 3, 21, 1, 13, 'success', NULL, '2026-01-21 20:45:01'),
(580, 12, 5, 3, 1, 22, 1, 13, 'success', NULL, '2026-01-21 21:00:01'),
(581, 12, 3, 3, 3, 24, 1, 13, 'success', NULL, '2026-01-21 21:15:01'),
(582, 12, 8, 3, 3, 23, 1, 13, 'success', NULL, '2026-01-21 21:30:02'),
(583, 12, 9, 3, 5, 21, 1, 14, 'success', NULL, '2026-01-21 21:45:01'),
(584, 12, 3, 3, 5, 24, 1, 14, 'success', NULL, '2026-01-21 22:00:01'),
(585, 12, 8, 3, 4, 23, 1, 14, 'success', NULL, '2026-01-21 22:15:01'),
(586, 12, 9, 3, 1, 21, 1, 14, 'success', NULL, '2026-01-21 22:30:02'),
(587, 7, 3, 1, 7, 3, 1, 3, 'success', NULL, '2026-01-22 18:15:01'),
(588, 7, 9, 1, 3, 19, 1, 3, 'success', NULL, '2026-01-22 18:30:01'),
(589, 7, 5, 1, 6, 5, 1, 3, 'success', NULL, '2026-01-22 18:45:01'),
(590, 7, 5, 1, 6, 5, 1, 3, 'success', NULL, '2026-01-22 19:00:01'),
(591, 7, 8, 1, 4, 17, 1, 4, 'success', NULL, '2026-01-22 19:15:01'),
(592, 7, 3, 1, 7, 3, 1, 4, 'success', NULL, '2026-01-22 19:30:01'),
(593, 7, 3, 1, 7, 3, 1, 4, 'success', NULL, '2026-01-22 19:45:01'),
(594, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-22 20:00:01'),
(595, 7, 8, 1, 2, 17, 1, 5, 'success', NULL, '2026-01-22 20:15:01'),
(596, 7, 9, 1, 6, 19, 1, 5, 'success', NULL, '2026-01-22 20:30:01'),
(597, 7, 8, 1, 7, 17, 1, 5, 'success', NULL, '2026-01-22 20:45:02'),
(598, 7, 3, 1, 5, 3, 1, 5, 'success', NULL, '2026-01-22 21:00:02'),
(599, 7, 8, 2, 6, 17, 1, 6, 'success', NULL, '2026-01-22 21:15:01'),
(600, 7, 5, 2, 4, 5, 1, 6, 'success', NULL, '2026-01-22 21:30:01'),
(601, 7, 3, 2, 2, 3, 1, 6, 'success', NULL, '2026-01-22 21:45:01'),
(602, 7, 3, 2, 5, 3, 1, 6, 'success', NULL, '2026-01-22 22:00:02'),
(603, 7, 8, 2, 5, 17, 1, 7, 'success', NULL, '2026-01-22 22:15:01'),
(604, 7, 5, 2, 6, 5, 1, 7, 'success', NULL, '2026-01-22 22:30:02'),
(605, 7, 5, 2, 4, 5, 1, 7, 'success', NULL, '2026-01-22 22:45:01'),
(606, 7, 5, 2, 6, 5, 1, 7, 'success', NULL, '2026-01-22 23:00:02'),
(607, 7, 9, 2, 5, 19, 1, 8, 'success', NULL, '2026-01-22 23:15:01'),
(608, 7, 3, 2, 2, 3, 1, 8, 'success', NULL, '2026-01-22 23:30:01'),
(609, 7, 3, 2, 1, 3, 1, 8, 'success', NULL, '2026-01-22 23:45:01'),
(610, 7, 3, 2, 7, 3, 1, 8, 'success', NULL, '2026-01-23 00:00:01'),
(611, 7, 8, 3, 3, 17, 1, 12, 'success', NULL, '2026-01-23 03:15:01'),
(612, 7, 3, 3, 5, 3, 1, 12, 'success', NULL, '2026-01-23 03:30:01'),
(613, 7, 8, 3, 3, 17, 1, 12, 'success', NULL, '2026-01-23 03:45:01'),
(614, 7, 3, 1, 7, 3, 1, 0, 'success', NULL, '2026-01-23 04:11:39'),
(615, 10, 5, 1, 3, 6, 1, 0, 'success', NULL, '2026-01-23 04:11:39'),
(616, 11, 3, 1, 7, 8, 1, 0, 'success', NULL, '2026-01-23 04:11:41'),
(617, 11, 5, 2, 5, 10, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(618, 10, 9, 2, 6, 14, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(619, 12, 5, 2, 2, 22, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(620, 11, 8, 3, 4, 12, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(621, 7, 9, 3, 3, 19, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(622, 10, 3, 3, 5, 7, 1, 0, 'success', NULL, '2026-01-23 04:11:42'),
(623, 7, 5, 1, 11, 5, 1, 3, 'success', NULL, '2026-01-23 17:45:02'),
(624, 7, 9, 1, 10, 19, 1, 3, 'success', NULL, '2026-01-23 18:00:03'),
(625, 7, 5, 1, 10, 5, 1, 3, 'success', NULL, '2026-01-23 18:15:02'),
(626, 7, 8, 1, 10, 17, 1, 3, 'success', NULL, '2026-01-23 18:30:02'),
(627, 7, 8, 1, 10, 17, 1, 4, 'success', NULL, '2026-01-23 18:45:01'),
(628, 7, 9, 1, 11, 19, 1, 4, 'success', NULL, '2026-01-23 19:00:02'),
(629, 7, 8, 1, 11, 17, 1, 4, 'success', NULL, '2026-01-23 19:15:01'),
(630, 7, 5, 1, 11, 5, 1, 4, 'success', NULL, '2026-01-23 19:30:02'),
(631, 7, 8, 1, 10, 17, 1, 5, 'success', NULL, '2026-01-23 19:45:02'),
(632, 7, 8, 1, 10, 17, 1, 5, 'success', NULL, '2026-01-23 20:00:02'),
(633, 7, 8, 1, 11, 17, 1, 5, 'success', NULL, '2026-01-23 20:15:11'),
(634, 7, 9, 1, 11, 19, 1, 5, 'success', NULL, '2026-01-23 20:30:02'),
(635, 7, 5, 2, 6, 5, 1, 6, 'success', NULL, '2026-01-23 20:45:02'),
(636, 7, 9, 2, 5, 19, 1, 6, 'success', NULL, '2026-01-23 21:00:03'),
(637, 7, 9, 2, 5, 19, 1, 6, 'success', NULL, '2026-01-23 21:15:02'),
(638, 7, 9, 2, 1, 19, 1, 6, 'success', NULL, '2026-01-23 21:30:02'),
(639, 7, 5, 2, 6, 5, 1, 7, 'success', NULL, '2026-01-23 21:45:01'),
(640, 7, 3, 2, 3, 3, 1, 7, 'success', NULL, '2026-01-23 22:00:02'),
(641, 7, 13, 2, 4, 31, 1, 7, 'success', NULL, '2026-01-23 22:15:02'),
(642, 7, 8, 2, 7, 17, 1, 7, 'success', NULL, '2026-01-23 22:30:02'),
(643, 7, 5, 2, 4, 5, 1, 8, 'success', NULL, '2026-01-23 22:45:02'),
(644, 7, 13, 2, 7, 31, 1, 8, 'success', NULL, '2026-01-23 23:00:01'),
(645, 7, 8, 2, 2, 17, 1, 8, 'success', NULL, '2026-01-23 23:15:02'),
(646, 7, 9, 2, 5, 19, 1, 8, 'success', NULL, '2026-01-23 23:30:02'),
(647, 7, 5, 3, 3, 5, 1, 12, 'success', NULL, '2026-01-24 02:45:02'),
(648, 7, 3, 3, 7, 3, 1, 12, 'success', NULL, '2026-01-24 03:00:02'),
(649, 7, 13, 3, 2, 31, 1, 12, 'success', NULL, '2026-01-24 03:15:02'),
(650, 7, 8, 3, 5, 17, 1, 12, 'success', NULL, '2026-01-24 03:30:02'),
(651, 7, 9, 3, 5, 19, 1, 13, 'success', NULL, '2026-01-24 03:45:02'),
(652, 7, 8, 3, 7, 17, 1, 13, 'success', NULL, '2026-01-24 04:00:02'),
(653, 7, 9, 3, 1, 19, 1, 13, 'success', NULL, '2026-01-24 04:15:02'),
(654, 7, 8, 3, 2, 17, 1, 13, 'success', NULL, '2026-01-24 04:30:02'),
(655, 7, 8, 3, 4, 17, 1, 14, 'success', NULL, '2026-01-24 04:45:02'),
(656, 7, 13, 3, 5, 31, 1, 14, 'success', NULL, '2026-01-24 05:00:02'),
(657, 7, 9, 3, 4, 19, 1, 14, 'success', NULL, '2026-01-24 05:15:01'),
(658, 7, 9, 3, 4, 19, 1, 14, 'success', NULL, '2026-01-24 05:30:02'),
(659, 14, 8, 1, 3, 34, 1, 3, 'success', NULL, '2026-01-24 08:15:02'),
(660, 14, 5, 1, 4, 35, 1, 3, 'success', NULL, '2026-01-24 08:30:02'),
(661, 14, 3, 1, 6, 33, 1, 3, 'success', NULL, '2026-01-24 13:45:01'),
(662, 14, 9, 1, 4, 32, 1, 3, 'success', NULL, '2026-01-24 14:00:02'),
(663, 7, 3, 1, 10, 3, 1, 3, 'success', NULL, '2026-01-24 14:15:02'),
(664, 14, 8, 1, 1, 34, 1, 3, 'success', NULL, '2026-01-24 14:15:02'),
(665, 7, 3, 1, 11, 3, 1, 3, 'success', NULL, '2026-01-24 14:30:02'),
(666, 14, 13, 1, 1, 36, 1, 3, 'success', NULL, '2026-01-24 14:30:02'),
(667, 7, 13, 1, 10, 37, 1, 3, 'success', NULL, '2026-01-24 14:45:02'),
(668, 14, 8, 1, 6, 34, 1, 4, 'success', NULL, '2026-01-24 14:45:02'),
(669, 7, 3, 1, 11, 3, 1, 3, 'success', NULL, '2026-01-24 15:00:02'),
(670, 14, 13, 1, 1, 36, 1, 4, 'success', NULL, '2026-01-24 15:00:02'),
(671, 7, 9, 1, 11, 19, 1, 4, 'success', NULL, '2026-01-24 15:15:02'),
(672, 14, 9, 1, 7, 32, 1, 4, 'success', NULL, '2026-01-24 15:15:02'),
(673, 7, 8, 1, 11, 17, 1, 4, 'success', NULL, '2026-01-24 15:30:02'),
(674, 14, 13, 1, 2, 36, 1, 4, 'success', NULL, '2026-01-24 15:30:02'),
(675, 7, 5, 1, 10, 5, 1, 4, 'success', NULL, '2026-01-24 15:45:02'),
(676, 14, 8, 1, 3, 34, 1, 5, 'success', NULL, '2026-01-24 15:45:02'),
(677, 7, 9, 1, 11, 19, 1, 4, 'success', NULL, '2026-01-24 16:00:02'),
(678, 14, 9, 1, 4, 32, 1, 5, 'success', NULL, '2026-01-24 16:00:02'),
(679, 7, 3, 1, 11, 3, 1, 5, 'success', NULL, '2026-01-24 16:15:02'),
(680, 14, 13, 1, 1, 36, 1, 5, 'success', NULL, '2026-01-24 16:15:02'),
(681, 7, 3, 1, 11, 3, 1, 5, 'success', NULL, '2026-01-24 16:30:03'),
(682, 14, 8, 1, 6, 34, 1, 5, 'success', NULL, '2026-01-24 16:30:03'),
(683, 7, 15, 1, 11, 38, 1, 5, 'success', NULL, '2026-01-24 16:45:02'),
(684, 14, 3, 2, 4, 33, 1, 6, 'success', NULL, '2026-01-24 16:45:02');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `reminder_messages`
--

CREATE TABLE `reminder_messages` (
  `id` int(10) UNSIGNED NOT NULL,
  `setting_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Belirli bir ayar için mi? NULL = hepsi için geçerli',
  `message_text` text NOT NULL COMMENT 'Mesaj içeriği',
  `message_type` enum('text','photo','video','audio') NOT NULL DEFAULT 'text' COMMENT 'Mesaj tipi',
  `media_path` varchar(255) DEFAULT NULL COMMENT 'Medya dosyası yolu (photo/video/audio için)',
  `gender_target` enum('all','male','female') NOT NULL DEFAULT 'all' COMMENT 'Hedef cinsiyet',
  `language_code` varchar(5) DEFAULT 'tr',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
  `sort_order` int(11) NOT NULL DEFAULT 0 COMMENT 'Sıralama',
  `usage_count` int(10) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Kaç kez kullanıldı',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hatırlatma mesaj şablonları';

--
-- Tablo döküm verisi `reminder_messages`
--

INSERT INTO `reminder_messages` (`id`, `setting_id`, `message_text`, `message_type`, `media_path`, `gender_target`, `language_code`, `is_active`, `sort_order`, `usage_count`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Merhaba, nasılsın? Seni özledim 💕', 'text', NULL, 'all', 'tr', 1, 0, 101, '2026-01-07 08:45:11', '2026-01-24 16:15:02'),
(2, NULL, 'Selam! Bugün nasıl geçiyor?', 'text', NULL, 'all', 'tr', 1, 1, 106, '2026-01-07 08:45:11', '2026-01-24 15:30:02'),
(3, NULL, 'Hey, uzun zamandır görüşemedik 😊', 'text', NULL, 'all', 'tr', 1, 2, 91, '2026-01-07 08:45:11', '2026-01-24 15:45:02'),
(4, NULL, 'Ne yapıyorsun? Merak ettim...', 'text', NULL, 'all', 'tr', 1, 3, 98, '2026-01-07 08:45:11', '2026-01-24 16:45:02'),
(5, NULL, 'Seninle konuşmak istiyorum 💬', 'text', NULL, 'all', 'tr', 1, 4, 101, '2026-01-07 08:45:11', '2026-01-24 05:00:01'),
(6, NULL, 'Selam yakışıklı, neredesin? 😍', 'text', NULL, 'male', 'tr', 1, 5, 88, '2026-01-07 08:45:11', '2026-01-24 16:30:03'),
(7, NULL, 'Seni düşünüyordum... 💭', 'text', NULL, 'male', 'tr', 1, 6, 103, '2026-01-07 08:45:11', '2026-01-24 15:15:02'),
(10, 1, 'Hey! You haven\'t been around for a while, I missed you 🥺', 'text', NULL, 'male', 'en', 1, 0, 9, '2026-01-23 13:28:33', '2026-01-24 15:45:01'),
(11, 1, 'Where have you been? Come chat with me!', 'text', NULL, 'male', 'en', 1, 0, 14, '2026-01-23 13:28:33', '2026-01-24 16:45:01');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `reminder_settings`
--

CREATE TABLE `reminder_settings` (
  `id` int(10) UNSIGNED NOT NULL,
  `hours_inactive` int(11) NOT NULL COMMENT 'Kaç saat inaktif kalınca tetiklensin',
  `min_messages` int(11) NOT NULL DEFAULT 1 COMMENT 'Minimum gönderilecek mesaj sayısı',
  `max_messages` int(11) NOT NULL DEFAULT 3 COMMENT 'Maximum gönderilecek mesaj sayısı',
  `min_interval_seconds` int(11) NOT NULL DEFAULT 60 COMMENT 'Mesajlar arası minimum bekleme (saniye)',
  `max_interval_seconds` int(11) NOT NULL DEFAULT 300 COMMENT 'Mesajlar arası maximum bekleme (saniye)',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
  `priority` int(11) NOT NULL DEFAULT 0 COMMENT 'Öncelik sırası (düşük = önce)',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Hatırlatma botu ayarları - her zaman dilimi için ayrı ayar';

--
-- Tablo döküm verisi `reminder_settings`
--

INSERT INTO `reminder_settings` (`id`, `hours_inactive`, `min_messages`, `max_messages`, `min_interval_seconds`, `max_interval_seconds`, `is_active`, `priority`, `created_at`, `updated_at`) VALUES
(1, 3, 1, 2, 60, 180, 1, 1, '2026-01-07 08:45:11', NULL),
(2, 6, 2, 4, 45, 120, 1, 2, '2026-01-07 08:45:11', NULL),
(3, 12, 3, 5, 30, 90, 1, 3, '2026-01-07 08:45:11', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `sent_gifts`
--

CREATE TABLE `sent_gifts` (
  `id` int(10) UNSIGNED NOT NULL,
  `gift_item_id` int(10) UNSIGNED DEFAULT NULL,
  `sender_id` int(10) UNSIGNED NOT NULL,
  `receiver_id` int(10) UNSIGNED NOT NULL,
  `gift_type` enum('lottie','gif','png') DEFAULT 'png',
  `gift_name` varchar(100) DEFAULT '',
  `gift_emoji` varchar(20) DEFAULT '?',
  `credits_sent` int(10) UNSIGNED DEFAULT 0,
  `credits_received` int(10) UNSIGNED DEFAULT 0,
  `commission` int(10) UNSIGNED DEFAULT 0,
  `gift_id` int(10) UNSIGNED NOT NULL,
  `message_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Mesaj içinde gönderildi ise',
  `credits_spent` int(10) UNSIGNED NOT NULL,
  `sent_by_admin_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `sent_gifts`
--

INSERT INTO `sent_gifts` (`id`, `gift_item_id`, `sender_id`, `receiver_id`, `gift_type`, `gift_name`, `gift_emoji`, `credits_sent`, `credits_received`, `commission`, `gift_id`, `message_id`, `credits_spent`, `sent_by_admin_id`, `created_at`) VALUES
(1, 2, 12, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-21 04:07:00'),
(2, 2, 12, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-21 04:07:49'),
(3, 2, 12, 9, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-21 04:52:59'),
(5, 2, 2, 9, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:37:34'),
(6, 2, 2, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:37:56'),
(8, 2, 2, 9, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:38:24'),
(9, 2, 2, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:38:32'),
(10, 2, 2, 9, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:38:45'),
(12, 2, 2, 9, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:47:54'),
(13, 2, 2, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:48:33'),
(14, 2, 2, 8, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 20:55:29'),
(15, 2, 2, 3, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 21:02:40'),
(16, 2, 2, 13, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 21:27:21'),
(17, 2, 2, 13, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 21:30:47'),
(19, 2, 2, 3, 'png', 'kalp', '🎁', 105, 84, 21, 2, NULL, 105, NULL, '2026-01-23 22:03:20');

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
  `viewed_at` timestamp NULL DEFAULT current_timestamp(),
  `credits_spent` int(10) UNSIGNED DEFAULT 0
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
(45, 'admin_offline_timeout', '10', 'integer', 'admin_settings', 'Admin Offline Süresi (dk)', 'Bu süre aktivite olmazsa admin offline sayılır', 5, 60, 1, 5, NULL, '2025-12-21 12:35:49', '2025-12-21 12:35:49'),
(46, 'cost_unlock_photo', '10', 'integer', 'media_unlock_costs', 'Fotoğraf Açma Kredisi', 'Fotoğraf Açma Kredisi', NULL, NULL, 1, 1, NULL, '2026-01-06 12:46:43', '2026-01-06 12:46:43'),
(47, 'cost_unlock_video', '20', 'integer', 'media_unlock_costs', 'Video Açma Kredisi', 'Video Açma Kredisi', NULL, NULL, 1, 2, NULL, '2026-01-06 12:46:43', '2026-01-06 12:46:43'),
(48, 'cost_unlock_audio', '15', 'integer', 'media_unlock_costs', 'Ses Açma Kredisi', 'Ses Açma Kredisi', NULL, NULL, 1, 3, NULL, '2026-01-06 12:46:43', '2026-01-06 12:46:43'),
(49, 'cost_highlight_profile', '50', 'integer', 'profile_costs', 'Profil Öne Çıkarma', 'Profili öne çıkarma maliyeti', NULL, NULL, 1, 10, NULL, '2026-01-07 08:58:55', '2026-01-07 08:58:55'),
(50, 'cost_view_story', '3', 'integer', 'profile_costs', 'Story İzleme', 'Story izleme maliyeti', 0, 50, 1, 7, NULL, '2026-01-21 02:03:25', '2026-01-21 02:03:25');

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
(65, 'tr', 'common.mark_all_read', 'Tümünü Okundu İşaretle', '2025-12-21 12:29:31', '2026-01-23 12:46:21'),
(66, 'tr', 'common.insufficient_credit', 'Yetersiz Kredi', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(67, 'tr', 'common.buy_credit', 'Kredi Al', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(68, 'tr', 'home.new_members', 'Yeni Üyeler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(69, 'tr', 'home.nearby', 'Yakındakiler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(70, 'tr', 'home.online', 'Online', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(71, 'tr', 'home.favorites', 'Favori', '2025-12-21 12:29:31', '2026-01-23 12:46:21'),
(72, 'tr', 'home.earn_credits', 'Kredi Kazan', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(73, 'tr', 'home.notifications', 'Bildirimler', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(74, 'tr', 'home.all_notifications_read', 'Tüm bildirimler okundu olarak işaretlendi', '2025-12-21 12:29:31', '2026-01-23 12:46:21'),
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
(127, 'tr', 'profile.photos', 'Fotoğraflarım', '2025-12-21 12:29:31', '2026-01-23 12:16:42'),
(128, 'tr', 'profile.message', 'Mesaj', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(129, 'tr', 'profile.video_call', 'Video Ara', '2025-12-21 12:29:31', '2026-01-23 12:16:42'),
(130, 'tr', 'profile.audio_call', 'Sesli Ara', '2025-12-21 12:29:31', '2026-01-23 12:16:42'),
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
(144, 'tr', 'calls.no_calls', 'Henüz arama yapmadınız', '2025-12-21 12:29:31', '2026-01-23 09:46:46'),
(145, 'tr', 'calls.video_call', 'Görüntülü', '2025-12-21 12:29:31', '2026-01-23 09:46:46'),
(146, 'tr', 'calls.audio_call', 'Sesli', '2025-12-21 12:29:31', '2026-01-23 09:46:46'),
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
(167, 'tr', 'chat.type_message_cost', 'Mesaj yazın...', '2025-12-21 12:29:31', '2026-01-11 23:00:48'),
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
(244, 'tr', 'snackbar.story_credit_required', 'Hikayeyi izlemek için {{cost}} kredi gerekli', '2025-12-21 12:29:31', '2026-01-22 14:14:17'),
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
(321, 'tr', 'auth.welcome_new_user', 'Hoş geldiniz!', '2025-12-21 12:29:31', '2025-12-21 12:29:31'),
(322, 'tr', 'filter.title', 'Filtrele', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(323, 'tr', 'filter.gender', 'Cinsiyet', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(324, 'tr', 'filter.age_range', 'Yaş Aralığı', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(325, 'tr', 'filter.country', 'Ülke', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(326, 'tr', 'filter.apply', 'Uygula', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(327, 'tr', 'filter.clear', 'Temizle', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(328, 'tr', 'filter.all', 'Hepsi', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(329, 'tr', 'empty.no_notifications', 'Henüz bildiriminiz yok', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(330, 'tr', 'empty.no_stories', 'Henüz story yüklemediniz', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(331, 'tr', 'empty.no_biography', 'Henüz biyografi eklenmemiş.', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(332, 'tr', 'empty.no_photos', 'Henüz fotoğraf yok', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(333, 'tr', 'empty.no_matches', 'Henüz eşleşmeniz yok', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(334, 'tr', 'empty.no_likes', 'Henüz sizi beğenen yok', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(335, 'tr', 'empty.no_calls', 'Henüz arama yapmadınız', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(336, 'tr', 'empty.no_gifts', 'Henüz hediye yok', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(337, 'tr', 'country.turkey', 'Türkiye', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(338, 'tr', 'country.germany', 'Almanya', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(339, 'tr', 'country.netherlands', 'Hollanda', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(340, 'tr', 'country.france', 'Fransa', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(341, 'tr', 'country.uk', 'İngiltere', '2026-01-23 08:31:15', '2026-01-23 12:46:21'),
(342, 'tr', 'home.highlighted', 'ÖNE ÇIKAN', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(343, 'tr', 'home.story_hint', 'İlginç bir story yükleyin', '2026-01-23 08:31:15', '2026-01-23 08:31:15'),
(344, 'en', 'auth.welcome', 'Welcome', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(345, 'en', 'auth.login_subtitle', 'Login to your account', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(346, 'en', 'auth.login', 'Login', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(347, 'en', 'auth.logout', 'Logout', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(348, 'en', 'auth.register', 'Register', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(349, 'en', 'auth.email', 'Email', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(350, 'en', 'auth.email_hint', 'example@mail.com', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(351, 'en', 'auth.password', 'Password', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(352, 'en', 'auth.password_confirm', 'Confirm Password', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(353, 'en', 'auth.forgot_password', 'Forgot Password', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(354, 'en', 'auth.forgot_password_title', 'Forgot Your Password?', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(355, 'en', 'auth.forgot_password_subtitle', 'Enter your email address, we will send you a password reset link.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(356, 'en', 'auth.no_account', 'Don\'t have an account? ', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(357, 'en', 'auth.have_account', 'Already have an account? ', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(358, 'en', 'auth.create_account', 'Create Account', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(359, 'en', 'auth.register_subtitle', 'Create your new account', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(360, 'en', 'auth.nickname', 'Nickname', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(361, 'en', 'auth.nickname_helper', 'You can use letters, numbers and underscores', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(362, 'en', 'auth.gender', 'Gender', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(363, 'en', 'auth.country', 'Country', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(364, 'en', 'auth.city', 'City', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(365, 'en', 'auth.district_optional', 'District (Optional)', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(366, 'en', 'auth.back_to_login', 'Back to Login', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(367, 'en', 'auth.email_sent', 'Email Sent!', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(368, 'en', 'auth.reset_link_sent', 'Password reset link has been sent to {{email}}.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(369, 'en', 'auth.check_email_click_link', 'Check your inbox and click the link.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(370, 'en', 'auth.resend', 'Resend', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(371, 'en', 'auth.login_with', 'Login with {{provider}}', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(372, 'en', 'auth.social_login_dev', 'Login with {{provider}} is currently in development.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(373, 'en', 'auth.quick_login', 'Quick one-click login', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(374, 'en', 'auth.account_link_support', 'Account linking support', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(375, 'en', 'auth.register_with_email', 'Register with Email', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(376, 'en', 'auth.continue_with_google', 'Continue with Google', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(377, 'en', 'auth.continue_with_apple', 'Continue with Apple', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(378, 'en', 'auth.social_login_failed', 'Login failed. Please try again.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(379, 'en', 'auth.profile_required', 'Profile information is required for registration', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(380, 'en', 'auth.welcome_new_user', 'Welcome!', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(381, 'en', 'validation.email_required', 'Email is required', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(382, 'en', 'validation.email_invalid', 'Enter a valid email address', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(383, 'en', 'validation.password_required', 'Password is required', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(384, 'en', 'validation.password_min_length', 'Password must be at least 6 characters', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(385, 'en', 'validation.password_confirm_required', 'Password confirmation is required', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(386, 'en', 'validation.passwords_not_match', 'Passwords do not match', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(387, 'en', 'validation.nickname_required', 'Nickname is required', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(388, 'en', 'validation.nickname_format', 'Only letters, numbers and underscores', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(389, 'en', 'validation.min_chars', 'Must be at least {{count}} characters', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(390, 'en', 'validation.location_required', 'Please select a location', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(391, 'en', 'validation.gender_required', 'Please select gender', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(392, 'en', 'validation.country_required', 'Select country', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(393, 'en', 'validation.city_required', 'Select city', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(394, 'en', 'common.ok', 'OK', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(395, 'en', 'common.cancel', 'Cancel', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(396, 'en', 'common.close', 'Close', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(397, 'en', 'common.send', 'Send', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(398, 'en', 'common.save', 'Save', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(399, 'en', 'common.delete', 'Delete', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(400, 'en', 'common.edit', 'Edit', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(401, 'en', 'common.search', 'Search', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(402, 'en', 'common.or', 'or', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(403, 'en', 'common.info', 'Info', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(404, 'en', 'common.all', 'All', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(405, 'en', 'common.male', 'Male', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(406, 'en', 'common.female', 'Female', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(407, 'en', 'common.turkish', 'Turkish', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(408, 'en', 'common.english', 'English', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(409, 'en', 'common.credit', 'Credit', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(410, 'en', 'common.credits', 'Credits', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(411, 'en', 'common.popular', 'Popular', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(412, 'en', 'common.best_value', 'Best Value', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(413, 'en', 'common.mark_all_read', 'Mark All Read', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(414, 'en', 'common.insufficient_credit', 'Insufficient Credit', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(415, 'en', 'common.buy_credit', 'Buy Credit', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(416, 'en', 'common.user', 'User', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(417, 'en', 'common.total', 'Total', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(418, 'en', 'common.free', 'Free', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(419, 'en', 'home.new_members', 'New Members', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(420, 'en', 'home.nearby', 'Nearby', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(421, 'en', 'home.online', 'Online', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(422, 'en', 'home.favorites', 'Favorite', '2026-01-23 08:31:31', '2026-01-23 12:46:21'),
(423, 'en', 'home.earn_credits', 'Earn', '2026-01-23 08:31:31', '2026-01-23 12:54:06'),
(424, 'en', 'home.notifications', 'Notifications', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(425, 'en', 'home.all_notifications_read', 'All notifications marked as read', '2026-01-23 08:31:31', '2026-01-23 12:46:21'),
(426, 'en', 'home.new_like', 'New Like', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(427, 'en', 'home.someone_liked_profile', 'Someone liked your profile', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(428, 'en', 'home.new_message', 'New Message', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(429, 'en', 'home.you_have_message', 'You have a new message', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(430, 'en', 'home.gift_received', 'Gift Received', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(431, 'en', 'home.someone_sent_gift', 'Someone sent you a gift', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(432, 'en', 'home.filters', 'Filters', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(433, 'en', 'home.no_users_found', 'No users found', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(434, 'en', 'home.no_results', 'No results', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(435, 'en', 'home.search_by_nickname', 'Search by nickname...', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(436, 'en', 'home.story_coming_soon', 'Story feature coming soon', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(437, 'en', 'home.match_coming_soon', 'Match feature coming soon', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(438, 'en', 'home.credit_store', 'Credit Store', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(439, 'en', 'home.watch_ad', 'Watch Ad', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(440, 'en', 'home.earn_per_ad', 'Earn 5 credits per ad!', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(441, 'en', 'home.ad_system_preparing', 'Ad system is preparing...', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(442, 'en', 'home.watch_ad_credits', 'Watch Ad (+5 Credits)', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(443, 'en', 'home.credit_purchase_started', '{{credits}} credit purchase started', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(444, 'en', 'home.my_profile', 'My Profile', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(445, 'en', 'home.help', 'Help', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(446, 'en', 'home.faq', 'FAQ', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(447, 'en', 'home.contact_us', 'Contact Us', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(448, 'en', 'home.report_bug', 'Report Bug', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(449, 'en', 'home.story', 'Story', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(450, 'en', 'home.match', 'Match', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(451, 'en', 'home.messages', 'Messages', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(452, 'en', 'home.calls', 'Calls', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(453, 'en', 'home.market', 'Market', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(454, 'en', 'home.highlighted', 'FEATURED', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(455, 'en', 'home.story_hint', 'Upload an interesting story', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(456, 'en', 'settings.title', 'Settings', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(457, 'en', 'settings.language', 'Language', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(458, 'en', 'settings.language_info', 'Language settings updated', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(459, 'en', 'settings.notifications', 'Notifications', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(460, 'en', 'settings.notifications_on', 'Notifications on', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(461, 'en', 'settings.notifications_off', 'Notifications off', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(462, 'en', 'settings.theme', 'Theme', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(463, 'en', 'settings.dark', 'Dark', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(464, 'en', 'settings.light', 'Light', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(465, 'en', 'settings.privacy_policy', 'Privacy Policy', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(466, 'en', 'settings.terms', 'Terms of Service', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(467, 'en', 'settings.version', 'App Version', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(468, 'en', 'profile.not_found', 'Profile not found', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(469, 'en', 'profile.added_to_favorites', 'Added to favorites', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(470, 'en', 'profile.removed_from_favorites', 'Removed from favorites', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(471, 'en', 'profile.report', 'Report', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(472, 'en', 'profile.block', 'Block', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(473, 'en', 'profile.block_user', 'Block User', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(474, 'en', 'profile.select_reason', 'Select your report reason:', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(475, 'en', 'profile.report_received', 'Your report has been received. Thank you.', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(476, 'en', 'profile.no_video_call', 'This user does not have video call feature', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(477, 'en', 'profile.no_audio_call', 'This user does not have audio call feature', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(478, 'en', 'profile.about', 'About', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(479, 'en', 'profile.interesting_story', 'Interesting Story', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(480, 'en', 'profile.photos', 'My Photos', '2026-01-23 08:31:31', '2026-01-23 12:16:30'),
(481, 'en', 'profile.message', 'Message', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(482, 'en', 'profile.video_call', 'Video Call', '2026-01-23 08:31:31', '2026-01-23 12:16:30'),
(483, 'en', 'profile.audio_call', 'Audio Call', '2026-01-23 08:31:31', '2026-01-23 12:16:30'),
(484, 'en', 'profile.gift', 'Gift', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(485, 'en', 'profile.send_gift', 'Send Gift', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(486, 'en', 'profile.read_more', 'Read More', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(487, 'en', 'profile.read_story', 'Read Story', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(488, 'en', 'profile.read_more_credits', 'Read More (5 Credits)', '2026-01-23 08:31:31', '2026-01-23 08:31:31'),
(489, 'en', 'chat.conversations', 'Conversations', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(490, 'en', 'chat.no_conversations', 'No conversations yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(491, 'en', 'chat.start_conversation', 'Visit a user profile to start a conversation', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(492, 'en', 'chat.type_message', 'Type your message...', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(493, 'en', 'chat.send_message', 'Send Message', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(494, 'en', 'chat.message_sent', 'Message sent', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(495, 'en', 'chat.online', 'Online', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(496, 'en', 'chat.offline', 'Offline', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(497, 'en', 'chat.last_seen', 'Last seen', '2026-01-23 08:31:32', '2026-01-23 08:31:32');
INSERT INTO `translations` (`id`, `language_code`, `translation_key`, `translation_value`, `created_at`, `updated_at`) VALUES
(498, 'en', 'chat.no_messages', 'No messages yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(499, 'en', 'chat.start_conversation_hint', 'Visit a profile to\nstart messaging', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(500, 'en', 'chat.search_profiles', 'Search Profiles', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(501, 'en', 'chat.new_conversation', 'New conversation', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(502, 'en', 'chat.receiver_not_found', 'Receiver not found', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(503, 'en', 'chat.message_send_failed', 'Message could not be sent', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(504, 'en', 'chat.message_costs', 'Message Costs', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(505, 'en', 'chat.text_message', 'Text message', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(506, 'en', 'chat.photo', 'Photo', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(507, 'en', 'chat.voice_message', 'Voice message', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(508, 'en', 'chat.start_chatting', 'Start chatting!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(509, 'en', 'chat.send_first_message', 'Send your first message', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(510, 'en', 'chat.type_message_cost', 'Type a message... (1 credit)', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(511, 'en', 'chat.view_profile', 'View Profile', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(512, 'en', 'chat.delete_conversation', 'Delete Conversation', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(513, 'en', 'chat.delete_confirmation', 'This conversation and all messages will be permanently deleted. This action cannot be undone.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(514, 'en', 'chat.conversation_deleted', 'Conversation deleted', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(515, 'en', 'chat.delete_failed', 'Could not delete conversation', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(516, 'en', 'calls.history', 'Call History', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(517, 'en', 'calls.no_calls', 'No calls yet', '2026-01-23 08:31:32', '2026-01-23 09:46:56'),
(518, 'en', 'calls.video_call', 'Video Call', '2026-01-23 08:31:32', '2026-01-23 12:16:30'),
(519, 'en', 'calls.audio_call', 'Audio Call', '2026-01-23 08:31:32', '2026-01-23 12:16:30'),
(520, 'en', 'calls.incoming', 'Incoming', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(521, 'en', 'calls.outgoing', 'Outgoing', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(522, 'en', 'calls.missed', 'Missed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(523, 'en', 'calls.duration', 'Duration', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(524, 'en', 'calls.calling', 'Calling...', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(525, 'en', 'calls.call_cancelled', 'Call cancelled', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(526, 'en', 'calls.call_ended', 'Call ended', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(527, 'en', 'calls.insufficient_credit_call', '{{cost}} credits required for {{type}} call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(528, 'en', 'calls.call_failed', 'Call failed', '2026-01-23 08:31:32', '2026-01-23 12:16:30'),
(529, 'en', 'calls.connecting', 'Connecting...', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(530, 'en', 'calls.end', 'End', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(531, 'en', 'calls.speaker', 'Speaker', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(532, 'en', 'calls.earphone', 'Earphone', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(533, 'en', 'calls.mute', 'Mute', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(534, 'en', 'calls.unmute', 'Unmute', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(535, 'en', 'calls.audio', 'Audio', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(536, 'en', 'edit_profile.title', 'Edit Profile', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(537, 'en', 'edit_profile.select_photo', 'Select Photo', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(538, 'en', 'edit_profile.camera', 'Camera', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(539, 'en', 'edit_profile.take_new_photo', 'Take a new photo', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(540, 'en', 'edit_profile.gallery', 'Gallery', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(541, 'en', 'edit_profile.select_from_gallery', 'Select from gallery', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(542, 'en', 'edit_profile.photo_uploaded', 'Photo uploaded!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(543, 'en', 'edit_profile.change_photo', 'Change Photo', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(544, 'en', 'edit_profile.current_credits', 'Your Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(545, 'en', 'edit_profile.nickname_readonly', 'Nickname cannot be changed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(546, 'en', 'edit_profile.update_biography', 'Update Biography', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(547, 'en', 'edit_profile.biography_not_changed', 'Biography not changed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(548, 'en', 'edit_profile.biography_updated', 'Biography updated', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(549, 'en', 'edit_profile.bio_hint', 'Tell us about yourself...', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(550, 'en', 'edit_profile.bio_cost', '10 Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(551, 'en', 'edit_profile.save_bio', 'Save Biography', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(552, 'en', 'edit_profile.update_story', 'Update Story', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(553, 'en', 'edit_profile.story_not_changed', 'Story not changed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(554, 'en', 'edit_profile.story_updated', 'Story updated', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(555, 'en', 'edit_profile.story_hint', 'Share an interesting story...', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(556, 'en', 'edit_profile.story_cost', '15 Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(557, 'en', 'edit_profile.save_story', 'Save Story', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(558, 'en', 'market.title', 'Market', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(559, 'en', 'market.buy_credits', 'Buy Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(560, 'en', 'market.earn_credits', 'Earn', '2026-01-23 08:31:32', '2026-01-23 12:54:16'),
(561, 'en', 'market.no_packages', 'No packages available', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(562, 'en', 'market.popular', 'Popular', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(563, 'en', 'market.bonus', 'Bonus', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(564, 'en', 'market.discount', 'Discount', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(565, 'en', 'market.buy', 'Buy', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(566, 'en', 'market.watch_ad_earn', 'Watch Ad, Earn Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(567, 'en', 'market.remaining_today', 'Remaining Today', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(568, 'en', 'market.watch_now', 'Watch Now', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(569, 'en', 'market.limit_reached', 'Daily Limit Reached', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(570, 'en', 'market.how_it_works', 'How It Works?', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(571, 'en', 'market.ad_description', 'You can earn credits by watching short ads.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(572, 'en', 'market.daily_reset', 'Daily Reset', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(573, 'en', 'market.reset_description', 'Your ad quota resets at midnight.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(574, 'en', 'gift.send_gift', 'Send Gift', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(575, 'en', 'gift.all', 'All', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(576, 'en', 'gift.no_gifts', 'No gifts found', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(577, 'en', 'gift.send', 'Send', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(578, 'en', 'gift.gift', 'Gift', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(579, 'en', 'gift.sent_success', 'Gift sent successfully!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(580, 'en', 'story.upload', 'Upload Story', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(581, 'en', 'story.pending_approval', 'Story sent for admin approval', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(582, 'en', 'story.approved', 'Approved', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(583, 'en', 'story.rejected', 'Rejected', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(584, 'en', 'story.max_pending', 'Maximum 3 stories can be pending approval', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(585, 'en', 'story.upload_cost', 'Uploading story costs {{cost}} credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(586, 'en', 'story.expires_in', 'Expires in {{hours}} hours', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(587, 'en', 'story.no_stories', 'No stories yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(588, 'en', 'story.my_stories', 'My Stories', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(589, 'en', 'story.deleted', 'Story deleted', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(590, 'en', 'match.its_a_match', 'It\'s a Match! 🎉', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(591, 'en', 'match.swipe_recorded', 'Swipe recorded', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(592, 'en', 'match.already_swiped', 'You already swiped this user', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(593, 'en', 'match.cant_swipe_self', 'You can\'t swipe yourself', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(594, 'en', 'match.insufficient_credits', 'Insufficient credits. This action requires {{cost}} credits.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(595, 'en', 'match.free_swipes_remaining', 'Free swipes remaining: {{count}}', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(596, 'en', 'match.no_more_free_swipes', 'No more free swipes', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(597, 'en', 'match.discover_empty', 'No more users to show', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(598, 'en', 'match.unmatched', 'Unmatched', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(599, 'en', 'match.likes_you', 'Likes you', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(600, 'en', 'match.super_liked_you', 'Super liked you', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(601, 'en', 'match.you_matched', 'You matched!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(602, 'en', 'time.minutes_ago', '{{count}} min ago', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(603, 'en', 'time.hour_ago', '{{count}} hour ago', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(604, 'en', 'time.hours_ago', '{{count}} hours ago', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(605, 'en', 'time.today', 'Today', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(606, 'en', 'time.yesterday', 'Yesterday', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(607, 'en', 'time.just_now', 'Just now', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(608, 'en', 'error.insufficient_credit', 'Insufficient credit', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(609, 'en', 'error.language_not_found', 'Language not found', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(610, 'en', 'error.story_not_found', 'Story not found', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(611, 'en', 'error.page_not_found', 'Page not found', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(612, 'en', 'error.ad_failed', 'Could not load ad', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(613, 'en', 'error.purchase_failed', 'Purchase failed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(614, 'en', 'error.update_failed', 'Update failed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(615, 'en', 'error.connection_error', 'Connection error', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(616, 'en', 'app.tagline', 'Find Love', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(617, 'en', 'credit.insufficient', 'Insufficient Credit', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(618, 'en', 'credit.required_for', 'required for', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(619, 'en', 'credit.required', 'Required', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(620, 'en', 'credit.current', 'Current', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(621, 'en', 'credit.deficit', 'Deficit', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(622, 'en', 'credit.watch_ad', 'Watch Ad', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(623, 'en', 'credit.buy_credits', 'Buy Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(624, 'en', 'credit.still_need', 'You still need:', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(625, 'en', 'credit.ads_needed', 'ads needed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(626, 'en', 'credit.daily_limit_reached', 'Daily ad limit reached', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(627, 'en', 'credit.cost_info', '{{cost}} Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(628, 'en', 'credit.balance', '{{balance}} Credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(629, 'en', 'credit.spent', '{{cost}} credits spent', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(630, 'en', 'dialog.call_title', '{{type}} Call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(631, 'en', 'dialog.call_message', '{{cost}} credits required for {{type}} call.\nYour balance: {{balance}}', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(632, 'en', 'dialog.call_button', 'Call ({{cost}} Credits)', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(633, 'en', 'dialog.credits_spent', '{{cost}} credits will be spent', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(634, 'en', 'dialog.bio_update_confirm', 'Updating your biography will cost {{cost}} credits.\n\nDo you want to continue?', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(635, 'en', 'dialog.story_update_confirm', 'Updating your story will cost {{cost}} credits.\n\nDo you want to continue?', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(636, 'en', 'dialog.story_read_confirm', 'Reading the full story will cost {{cost}} credits.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(637, 'en', 'dialog.gift_confirm', 'Are you sure you want to send {{gift}} to {{nickname}}?', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(638, 'en', 'dialog.block_confirm', 'Blocked users cannot send you messages or see your profile.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(639, 'en', 'dialog.update_button', 'Update ({{cost}} Credits)', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(640, 'en', 'dialog.read_button', 'Read ({{cost}} Credits)', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(641, 'en', 'snackbar.video_call_credit_required', '{{cost}} credits required for video call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(642, 'en', 'snackbar.audio_call_credit_required', '{{cost}} credits required for audio call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(643, 'en', 'snackbar.call_connected', '{{cost}} credits spent. Call connected!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(644, 'en', 'snackbar.story_credit_required', '{{cost}} credits required to read story', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(645, 'en', 'snackbar.photo_credit_required', '{{cost}} credits required to view photo', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(646, 'en', 'snackbar.bio_credit_required', '{{cost}} credits required to update biography', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(647, 'en', 'snackbar.story_update_credit_required', '{{cost}} credits required to update story', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(648, 'en', 'snackbar.gift_sent', '{{gift}} sent! ({{cost}} credits)', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(649, 'en', 'snackbar.credit_purchase_started', '{{credits}} credit purchase started', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(650, 'en', 'transaction.message_sent', 'Message sent', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(651, 'en', 'transaction.video_call', 'Video call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(652, 'en', 'transaction.audio_call', 'Audio call', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(653, 'en', 'transaction.credits_purchased', 'Credits purchased', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(654, 'en', 'transaction.ad_watched', 'Ad watched', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(655, 'en', 'transaction.photo_viewed', 'Photo viewed', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(656, 'en', 'transaction.story_read', 'Story read', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(657, 'en', 'ad.watch_to_earn', 'Watch ads, earn credits!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(658, 'en', 'ad.reward_earned', 'Congratulations! You earned {{credits}} credits!', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(659, 'en', 'ad.daily_limit_reached', 'Daily ad limit reached. Try again tomorrow.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(660, 'en', 'ad.please_wait', 'Please wait {{seconds}} seconds.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(661, 'en', 'ad.remaining_today', 'Ads you can watch today: {{count}}', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(662, 'en', 'ad.total_earned', 'Total earned: {{credits}} credits', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(663, 'en', 'filter.title', 'Filter', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(664, 'en', 'filter.gender', 'Gender', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(665, 'en', 'filter.age_range', 'Age Range', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(666, 'en', 'filter.country', 'Country', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(667, 'en', 'filter.apply', 'Apply', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(668, 'en', 'filter.clear', 'Clear', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(669, 'en', 'filter.all', 'All', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(670, 'en', 'empty.no_notifications', 'No notifications yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(671, 'en', 'empty.no_stories', 'You haven\'t uploaded any stories yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(672, 'en', 'empty.no_biography', 'No biography added yet.', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(673, 'en', 'empty.no_photos', 'No photos yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(674, 'en', 'empty.no_matches', 'No matches yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(675, 'en', 'empty.no_likes', 'No one has liked you yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(676, 'en', 'empty.no_calls', 'No calls yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(677, 'en', 'empty.no_gifts', 'No gifts yet', '2026-01-23 08:31:32', '2026-01-23 08:31:32'),
(678, 'en', 'country.turkey', 'Turkey', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(679, 'en', 'country.germany', 'Germany', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(680, 'en', 'country.netherlands', 'Netherlands', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(681, 'en', 'country.france', 'France', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(682, 'en', 'country.uk', 'United Kingdom', '2026-01-23 08:31:32', '2026-01-23 12:46:21'),
(683, 'tr', 'market.diamond', 'Elmas', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(684, 'tr', 'market.diamonds_added', '+{{count}} Elmas eklendi!', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(685, 'tr', 'market.purchase_failed', 'Satın alma başarısız', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(687, 'tr', 'calls.title', 'Arama Geçmişi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(688, 'tr', 'calls.all', 'Tümü', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(689, 'tr', 'calls.video', 'Video', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(690, 'tr', 'calls.total_calls', 'Toplam Arama', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(691, 'tr', 'calls.total_duration', 'Toplam Süre', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(692, 'tr', 'calls.credits_spent', 'Harcanan Kredi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(693, 'tr', 'calls.start_calling', 'Birini arayarak başlayın!', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(694, 'tr', 'calls.call_again', 'Tekrar Ara', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(695, 'tr', 'time.minutes_ago_tr', '{{count}} dk önce', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(696, 'tr', 'time.hours_ago_tr', '{{count}} saat önce', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(697, 'tr', 'time.yesterday_with_time', 'Dün {{time}}', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(698, 'tr', 'time.days_ago', '{{count}} gün önce', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(704, 'tr', 'match.my_matches', 'Eşleşmelerim', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(705, 'tr', 'match.likes_me', 'Beni Beğenenler', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(706, 'tr', 'match.remove_match', 'Eşleşmeyi Kaldır', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(707, 'tr', 'match.remove_confirm', '{{nickname}} ile eşleşmeyi kaldırmak istediğinize emin misiniz?', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(708, 'tr', 'match.removed', 'Eşleşme kaldırıldı', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(709, 'tr', 'match.no_matches', 'Henüz eşleşmeniz yok', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(710, 'tr', 'match.start_discovering', 'Keşfet\'e gidip beğenmeye başlayın!', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(711, 'tr', 'match.discover', 'Keşfet', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(712, 'tr', 'match.matched_at', 'Eşleşme: {{date}}', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(713, 'tr', 'match.message', 'Mesaj', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(714, 'tr', 'match.remove', 'Kaldır', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(715, 'tr', 'match.loads_failed', 'Eşleşmeler yüklenemedi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(716, 'tr', 'common.retry', 'Tekrar Dene', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(717, 'tr', 'common.error', 'Bir hata oluştu', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(720, 'tr', 'story.add', 'Story Ekle', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(721, 'tr', 'story.new_members', 'Yeni Üyeler', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(722, 'tr', 'story.nearby', 'Yakındakiler', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(723, 'tr', 'story.search', 'Ara', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(724, 'tr', 'story.earn_credits', 'Kredi Kazan', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(725, 'tr', 'story.online', 'Online', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(726, 'tr', 'story.favorite', 'Favori', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(727, 'tr', 'story.notifications', 'Bildirimler', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(728, 'tr', 'story.no_notifications', 'Henüz bildirim yok', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(729, 'tr', 'story.story', 'Story', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(730, 'tr', 'story.match', 'Eşleş', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(731, 'tr', 'story.messages', 'Mesajlar', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(732, 'tr', 'story.calls', 'Aramalar', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(733, 'tr', 'story.market', 'Market', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(734, 'tr', 'story.loads_failed', 'Storyler yüklenemedi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(735, 'tr', 'story.user', 'Kullanıcı', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(736, 'tr', 'my_stories.title', 'Storylerim', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(737, 'tr', 'my_stories.new_story', 'Yeni Story', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(738, 'tr', 'my_stories.upload', 'Story Yükle', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(739, 'tr', 'my_stories.delete', 'Story Sil', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(740, 'tr', 'my_stories.delete_confirm', 'Bu story\'yi silmek istediğinize emin misiniz?', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(741, 'tr', 'my_stories.deleted', 'Story silindi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(742, 'tr', 'my_stories.delete_failed', 'Story silinemedi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(743, 'tr', 'my_stories.no_stories', 'Henüz story yüklemediniz', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(744, 'tr', 'my_stories.status_approved', 'Onaylandı', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(745, 'tr', 'my_stories.status_rejected', 'Reddedildi', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(746, 'tr', 'my_stories.status_pending', 'Onay Bekliyor', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(747, 'tr', 'my_stories.your_stories', 'Storyleriniz', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(748, 'tr', 'my_stories.approved_info', 'Onaylanan storyler 24 saat boyunca görüntülenebilir.', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(749, 'tr', 'my_stories.count', '{{count}} Story', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(750, 'tr', 'my_stories.video', 'Video', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(751, 'tr', 'my_stories.photo', 'Foto', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(752, 'tr', 'my_stories.expired', 'Süresi doldu', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(753, 'tr', 'my_stories.expires_at', 'Bitiş: {{date}}', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(754, 'tr', 'nav.story', 'Story', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(755, 'tr', 'nav.match', 'Eşleş', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(756, 'tr', 'nav.messages', 'Mesajlar', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(757, 'tr', 'nav.calls', 'Aramalar', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(758, 'tr', 'nav.market', 'Market', '2026-01-23 09:46:46', '2026-01-23 09:46:46'),
(759, 'en', 'market.diamond', 'Diamond', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(760, 'en', 'market.diamonds_added', '+{{count}} Diamonds added!', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(761, 'en', 'market.purchase_failed', 'Purchase failed', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(763, 'en', 'calls.title', 'Call History', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(764, 'en', 'calls.all', 'All', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(765, 'en', 'calls.video', 'Video', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(766, 'en', 'calls.total_calls', 'Total Calls', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(767, 'en', 'calls.total_duration', 'Total Duration', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(768, 'en', 'calls.credits_spent', 'Credits Spent', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(769, 'en', 'calls.start_calling', 'Start calling someone!', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(770, 'en', 'calls.call_again', 'Call Again', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(771, 'en', 'time.minutes_ago_tr', '{{count}} min ago', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(772, 'en', 'time.hours_ago_tr', '{{count}} hours ago', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(773, 'en', 'time.yesterday_with_time', 'Yesterday {{time}}', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(774, 'en', 'time.days_ago', '{{count}} days ago', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(780, 'en', 'match.my_matches', 'My Matches', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(781, 'en', 'match.likes_me', 'Likes Me', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(782, 'en', 'match.remove_match', 'Unmatch', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(783, 'en', 'match.remove_confirm', 'Are you sure you want to unmatch with {{nickname}}?', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(784, 'en', 'match.removed', 'Unmatched', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(785, 'en', 'match.no_matches', 'No matches yet', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(786, 'en', 'match.start_discovering', 'Go to Discover and start liking!', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(787, 'en', 'match.discover', 'Discover', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(788, 'en', 'match.matched_at', 'Matched: {{date}}', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(789, 'en', 'match.message', 'Message', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(790, 'en', 'match.remove', 'Remove', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(791, 'en', 'match.loads_failed', 'Failed to load matches', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(792, 'en', 'common.retry', 'Retry', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(793, 'en', 'common.error', 'An error occurred', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(796, 'en', 'story.add', 'Add Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(797, 'en', 'story.new_members', 'New Members', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(798, 'en', 'story.nearby', 'Nearby', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(799, 'en', 'story.search', 'Search', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(800, 'en', 'story.earn_credits', 'Earn', '2026-01-23 09:46:56', '2026-01-23 12:54:25'),
(801, 'en', 'story.online', 'Online', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(802, 'en', 'story.favorite', 'Favorite', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(803, 'en', 'story.notifications', 'Notifications', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(804, 'en', 'story.no_notifications', 'No notifications yet', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(805, 'en', 'story.story', 'Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(806, 'en', 'story.match', 'Match', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(807, 'en', 'story.messages', 'Messages', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(808, 'en', 'story.calls', 'Calls', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(809, 'en', 'story.market', 'Market', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(810, 'en', 'story.loads_failed', 'Failed to load stories', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(811, 'en', 'story.user', 'User', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(812, 'en', 'my_stories.title', 'My Stories', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(813, 'en', 'my_stories.new_story', 'New Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(814, 'en', 'my_stories.upload', 'Upload Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(815, 'en', 'my_stories.delete', 'Delete Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(816, 'en', 'my_stories.delete_confirm', 'Are you sure you want to delete this story?', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(817, 'en', 'my_stories.deleted', 'Story deleted', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(818, 'en', 'my_stories.delete_failed', 'Failed to delete story', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(819, 'en', 'my_stories.no_stories', 'You haven\'t uploaded any stories yet', '2026-01-23 09:46:56', '2026-01-23 12:16:30'),
(820, 'en', 'my_stories.status_approved', 'Approved', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(821, 'en', 'my_stories.status_rejected', 'Rejected', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(822, 'en', 'my_stories.status_pending', 'Pending Approval', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(823, 'en', 'my_stories.your_stories', 'Your Stories', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(824, 'en', 'my_stories.approved_info', 'Approved stories are visible for 24 hours.', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(825, 'en', 'my_stories.count', '{{count}} Stories', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(826, 'en', 'my_stories.video', 'Video', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(827, 'en', 'my_stories.photo', 'Photo', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(828, 'en', 'my_stories.expired', 'Expired', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(829, 'en', 'my_stories.expires_at', 'Expires: {{date}}', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(830, 'en', 'nav.story', 'Story', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(831, 'en', 'nav.match', 'Match', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(832, 'en', 'nav.messages', 'Messages', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(833, 'en', 'nav.calls', 'Calls', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(834, 'en', 'nav.market', 'Market', '2026-01-23 09:46:56', '2026-01-23 09:46:56'),
(839, 'en', 'calls.duration_hours_min', '{{hour}}h {{min}}m', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(840, 'en', 'calls.duration_min', '{{min}} minutes', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(913, 'en', 'profile.no_photos', 'No photos yet', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(914, 'en', 'profile.online', 'Online', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(915, 'en', 'profile.send_message', 'Send Message', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(916, 'en', 'profile.video', 'Video', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(917, 'en', 'profile.audio', 'Audio', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(925, 'en', 'edit_profile.camera_permission_required', 'Camera permission required', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(926, 'en', 'edit_profile.gallery_permission_required', 'Gallery permission required', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(927, 'en', 'edit_profile.photo_uploaded_pending', 'Photo uploaded. Waiting for admin approval.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(928, 'en', 'edit_profile.photo_upload_failed', 'Photo upload failed: {{error}}', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(930, 'en', 'story.upload_title', 'Upload Story', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(931, 'en', 'story.upload_cost_warning', 'You will spend {{cost}} credits to upload a story.\n\nStory will be live for 24 hours after admin approval.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(932, 'en', 'story.upload_button', 'Upload ({{cost}})', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(933, 'en', 'story.upload_success', 'Story uploaded! Will be published after admin approval.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(934, 'en', 'story.upload_error', 'Failed to upload story', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(935, 'en', 'story.camera_not_supported_web', 'Camera not supported on web. Use gallery.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(936, 'en', 'story.video_not_supported_web', 'Video recording not supported on web. Use gallery.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(937, 'en', 'story.select_media_error', 'Please select a photo or video', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(938, 'en', 'story.insufficient_credits_message', '{{cost}} credits required to upload a story.\n\nVisit store to buy credits.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(939, 'en', 'story.story_cost', 'Story cost: {{cost}} credits', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(940, 'en', 'story.current_credits', 'Your credits: {{credits}}', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(941, 'en', 'story.caption_label', 'Caption (optional)', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(942, 'en', 'story.caption_hint', 'Write a caption for your story...', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(943, 'en', 'story.approval_warning', 'Story stays live for 24 hours after admin approval.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(944, 'en', 'story.select_media_hint', 'Select photo or video', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(945, 'en', 'story.video_selected', 'Video selected', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(946, 'en', 'story.video', 'Video', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(947, 'en', 'story.record', 'Record', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(948, 'en', 'photo.delete_title', 'Delete Photo', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(949, 'en', 'photo.delete_confirm', 'Are you sure you want to delete this photo?', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(950, 'en', 'photo.delete_success', 'Photo deleted', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(951, 'en', 'photo.delete_error', 'Failed to delete photo', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(952, 'en', 'photo.add_photo', 'Add Photo', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(953, 'en', 'photo.first_photo_free', 'Your first photo is free!', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(954, 'en', 'photo.photo_cost_info', 'First photo is free, credits required for others.', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(955, 'en', 'photo.primary', 'Main', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(956, 'en', 'photo.make_primary', 'Make Primary', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(957, 'en', 'profile.profile_photos', 'Profile Photos', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(958, 'en', 'photo.photo_count', 'Photos', '2026-01-23 12:16:30', '2026-01-23 12:16:30'),
(964, 'tr', 'calls.duration_hours_min', '{{hour}}s {{min}}dk', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(965, 'tr', 'calls.duration_min', '{{min}} dakika', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1038, 'tr', 'profile.no_photos', 'Henüz fotoğraf yok', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1039, 'tr', 'profile.online', 'Online', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1040, 'tr', 'profile.send_message', 'Mesaj Gönder', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1041, 'tr', 'profile.video', 'Video', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1042, 'tr', 'profile.audio', 'Sesli', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1050, 'tr', 'edit_profile.camera_permission_required', 'Kamera izni gerekli', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1051, 'tr', 'edit_profile.gallery_permission_required', 'Galeri izni gerekli', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1052, 'tr', 'edit_profile.photo_uploaded_pending', 'Fotoğraf yüklendi. Admin onayı bekleniyor.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1053, 'tr', 'edit_profile.photo_upload_failed', 'Fotoğraf yüklenemedi: {{error}}', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1055, 'tr', 'story.upload_title', 'Story Yükle', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1056, 'tr', 'story.upload_cost_warning', 'Story yüklemek için {{cost}} kredi harcayacaksınız.\n\nStory admin onayından sonra 24 saat yayında kalacak.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1057, 'tr', 'story.upload_button', 'Yükle ({{cost}})', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1058, 'tr', 'story.upload_success', 'Story yüklendi! Admin onayından sonra yayınlanacak.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1059, 'tr', 'story.upload_error', 'Story yüklenemedi', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1060, 'tr', 'story.camera_not_supported_web', 'Web\'de kamera desteklenmiyor. Galeri kullanın.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1061, 'tr', 'story.video_not_supported_web', 'Web\'de video kayıt desteklenmiyor. Galeri kullanın.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1062, 'tr', 'story.select_media_error', 'Lütfen bir fotoğraf veya video seçin', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1063, 'tr', 'story.insufficient_credits_message', 'Story yüklemek için {{cost}} kredi gerekli.\n\nKredi satın almak için mağazayı ziyaret edin.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1064, 'tr', 'story.story_cost', 'Story maliyeti: {{cost}} kredi', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1065, 'tr', 'story.current_credits', 'Mevcut krediniz: {{credits}}', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1066, 'tr', 'story.caption_label', 'Açıklama (opsiyonel)', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1067, 'tr', 'story.caption_hint', 'Story için bir açıklama yazın...', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1068, 'tr', 'story.approval_warning', 'Story admin onayından sonra 24 saat yayında kalır.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1069, 'tr', 'story.select_media_hint', 'Fotoğraf veya video seçin', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1070, 'tr', 'story.video_selected', 'Video seçildi', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1071, 'tr', 'story.video', 'Video', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1072, 'tr', 'story.record', 'Kaydet', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1073, 'tr', 'photo.delete_title', 'Fotoğrafı Sil', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1074, 'tr', 'photo.delete_confirm', 'Bu fotoğrafı silmek istediğinize emin misiniz?', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1075, 'tr', 'photo.delete_success', 'Fotoğraf silindi', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1076, 'tr', 'photo.delete_error', 'Fotoğraf silinemedi', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1077, 'tr', 'photo.add_photo', 'Fotoğraf Ekle', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1078, 'tr', 'photo.first_photo_free', 'İlk fotoğrafınız ücretsiz!', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1079, 'tr', 'photo.photo_cost_info', 'İlk fotoğraf ücretsiz, diğerleri için kredi gerekir.', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1080, 'tr', 'photo.primary', 'Ana', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1081, 'tr', 'photo.make_primary', 'Ana Fotoğraf Yap', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1082, 'tr', 'profile.profile_photos', 'Profil Fotoğrafları', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1083, 'tr', 'photo.photo_count', 'Fotoğraf', '2026-01-23 12:16:42', '2026-01-23 12:16:42'),
(1085, 'tr', 'boost.title', 'Profilimi Öne Çıkar', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1086, 'tr', 'boost.desc', '5 dakika boyunca profiliniz öne çıkarılacak!', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1087, 'tr', 'boost.benefits_title', 'Bu özellik sayesinde:', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1088, 'tr', 'boost.feature_1', 'Daha fazla profil görüntülenmesi', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1089, 'tr', 'boost.feature_2', 'Daha fazla mesaj alma şansı', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1090, 'tr', 'boost.feature_3', 'Arama sonuçlarında üst sıralarda yer alma', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1091, 'tr', 'boost.cost', 'Bu işlem {{cost}} kredi karşılığında yapılacaktır.', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1092, 'tr', 'boost.button', 'Profilimi Öne Çıkar', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1093, 'tr', 'boost.success', 'Profiliniz başarıyla öne çıkarıldı!', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1094, 'tr', 'boost.error', 'Profil öne çıkarılamadı', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1095, 'en', 'boost.title', 'Boost Profile', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1096, 'en', 'boost.desc', 'Your profile will be boosted for 5 minutes!', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1097, 'en', 'boost.benefits_title', 'Benefits of this feature:', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1098, 'en', 'boost.feature_1', 'More profile views', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1099, 'en', 'boost.feature_2', 'Higher chance of getting messages', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1100, 'en', 'boost.feature_3', 'Top placement in search results', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1101, 'en', 'boost.cost', 'This will cost {{cost}} credits.', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1102, 'en', 'boost.button', 'Boost Profile', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1103, 'en', 'boost.success', 'Profile boosted successfully!', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1104, 'en', 'boost.error', 'Failed to boost profile', '2026-01-23 12:40:42', '2026-01-23 12:40:42'),
(1144, 'tr', 'home.search', 'Ara', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1153, 'en', 'home.search', 'Search', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1162, 'tr', 'filter.location', 'Konum', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1163, 'tr', 'filter.select_location', 'Konum seçin', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1174, 'en', 'filter.location', 'Location', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1175, 'en', 'filter.select_location', 'Select location', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1186, 'tr', 'common.my_credits', 'Kredilerim', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1187, 'tr', 'common.market', 'Market', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1188, 'tr', 'common.earn', 'Kazan', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1189, 'tr', 'profile.credits', 'Kredi', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1190, 'tr', 'profile.favorites', 'Favori', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1191, 'tr', 'profile.matches', 'Eşleşme', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1192, 'tr', 'profile.biography', 'Biyografi', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1193, 'tr', 'profile.no_biography', 'Henüz biyografi eklenmemiş.', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1194, 'tr', 'profile.edit_profile', 'Profili Düzenle', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1195, 'tr', 'profile.highlight_profile', 'Profilimi Öne Çıkar', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1196, 'tr', 'profile.highlight_desc', 'Daha fazla görünürlük kazan', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1197, 'tr', 'profile.story_exists', 'Hikaye eklendi', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1198, 'tr', 'profile.not_added_yet', 'Henüz eklenmedi', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1199, 'tr', 'profile.buy_credits', 'Kredi Satın Al', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1200, 'tr', 'profile.my_favorites', 'Favorilerim', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1201, 'tr', 'profile.my_photos', 'Fotoğraflarım', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1202, 'tr', 'profile.manage_photos', 'Fotoğraflarını yönet', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1203, 'tr', 'profile.my_stories', 'Storylerim', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1204, 'tr', 'profile.delete_account', 'Hesabı Sil', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1205, 'tr', 'profile.delete_confirm', 'Hesabınızı silmek istediğinize emin misiniz?', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1206, 'tr', 'profile.delete_warning', 'Bu işlem geri alınamaz ve tüm verileriniz silinir.', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1207, 'tr', 'profile.delete_my_account', 'Hesabımı Sil', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1208, 'tr', 'profile.account_deleted', 'Hesabınız silindi', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1209, 'tr', 'auth.not_logged_in', 'Giriş yapılmadı', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1210, 'tr', 'common.error_occurred', 'Hata oluştu: {{error}}', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1211, 'tr', 'profile.highlight_button', 'Öne Çıkar (50 Kredi)', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1212, 'tr', 'support.title', 'Canlı Destek', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1213, 'tr', 'support.subtitle', 'Size yardımcı olmaktan mutluluk duyarız', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1214, 'tr', 'support.connection_error', 'Canlı destek bağlantısı kurulamadı', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1222, 'en', 'common.my_credits', 'My Credits', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1223, 'en', 'common.market', 'Market', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1224, 'en', 'common.earn', 'Earn', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1225, 'en', 'profile.credits', 'Credits', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1226, 'en', 'profile.favorites', 'Favorites', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1227, 'en', 'profile.matches', 'Matches', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1228, 'en', 'profile.biography', 'Biography', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1229, 'en', 'profile.no_biography', 'No biography added yet.', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1230, 'en', 'profile.edit_profile', 'Edit Profile', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1231, 'en', 'profile.highlight_profile', 'Boost Profile', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1232, 'en', 'profile.highlight_desc', 'Get more visibility', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1233, 'en', 'profile.story_exists', 'Story added', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1234, 'en', 'profile.not_added_yet', 'Not added yet', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1235, 'en', 'profile.buy_credits', 'Buy Credits', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1236, 'en', 'profile.my_favorites', 'My Favorites', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1237, 'en', 'profile.my_photos', 'My Photos', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1238, 'en', 'profile.manage_photos', 'Manage your photos', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1239, 'en', 'profile.my_stories', 'My Stories', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1240, 'en', 'profile.delete_account', 'Delete Account', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1241, 'en', 'profile.delete_confirm', 'Are you sure you want to delete your account?', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1242, 'en', 'profile.delete_warning', 'This action cannot be undone and all your data will be deleted.', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1243, 'en', 'profile.delete_my_account', 'Delete My Account', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1244, 'en', 'profile.account_deleted', 'Your account has been deleted', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1245, 'en', 'auth.not_logged_in', 'Not logged in', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1246, 'en', 'common.error_occurred', 'Error occurred: {{error}}', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1247, 'en', 'profile.highlight_button', 'Boost (50 Credits)', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1248, 'en', 'support.title', 'Live Support', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1249, 'en', 'support.subtitle', 'Happy to help you', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1250, 'en', 'support.connection_error', 'Could not connect to live support', '2026-01-23 12:46:21', '2026-01-23 12:46:21'),
(1258, 'tr', 'chat.unlock_media', 'Medyayı Aç', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1259, 'tr', 'chat.unlock_confirm', 'Bu medyayı açmak için {price} kredi gerekiyor. Onaylıyor musunuz?', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1260, 'tr', 'chat.unlock_now', 'Şimdi Aç', '2026-01-24 09:31:39', '2026-01-24 09:31:39');
INSERT INTO `translations` (`id`, `language_code`, `translation_key`, `translation_value`, `created_at`, `updated_at`) VALUES
(1261, 'tr', 'chat.media_unlocked', 'Kilidi başarıyla açtınız!', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1262, 'tr', 'chat.unlock_failed', 'Kilit açma işlemi başarısız', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1263, 'tr', 'chat.locked_photo', 'Kilitli Fotoğraf', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1264, 'tr', 'chat.locked_video', 'Kilitli Video', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1265, 'tr', 'chat.locked_audio', 'Kilitli Ses Mesajı', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1266, 'en', 'chat.unlock_media', 'Unlock Media', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1267, 'en', 'chat.unlock_confirm', 'Unlock this media for {price} credits. Do you confirm?', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1268, 'en', 'chat.unlock_now', 'Unlock Now', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1269, 'en', 'chat.media_unlocked', 'Media unlocked successfully!', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1270, 'en', 'chat.unlock_failed', 'Failed to unlock media', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1271, 'en', 'chat.locked_photo', 'Locked Photo', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1272, 'en', 'chat.locked_video', 'Locked Video', '2026-01-24 09:31:39', '2026-01-24 09:31:39'),
(1273, 'en', 'chat.locked_audio', 'Locked Audio Message', '2026-01-24 09:31:39', '2026-01-24 09:31:39');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `unlocked_messages`
--

CREATE TABLE `unlocked_messages` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `message_id` int(10) UNSIGNED NOT NULL,
  `price_paid` int(10) UNSIGNED NOT NULL,
  `unlocked_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `unlocked_messages`
--

INSERT INTO `unlocked_messages` (`id`, `user_id`, `message_id`, `price_paid`, `unlocked_at`) VALUES
(1, 14, 1212, 5, '2026-01-24 09:24:51');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `type` enum('customer','bot','admin','superadmin') NOT NULL DEFAULT 'customer',
  `language_code` varchar(5) DEFAULT 'tr',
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

INSERT INTO `users` (`id`, `type`, `language_code`, `email`, `password_hash`, `google_id`, `apple_id`, `gender`, `nickname`, `country_id`, `city_id`, `district_id`, `credits`, `is_online`, `is_verified`, `is_banned`, `ban_reason`, `last_online_at`, `email_verified_at`, `email_verification_token`, `email_verification_expires_at`, `password_reset_token`, `password_reset_expires_at`, `created_at`, `updated_at`, `deleted_at`, `auth_provider`, `district`, `admin_created_by`, `admin_can_withdraw`, `age`) VALUES
(1, 'superadmin', 'tr', 'superadmin@site.com', '$2y$10$TqMKcp0AkYTJ2uotHxK1jOIoZZ6Vcb.kapWWyaunI6HfDpmxgoXnS', NULL, NULL, 'male', 'SuperAdmin', NULL, NULL, NULL, 1123, 0, 0, 0, NULL, '2026-01-24 16:36:05', NULL, NULL, NULL, NULL, NULL, '2025-12-21 12:44:47', '2026-01-24 16:36:05', NULL, 'email', NULL, NULL, 1, 19),
(2, 'admin', 'tr', 'admin@site.com', '$2y$10$TqMKcp0AkYTJ2uotHxK1jOIoZZ6Vcb.kapWWyaunI6HfDpmxgoXnS', NULL, NULL, 'male', 'Admin1', NULL, NULL, NULL, 3251, 1, 0, 0, NULL, '2026-01-23 22:06:17', NULL, NULL, NULL, NULL, NULL, '2025-12-21 12:44:47', '2026-01-23 22:06:17', NULL, 'email', NULL, NULL, 1, 19),
(3, 'bot', 'tr', 'bot_1766327547_8815@datingtp.bot', NULL, NULL, NULL, 'female', 'testbot', 1, 1, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-21 14:32:27', '2025-12-22 09:54:23', NULL, 'email', 'fghfghf', NULL, 1, 19),
(5, 'bot', 'tr', 'bot_1766330444_5306@datingtp.bot', NULL, NULL, NULL, 'female', 'Elena', 1, 2, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2025-12-21 15:20:44', '2026-01-16 11:47:25', NULL, 'email', 'asdasds', NULL, 1, 25),
(7, 'customer', 'en', 'kuzeykalkan35@gmail.com', '$2y$12$F3xvFlvHwCNvsMj/Cd2MLO1vq6Z1pvAlecZoe/Dw57ze5KWoGH1Na', NULL, NULL, 'male', 'KuzeyTest', 1, 75, NULL, 488, 1, 0, 0, NULL, '2026-01-24 11:03:57', NULL, 'eff9518593be1f6082e6af4a1ae775a8ef089c1ddfd79346ddf138b093653a27', '2026-01-06 14:10:38', NULL, NULL, '2026-01-05 14:10:38', '2026-01-24 11:03:57', NULL, 'email', NULL, NULL, 1, 19),
(8, 'bot', 'tr', 'bot_1768564489_2207@datingtp.bot', NULL, NULL, NULL, 'female', 'Fatma', 1, 1, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-16 11:54:49', '2026-01-16 11:54:49', NULL, 'email', 'fghfghf', NULL, 1, 25),
(9, 'bot', 'tr', 'bot_1768564587_6777@datingtp.bot', NULL, NULL, NULL, 'female', 'Ayşe', 1, 1, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-16 11:56:27', '2026-01-16 11:56:27', NULL, 'email', 'Test', NULL, 1, 25),
(10, 'customer', 'tr', 'kuzeytest3@gmail.com', '$2y$12$69.dB/8EazlY4F021f8J..9Sm9yakTAfhLnZxTdHw8oINMl7NvfFC', NULL, NULL, 'male', 'kuzeytest3', 1, 1, NULL, 20, 0, 0, 0, NULL, '2026-01-16 13:39:59', NULL, '87fa5b12902dfa9477773be89de9b94fa774d27879ea695657f5d102dc0e7783', '2026-01-17 12:21:42', NULL, NULL, '2026-01-16 12:21:42', '2026-01-22 14:30:14', NULL, 'email', NULL, NULL, 1, 19),
(12, 'customer', 'tr', 'kuzeyazilim@gmail.com', '$2y$12$MQMEvYD7/sHiQBTtvyzPOeIq./ASaHVU.k62mdr0kllXPf8XtWoTy', NULL, NULL, 'male', 'kuzeyazilim', 1, 9, NULL, 400, 1, 0, 0, NULL, '2026-01-21 07:34:07', NULL, '426d4aa635206b9bf2319e69f38572b3eb56896b30dd003769c8c5dee352a80a', '2026-01-22 02:07:30', NULL, NULL, '2026-01-21 02:07:30', '2026-01-22 14:30:18', NULL, 'email', NULL, NULL, 1, 19),
(13, 'bot', 'tr', 'bot_1769202880_9546@datingtp.bot', NULL, NULL, NULL, 'female', 'mersi', 1, 9, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-23 21:14:40', '2026-01-23 21:14:40', NULL, 'email', 'yok', NULL, 1, 25),
(14, 'customer', 'tr', 'kuzeytest1@gmail.com', '$2y$12$cPjBlLDQKcdaz3gOC6a8AesqDiqgrpmDZwXLF8JvwrkGSeX6zTRdO', NULL, NULL, 'male', 'kuzeytest1', 1, 7, NULL, 1494, 0, 0, 0, NULL, '2026-01-24 10:39:41', NULL, 'ff708f40e78ce0a44febf8ee433b95501926975bc49829ef6031591be757b09d', '2026-01-25 05:07:15', NULL, NULL, '2026-01-24 05:07:15', '2026-01-24 10:39:41', NULL, 'email', NULL, NULL, 1, NULL),
(15, 'bot', 'tr', 'bot_1769272813_3776@datingtp.bot', NULL, NULL, NULL, 'female', 'test', 1, 1, NULL, 0, 1, 0, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-24 16:40:13', '2026-01-24 16:40:13', NULL, 'email', 'test', NULL, 1, 25);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_blocks`
--

CREATE TABLE `user_blocks` (
  `id` int(11) NOT NULL,
  `blocker_id` int(11) NOT NULL,
  `blocked_id` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_blocks`
--

INSERT INTO `user_blocks` (`id`, `blocker_id`, `blocked_id`, `created_at`) VALUES
(1, 2, 8, '2026-01-23 21:48:30'),
(2, 2, 5, '2026-01-23 21:49:15');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_devices`
--

CREATE TABLE `user_devices` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `fcm_token` varchar(255) NOT NULL,
  `device_type` enum('android','ios') NOT NULL,
  `device_model` varchar(100) DEFAULT NULL,
  `app_version` varchar(20) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_devices`
--

INSERT INTO `user_devices` (`id`, `user_id`, `fcm_token`, `device_type`, `device_model`, `app_version`, `is_active`, `created_at`, `updated_at`) VALUES
(4, 7, 'cr_pAoA_RBmz_ovGczs-y2:APA91bHpDtMWZMr_4sjSq4CsZ5nDA1mLvA5ncagbrejh3ruQIyLb7kFUEehXYRXWL-6YDW3QAVLtWkCrCyj4Er77EYvGEEqHqQw69KFsntvO2NA0X9wHGyM', 'android', 'android', '1.0.0', 0, '2026-01-23 04:53:30', '2026-01-23 05:15:02'),
(5, 7, 'dm4yybLfTXWi3keOc1zjjE:APA91bEhXiVQ41UmdwbAjg9VlCeUodp1Fi_X9454Ue4cjvGdgY9ghG7udteZ1aBSg2EtW0fl7kFxO8XhqCyvl5RIjBMVfCzZz37PfmXHL49ldL-VkTx3-ZE', 'android', 'android', '1.0.0', 0, '2026-01-23 05:20:09', '2026-01-23 05:54:04'),
(6, 7, 'ct39pf9_S0OklAebxWek13:APA91bFe56psl1HRvULERthMqtJ3htGTg85-doxMmwAXexH8odNjX92eSqjy2E8x7aOUf6wXLA_7joYZIEpCVU3yqId6A3idu0AJm5_bmKepANDQkRgHlEM', 'android', 'android', '1.0.0', 0, '2026-01-23 05:56:35', '2026-01-23 06:10:02'),
(7, 7, 'c9RB-DnyRkqpHYKYSZOp4e:APA91bHCpaDyOikRne1-V4Z3GFnSkmo76j4BhZhJAWyyxsCGMyOjL8OQ4Ed1rWDkJx41TRbxtwaOjazRLH26BZTdAuynzXvq9WmENNKx9Q3_epAdJ7nfGfg', 'android', 'android', '1.0.0', 0, '2026-01-23 06:22:04', '2026-01-23 08:40:02'),
(8, 7, 'd8qhZlz9TUicOLbNpQUkF3:APA91bEWZbvjVg3nWMzjVlgnA3BFj9DznguGUlwpYitsFiAAcPIRMlVzPGTgNXR1mmszkFUul7GZx3syT0LpgQdEstId3GZRQvVr7_9lY1I_NNk_kGXN-Ws', 'android', 'android', '1.0.0', 0, '2026-01-23 08:39:24', '2026-01-23 10:30:02'),
(9, 7, 'cUt7pYT-QCeSxoh69dPQ1i:APA91bEVULOtAoSsSpMzXz-sPZWL8W5rvQLVMDiLhdh9-U2FD6eUec7jdO04RwdDdtZ0OVIeBBSn2M-rync8zLQjKzeF6KFmLG-9-xyjGhEK_70FTeOUvjw', 'android', 'android', '1.0.0', 0, '2026-01-23 10:33:33', '2026-01-23 13:45:02'),
(10, 7, 'fdq0a4gNRS6Iajd4W9ls31:APA91bHueb_AxtLHhV5OXuIu7myW4M42yUJdsOCx9s4ldfnOo9M9ZErU9t_maBrDIvdqZM4ePo5qx52XASXjqUYO0NVqc1z8b5Nkq5MdqspLQUmUHbRSoCk', 'android', 'android', '1.0.0', 1, '2026-01-23 13:50:25', '2026-01-24 11:01:15'),
(11, 2, 'djRAHuDyTRyCfWYrsQ2mDU:APA91bFQr8YBK0QxOnl2Wgp165zng3QWrApqWIPwpAD1p7sdwlHjhtHSoesezehY4ogKcYeb5YedJ3AbZZ5nriNICMz3xpNWVa4XAC6zZ45kWtQNONHtv6A', 'android', 'android', '1.0.0', 1, '2026-01-23 20:21:15', '2026-01-23 21:05:52');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_highlights`
--

CREATE TABLE `user_highlights` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `credits_spent` int(11) NOT NULL DEFAULT 50,
  `expires_at` datetime NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Tablo döküm verisi `user_highlights`
--

INSERT INTO `user_highlights` (`id`, `user_id`, `credits_spent`, `expires_at`, `created_at`) VALUES
(1, 7, 50, '2026-01-14 22:44:12', '2026-01-14 22:39:12'),
(2, 7, 50, '2026-01-14 22:49:22', '2026-01-14 22:44:22'),
(3, 7, 50, '2026-01-15 16:04:45', '2026-01-15 15:59:45'),
(4, 7, 50, '2026-01-15 16:12:09', '2026-01-15 16:07:09'),
(5, 7, 50, '2026-01-15 16:17:35', '2026-01-15 16:12:35'),
(6, 7, 50, '2026-01-15 16:25:31', '2026-01-15 16:20:31'),
(7, 2, 50, '2026-01-24 00:01:19', '2026-01-23 23:56:19');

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
  `is_approved` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Superadmin onayı (0=bekliyor, 1=onaylandı)',
  `approved_by` int(10) UNSIGNED DEFAULT NULL COMMENT 'Onaylayan admin user_id',
  `approved_at` timestamp NULL DEFAULT NULL COMMENT 'Onaylanma tarihi',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_media`
--

INSERT INTO `user_media` (`id`, `user_id`, `type`, `file_path`, `file_name`, `file_size`, `mime_type`, `is_profile_photo`, `sort_order`, `is_active`, `is_approved`, `approved_by`, `approved_at`, `created_at`) VALUES
(4, 7, 'photo', 'profiles/7/69644175816582.73296678_1768178037.jpg', '69644175816582.73296678_1768178037.jpg', 32463, 'image/jpeg', 1, 1, 1, 1, NULL, NULL, '2026-01-12 00:33:57'),
(5, 7, 'photo', 'profiles/7/696441ba6e8cf1.58970439_1768178106.jpg', '696441ba6e8cf1.58970439_1768178106.jpg', 46443, 'image/jpeg', 0, 2, 1, 1, 1, '2026-01-15 12:29:22', '2026-01-12 00:35:06'),
(6, 7, 'photo', 'profiles/7/6968dfdd989bb4.28654148_1768480733.jpg', '6968dfdd989bb4.28654148_1768480733.jpg', 54993, 'image/jpeg', 0, 3, 1, 1, 1, '2026-01-15 12:51:40', '2026-01-15 12:38:53'),
(7, 7, 'photo', 'profiles/7/6968e1c81d6a80.38491800_1768481224.jpg', '6968e1c81d6a80.38491800_1768481224.jpg', 54993, 'image/jpeg', 0, 4, 1, 1, 1, '2026-01-15 12:51:38', '2026-01-15 12:47:04'),
(9, 3, 'photo', 'bots/3/photo_1768563979.png', 'photo_1768563979.png', 0, NULL, 1, 0, 1, 1, 1, '2026-01-16 11:55:37', '2026-01-16 11:46:19'),
(10, 5, 'photo', 'bots/5/photo_1768564253.png', 'photo_1768564253.png', 0, NULL, 1, 0, 1, 1, 1, '2026-01-16 11:55:38', '2026-01-16 11:50:53'),
(11, 8, 'photo', 'bots/8/photo_1768564533.png', 'photo_1768564533.png', 0, NULL, 1, 0, 1, 1, 1, '2026-01-16 11:55:36', '2026-01-16 11:55:33'),
(13, 9, 'photo', 'bots/9/photo_1768566209.png', 'photo_1768566209.png', 0, NULL, 1, 0, 1, 1, 1, '2026-01-16 13:36:03', '2026-01-16 12:23:29'),
(14, 9, 'photo', 'bots/9/photo_1768566244.png', 'photo_1768566244.png', 0, NULL, 1, 0, 1, 1, 1, '2026-01-16 13:36:02', '2026-01-16 12:24:04'),
(15, 2, 'photo', 'profiles/2/6973d8df689c79.24526128_1769199839.jpg', '6973d8df689c79.24526128_1769199839.jpg', 195144, 'image/jpeg', 0, 1, 1, 1, NULL, NULL, '2026-01-23 20:23:59'),
(17, 2, 'photo', 'profiles/2/6973d921b36ee8.54093859_1769199905.jpg', '6973d921b36ee8.54093859_1769199905.jpg', 83858, 'image/jpeg', 0, 2, 1, 1, 1, '2026-01-23 20:25:10', '2026-01-23 20:25:05'),
(18, 2, 'photo', 'profiles/2/6973d9514f3116.67260206_1769199953.jpg', '6973d9514f3116.67260206_1769199953.jpg', 83858, 'image/jpeg', 0, 3, 1, 1, 1, '2026-01-23 20:25:59', '2026-01-23 20:25:53'),
(19, 2, 'photo', 'profiles/2/6973da4437aa84.44048636_1769200196.jpg', '6973da4437aa84.44048636_1769200196.jpg', 90748, 'image/jpeg', 1, 4, 1, 1, 1, '2026-01-23 20:30:04', '2026-01-23 20:29:56'),
(20, 2, 'photo', 'profiles/2/6973e0bbb587b0.80637838_1769201851.jpg', '6973e0bbb587b0.80637838_1769201851.jpg', 121537, 'image/jpeg', 0, 5, 1, 1, 1, '2026-01-23 21:23:01', '2026-01-23 20:57:31'),
(21, 13, 'photo', 'bots/13/photo_1769203438.jpg', 'photo_1769203438.jpg', 0, NULL, 1, 0, 1, 1, 1, '2026-01-23 21:42:16', '2026-01-23 21:23:58');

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

--
-- Tablo döküm verisi `user_media_views`
--

INSERT INTO `user_media_views` (`id`, `user_id`, `bot_id`, `media_id`, `view_type`, `created_at`) VALUES
(1, 6, 3, 9, 'video', '2025-12-29 00:43:59'),
(2, 6, 3, 8, 'audio', '2025-12-29 00:44:35'),
(3, 6, 3, 8, 'audio', '2025-12-29 00:44:36'),
(4, 6, 3, 9, 'video', '2025-12-29 00:44:54'),
(5, 6, 3, 9, 'video', '2025-12-29 00:44:55'),
(6, 7, 3, 9, 'video', '2026-01-14 22:34:31'),
(7, 7, 3, 9, 'video', '2026-01-14 22:34:32'),
(8, 7, 3, 9, 'video', '2026-01-14 22:34:49'),
(9, 7, 3, 9, 'video', '2026-01-14 22:34:50'),
(10, 7, 3, 9, 'video', '2026-01-15 17:10:03'),
(11, 7, 3, 9, 'video', '2026-01-15 17:10:04'),
(12, 11, 9, 24, 'video', '2026-01-16 15:47:24'),
(13, 7, 8, 19, 'audio', '2026-01-18 02:27:35'),
(14, 7, 8, 19, 'audio', '2026-01-18 02:27:35'),
(15, 7, 8, 18, 'video', '2026-01-18 02:27:46'),
(16, 7, 8, 18, 'video', '2026-01-18 02:27:47'),
(17, 7, 9, 25, 'audio', '2026-01-18 05:43:54'),
(18, 7, 9, 25, 'audio', '2026-01-18 05:43:54'),
(19, 11, 9, 24, 'video', '2026-01-19 19:51:26'),
(20, 11, 9, 24, 'video', '2026-01-19 19:51:27'),
(21, 11, 9, 24, 'video', '2026-01-19 19:52:02'),
(22, 11, 9, 24, 'video', '2026-01-19 19:52:03'),
(23, 11, 9, 24, 'video', '2026-01-19 19:52:24'),
(24, 11, 9, 24, 'video', '2026-01-19 19:52:24'),
(25, 11, 8, 18, 'video', '2026-01-19 19:53:16'),
(26, 11, 8, 18, 'video', '2026-01-19 19:53:17'),
(27, 11, 8, 19, 'audio', '2026-01-19 19:53:34'),
(28, 11, 8, 19, 'audio', '2026-01-19 19:53:35'),
(29, 11, 8, 18, 'video', '2026-01-19 19:56:42'),
(30, 11, 8, 18, 'video', '2026-01-19 19:56:42'),
(31, 11, 5, 14, 'audio', '2026-01-19 20:05:59'),
(32, 11, 8, 18, 'video', '2026-01-19 20:06:03'),
(33, 11, 3, 9, 'video', '2026-01-19 20:06:05'),
(34, 11, 3, 8, 'audio', '2026-01-19 20:06:08'),
(35, 11, 9, 25, 'audio', '2026-01-19 20:06:11'),
(36, 11, 8, 18, 'video', '2026-01-19 20:06:14'),
(37, 11, 9, 24, 'video', '2026-01-19 20:06:54'),
(38, 11, 9, 24, 'video', '2026-01-19 20:06:55'),
(39, 11, 9, 24, 'video', '2026-01-19 20:08:42'),
(40, 11, 9, 24, 'video', '2026-01-19 20:08:43'),
(41, 11, 9, 25, 'audio', '2026-01-19 20:09:20'),
(42, 11, 9, 25, 'audio', '2026-01-19 20:09:20'),
(43, 11, 8, 18, 'video', '2026-01-19 20:11:55'),
(44, 11, 8, 18, 'video', '2026-01-19 20:11:56'),
(45, 11, 5, 17, 'video', '2026-01-19 20:25:07'),
(46, 11, 5, 17, 'video', '2026-01-19 20:25:07'),
(47, 11, 9, 25, 'audio', '2026-01-19 20:26:00'),
(48, 11, 9, 25, 'audio', '2026-01-19 20:26:00'),
(49, 7, 9, 24, 'video', '2026-01-20 07:45:34'),
(50, 7, 9, 24, 'video', '2026-01-20 07:45:34'),
(51, 7, 8, 18, 'video', '2026-01-20 07:45:46'),
(52, 7, 8, 18, 'video', '2026-01-20 07:45:46'),
(53, 7, 8, 18, 'video', '2026-01-20 08:14:22'),
(54, 7, 8, 18, 'video', '2026-01-20 08:14:22'),
(55, 7, 8, 18, 'video', '2026-01-20 08:14:48'),
(56, 7, 8, 18, 'video', '2026-01-20 08:14:48'),
(57, 7, 8, 18, 'video', '2026-01-20 08:14:56'),
(58, 7, 8, 18, 'video', '2026-01-20 08:14:56'),
(59, 7, 8, 18, 'video', '2026-01-20 08:18:52'),
(60, 7, 8, 18, 'video', '2026-01-20 08:18:53'),
(61, 7, 8, 18, 'video', '2026-01-20 08:19:35'),
(62, 7, 8, 18, 'video', '2026-01-20 08:19:35'),
(63, 7, 9, 25, 'audio', '2026-01-20 08:31:24'),
(64, 7, 9, 25, 'audio', '2026-01-20 08:31:24'),
(65, 7, 9, 25, 'audio', '2026-01-20 08:31:50'),
(66, 7, 9, 25, 'audio', '2026-01-20 08:31:51'),
(67, 7, 8, 18, 'video', '2026-01-20 08:32:05'),
(68, 7, 8, 18, 'video', '2026-01-20 08:32:05'),
(69, 7, 9, 25, 'audio', '2026-01-20 08:54:41'),
(70, 7, 9, 25, 'audio', '2026-01-20 08:54:41'),
(71, 7, 9, 25, 'audio', '2026-01-20 08:55:06'),
(72, 7, 9, 25, 'audio', '2026-01-20 08:55:06'),
(73, 7, 8, 19, 'audio', '2026-01-20 08:55:56'),
(74, 7, 8, 19, 'audio', '2026-01-20 08:55:57'),
(75, 12, 8, 18, 'video', '2026-01-21 05:09:24'),
(76, 12, 9, 24, 'video', '2026-01-21 05:13:15'),
(77, 12, 8, 18, 'video', '2026-01-21 05:21:08'),
(78, 12, 9, 24, 'video', '2026-01-21 06:18:23'),
(79, 12, 9, 24, 'video', '2026-01-21 06:18:23'),
(80, 12, 9, 24, 'video', '2026-01-21 06:20:27'),
(81, 12, 9, 24, 'video', '2026-01-21 06:20:28'),
(82, 12, 9, 24, 'video', '2026-01-21 06:34:48'),
(83, 12, 9, 24, 'video', '2026-01-21 06:34:49'),
(84, 12, 8, 18, 'video', '2026-01-21 06:35:40'),
(85, 12, 8, 18, 'video', '2026-01-21 06:35:40'),
(86, 12, 8, 19, 'audio', '2026-01-21 07:43:46'),
(87, 12, 8, 19, 'audio', '2026-01-21 07:43:46'),
(88, 12, 8, 19, 'audio', '2026-01-21 07:47:47'),
(89, 12, 8, 19, 'audio', '2026-01-21 07:47:48'),
(90, 12, 9, 25, 'audio', '2026-01-21 07:51:26'),
(91, 12, 9, 25, 'audio', '2026-01-21 07:51:26'),
(92, 12, 9, 25, 'audio', '2026-01-21 07:52:52'),
(93, 12, 9, 25, 'audio', '2026-01-21 07:52:53'),
(94, 7, 9, 24, 'video', '2026-01-22 18:10:30'),
(95, 7, 9, 24, 'video', '2026-01-22 18:10:31'),
(96, 2, 9, 25, 'audio', '2026-01-23 23:53:22'),
(97, 2, 9, 25, 'audio', '2026-01-23 23:53:23'),
(98, 2, 9, 24, 'video', '2026-01-23 23:53:55'),
(99, 2, 9, 24, 'video', '2026-01-23 23:53:55'),
(100, 2, 8, 19, 'audio', '2026-01-23 23:54:28'),
(101, 2, 8, 19, 'audio', '2026-01-23 23:54:28'),
(102, 2, 8, 18, 'video', '2026-01-23 23:55:03'),
(103, 2, 8, 18, 'video', '2026-01-23 23:55:03'),
(104, 2, 5, 14, 'audio', '2026-01-23 23:58:10'),
(105, 2, 5, 14, 'audio', '2026-01-23 23:58:10'),
(106, 2, 5, 17, 'video', '2026-01-23 23:59:59'),
(107, 2, 5, 17, 'video', '2026-01-23 23:59:59'),
(108, 2, 3, 9, 'video', '2026-01-24 00:00:50'),
(109, 2, 3, 9, 'video', '2026-01-24 00:00:50'),
(110, 2, 3, 8, 'audio', '2026-01-24 00:02:22'),
(111, 2, 3, 8, 'audio', '2026-01-24 00:02:23'),
(112, 2, 9, 24, 'video', '2026-01-24 00:08:05'),
(113, 2, 9, 24, 'video', '2026-01-24 00:08:06'),
(114, 2, 13, 35, 'video', '2026-01-24 00:24:13'),
(115, 2, 13, 35, 'video', '2026-01-24 00:24:13'),
(116, 2, 13, 34, 'audio', '2026-01-24 00:25:11'),
(117, 2, 13, 34, 'audio', '2026-01-24 00:25:12'),
(118, 14, 13, 35, 'video', '2026-01-24 08:11:53');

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
(1, 5, 'sdfsdfsdf', 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 350, 'bots/5/photo_1768564253.png', NULL, NULL, 1000, 10, 0, '2025-12-21 15:20:44', '2026-01-16 11:52:51', 350, 1, 1, NULL),
(2, 3, 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 350, 'bots/3/photo_1768563979.png', NULL, NULL, 1000, 10, 0, '2025-12-21 18:29:07', '2026-01-16 11:46:19', 350, 1, 1, NULL),
(7, 7, 'testetestfgfgfghfh', 'hccbvjvkvkbkkcclcnkvcmkckvmbvmmvvncmmcbkbmvmnvnvjvmvnvnvnvnvmmbbmbmkbnşfsdfsdfsdgfffgfg', 350, 'profiles/7/69644175816582.73296678_1768178037.jpg', NULL, NULL, 1000, 10, 0, '2026-01-05 14:10:38', '2026-01-20 04:16:27', 350, 0, 0, NULL),
(11, 8, 'asdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasddddddd', 'asdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasdddddddasddddddd', 350, 'bots/8/photo_1768564533.png', NULL, NULL, 1000, 10, 0, '2026-01-16 11:54:49', '2026-01-16 11:55:33', 350, 1, 1, NULL),
(12, 9, 'sadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasd', 'sadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasdsadasd', 350, 'bots/9/photo_1768566244.png', NULL, NULL, 1000, 10, 0, '2026-01-16 11:56:27', '2026-01-16 13:36:02', 350, 1, 1, NULL),
(13, 10, NULL, NULL, 350, NULL, NULL, NULL, 1000, 10, 0, '2026-01-16 12:21:42', '2026-01-16 12:21:42', 350, 0, 0, NULL),
(15, 12, NULL, NULL, 350, NULL, NULL, NULL, 1000, 10, 0, '2026-01-21 02:07:30', '2026-01-21 02:07:30', 350, 0, 0, NULL),
(16, 13, 'neremi neremi', 'sdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyş sdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyşsdfgfhdgh dtjkgukylyıl lfhlghşgoşoyş gyışuoşouyş', 9, 'bots/13/photo_1769203438.jpg', NULL, NULL, 1000, 10, 0, '2026-01-23 21:14:40', '2026-01-23 21:38:41', 350, 1, 1, NULL),
(21, 14, 'mfmdmdmdm', 'ndndnndnd', 350, NULL, NULL, NULL, 1000, 10, 0, '2026-01-24 05:07:15', '2026-01-24 05:09:02', 350, 0, 0, NULL),
(22, 15, 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 'sdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdfsdf', 201, NULL, NULL, NULL, 1000, 10, 0, '2026-01-24 16:40:13', '2026-01-24 16:48:02', 350, 0, 0, NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `user_reports`
--

CREATE TABLE `user_reports` (
  `id` int(11) NOT NULL,
  `reporter_id` int(11) NOT NULL,
  `reported_id` int(11) NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('pending','reviewed','resolved') DEFAULT 'pending',
  `admin_notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `user_reports`
--

INSERT INTO `user_reports` (`id`, `reporter_id`, `reported_id`, `reason`, `status`, `admin_notes`, `created_at`, `updated_at`) VALUES
(1, 7, 3, 'Sahte profil', 'pending', NULL, '2026-01-05 19:34:25', '2026-01-05 19:34:25'),
(2, 2, 8, 'Diğer', 'pending', NULL, '2026-01-23 21:48:20', '2026-01-23 21:48:20');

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

--
-- Tablo döküm verisi `user_swipes`
--

INSERT INTO `user_swipes` (`id`, `user_id`, `target_id`, `swipe_type`, `credits_spent`, `created_at`) VALUES
(4, 3, 7, 'super_like', 0, '2026-01-07 09:41:36'),
(5, 5, 7, 'like', 0, '2026-01-07 09:41:39'),
(15, 2, 9, 'super_like', 0, '2026-01-23 20:51:48');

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
-- Tablo için tablo yapısı `welcome_logs`
--

CREATE TABLE `welcome_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `customer_id` int(10) UNSIGNED NOT NULL,
  `bot_id` int(10) UNSIGNED NOT NULL,
  `setting_id` int(10) UNSIGNED NOT NULL,
  `message_id` int(10) UNSIGNED DEFAULT NULL,
  `conversation_id` int(10) UNSIGNED DEFAULT NULL,
  `messages_sent` int(11) NOT NULL DEFAULT 0,
  `minutes_online` int(11) NOT NULL,
  `status` enum('success','failed','skipped') NOT NULL DEFAULT 'success',
  `error_message` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Karşılama gönderim geçmişi';

--
-- Tablo döküm verisi `welcome_logs`
--

INSERT INTO `welcome_logs` (`id`, `customer_id`, `bot_id`, `setting_id`, `message_id`, `conversation_id`, `messages_sent`, `minutes_online`, `status`, `error_message`, `created_at`) VALUES
(1, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(2, 6, 5, 1, 2, 4, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(3, 6, 5, 2, 3, 4, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(4, 7, 3, 2, 3, 3, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(5, 7, 3, 3, 3, 3, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(6, 6, 5, 3, 2, 4, 1, 0, 'success', NULL, '2026-01-07 11:20:00'),
(7, 7, 3, 2, 5, 3, 1, 14, 'success', NULL, '2026-01-07 11:40:02'),
(8, 7, 3, 3, 2, 3, 1, 29, 'success', NULL, '2026-01-07 11:55:02'),
(9, 7, 5, 1, 2, 5, 1, 0, 'success', NULL, '2026-01-07 18:40:01'),
(10, 7, 3, 1, 2, 3, 1, 2, 'success', NULL, '2026-01-07 18:45:02'),
(11, 7, 5, 1, 2, 5, 1, 3, 'success', NULL, '2026-01-07 19:00:02'),
(12, 7, 5, 2, 2, 5, 1, 13, 'success', NULL, '2026-01-07 19:10:02'),
(13, 7, 5, 3, 4, 5, 1, 28, 'success', NULL, '2026-01-07 19:25:01'),
(14, 7, 3, 1, 5, 3, 1, 2, 'success', NULL, '2026-01-07 19:55:01'),
(15, 7, 5, 2, 3, 5, 1, 17, 'success', NULL, '2026-01-07 20:10:01'),
(16, 7, 3, 3, 1, 3, 1, 32, 'success', NULL, '2026-01-07 20:25:01'),
(17, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-07 23:40:01'),
(18, 7, 5, 2, 5, 5, 1, 15, 'success', NULL, '2026-01-07 23:55:02'),
(19, 7, 5, 3, 1, 5, 1, 30, 'success', NULL, '2026-01-08 00:10:02'),
(20, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 14:50:02'),
(21, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-11 14:55:01'),
(22, 7, 3, 1, 3, 3, 1, 3, 'success', NULL, '2026-01-11 15:05:02'),
(23, 7, 5, 2, 3, 5, 1, 13, 'success', NULL, '2026-01-11 15:15:01'),
(24, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 15:30:02'),
(25, 7, 5, 1, 1, 5, 1, 2, 'success', NULL, '2026-01-11 15:35:01'),
(26, 7, 5, 2, 2, 5, 1, 17, 'success', NULL, '2026-01-11 15:50:02'),
(27, 7, 3, 3, 5, 3, 1, 32, 'success', NULL, '2026-01-11 16:05:01'),
(28, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 16:50:01'),
(29, 7, 5, 1, 3, 5, 1, 0, 'success', NULL, '2026-01-11 16:55:01'),
(30, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-11 17:00:02'),
(31, 7, 3, 2, 4, 3, 1, 13, 'success', NULL, '2026-01-11 17:10:01'),
(32, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 17:15:01'),
(33, 7, 3, 1, 3, 3, 1, 0, 'success', NULL, '2026-01-11 17:20:01'),
(34, 7, 5, 1, 2, 5, 1, 4, 'success', NULL, '2026-01-11 17:25:02'),
(35, 7, 3, 2, 4, 3, 1, 14, 'success', NULL, '2026-01-11 17:35:01'),
(36, 7, 3, 3, 5, 3, 1, 29, 'success', NULL, '2026-01-11 17:50:02'),
(37, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-11 21:00:01'),
(38, 7, 5, 1, 2, 5, 1, 2, 'success', NULL, '2026-01-11 21:05:01'),
(39, 7, 5, 1, 3, 5, 1, 0, 'success', NULL, '2026-01-11 21:10:02'),
(40, 7, 3, 2, 1, 3, 1, 15, 'success', NULL, '2026-01-11 21:25:02'),
(41, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-11 21:30:02'),
(42, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-11 21:35:01'),
(43, 7, 3, 1, 3, 3, 1, 3, 'success', NULL, '2026-01-11 21:40:01'),
(44, 7, 3, 1, 5, 3, 1, 3, 'success', NULL, '2026-01-11 21:45:02'),
(45, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-11 21:50:01'),
(46, 7, 5, 2, 5, 5, 1, 13, 'success', NULL, '2026-01-11 22:00:01'),
(47, 7, 5, 1, 2, 5, 1, 2, 'success', NULL, '2026-01-11 22:05:01'),
(48, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-11 22:10:02'),
(49, 7, 3, 1, 2, 3, 1, 1, 'success', NULL, '2026-01-11 22:15:01'),
(50, 7, 5, 1, 1, 5, 1, 1, 'success', NULL, '2026-01-11 22:20:01'),
(51, 7, 5, 1, 4, 5, 1, 1, 'success', NULL, '2026-01-11 22:25:01'),
(52, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-11 22:30:02'),
(53, 7, 5, 1, 4, 5, 1, 3, 'success', NULL, '2026-01-11 22:35:01'),
(54, 7, 5, 1, 5, 5, 1, 4, 'success', NULL, '2026-01-11 22:40:01'),
(55, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 22:45:02'),
(56, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-11 22:50:01'),
(57, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-11 22:55:01'),
(58, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-11 23:00:02'),
(59, 7, 5, 1, 2, 5, 1, 0, 'success', NULL, '2026-01-11 23:05:02'),
(60, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-11 23:10:01'),
(61, 7, 3, 1, 2, 3, 1, 1, 'success', NULL, '2026-01-11 23:15:01'),
(62, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-11 23:20:02'),
(63, 7, 5, 1, 5, 5, 1, 1, 'success', NULL, '2026-01-11 23:25:01'),
(64, 7, 5, 1, 1, 5, 1, 0, 'success', NULL, '2026-01-11 23:40:01'),
(65, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-11 23:45:01'),
(66, 7, 3, 1, 5, 3, 1, 1, 'success', NULL, '2026-01-11 23:50:01'),
(67, 7, 3, 1, 4, 3, 1, 3, 'success', NULL, '2026-01-12 00:00:01'),
(68, 7, 3, 2, 3, 3, 1, 13, 'success', NULL, '2026-01-12 00:10:02'),
(69, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-12 00:15:01'),
(70, 7, 3, 1, 2, 3, 1, 4, 'success', NULL, '2026-01-12 00:20:01'),
(71, 7, 5, 1, 3, 5, 1, 2, 'success', NULL, '2026-01-12 00:25:02'),
(72, 7, 5, 1, 3, 5, 1, 2, 'success', NULL, '2026-01-12 00:30:02'),
(73, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-12 00:35:01'),
(74, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-12 00:40:02'),
(75, 7, 5, 2, 5, 5, 1, 14, 'success', NULL, '2026-01-12 00:50:01'),
(76, 7, 3, 3, 5, 3, 1, 29, 'success', NULL, '2026-01-12 01:05:02'),
(77, 7, 3, 1, 3, 3, 1, 0, 'success', NULL, '2026-01-14 19:35:01'),
(78, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-14 19:40:01'),
(79, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-14 19:45:01'),
(80, 7, 5, 2, 4, 5, 1, 15, 'success', NULL, '2026-01-14 20:00:02'),
(81, 7, 3, 3, 1, 3, 1, 30, 'success', NULL, '2026-01-14 20:15:01'),
(82, 7, 3, 1, 2, 3, 1, 1, 'success', NULL, '2026-01-15 12:40:01'),
(83, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-15 12:50:02'),
(84, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-15 13:00:01'),
(85, 7, 3, 1, 5, 3, 1, 1, 'success', NULL, '2026-01-15 13:05:01'),
(86, 7, 3, 1, 5, 3, 1, 2, 'success', NULL, '2026-01-15 13:10:01'),
(87, 7, 5, 1, 4, 5, 1, 2, 'success', NULL, '2026-01-15 13:15:02'),
(88, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-15 13:20:02'),
(89, 7, 5, 1, 3, 5, 1, 4, 'success', NULL, '2026-01-15 13:25:01'),
(90, 7, 5, 2, 3, 5, 1, 14, 'success', NULL, '2026-01-15 13:35:01'),
(91, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-15 13:45:01'),
(92, 7, 3, 1, 1, 3, 1, 4, 'success', NULL, '2026-01-15 13:50:01'),
(93, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-15 13:55:01'),
(94, 7, 5, 1, 1, 5, 1, 0, 'success', NULL, '2026-01-15 14:00:01'),
(95, 7, 3, 1, 5, 3, 1, 2, 'success', NULL, '2026-01-15 14:10:01'),
(96, 7, 3, 1, 1, 3, 1, 4, 'success', NULL, '2026-01-15 14:15:02'),
(97, 7, 3, 2, 1, 3, 1, 14, 'success', NULL, '2026-01-15 14:25:01'),
(98, 7, 3, 3, 1, 3, 1, 29, 'success', NULL, '2026-01-15 14:40:02'),
(99, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-15 23:15:02'),
(100, 7, 5, 1, 2, 5, 1, 4, 'success', NULL, '2026-01-15 23:20:01'),
(101, 7, 5, 2, 4, 5, 1, 14, 'success', NULL, '2026-01-15 23:30:01'),
(102, 7, 3, 1, 3, 3, 1, 4, 'success', NULL, '2026-01-15 23:40:01'),
(103, 7, 3, 2, 4, 3, 1, 14, 'success', NULL, '2026-01-15 23:50:01'),
(104, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-15 23:55:01'),
(105, 7, 5, 2, 2, 5, 1, 17, 'success', NULL, '2026-01-16 00:10:01'),
(106, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-16 00:25:02'),
(107, 7, 3, 1, 1, 3, 1, 1, 'success', NULL, '2026-01-16 00:30:01'),
(108, 7, 3, 1, 1, 3, 1, 4, 'success', NULL, '2026-01-16 00:35:02'),
(109, 7, 5, 2, 5, 5, 1, 14, 'success', NULL, '2026-01-16 00:45:01'),
(110, 7, 5, 3, 5, 5, 1, 29, 'success', NULL, '2026-01-16 01:00:01'),
(111, 10, 5, 1, 1, 6, 1, 2, 'success', NULL, '2026-01-16 12:25:01'),
(112, 10, 3, 2, 4, 7, 1, 17, 'success', NULL, '2026-01-16 12:40:02'),
(113, 11, 3, 1, 4, 8, 1, 0, 'success', NULL, '2026-01-16 12:50:01'),
(114, 11, 5, 1, 2, 10, 1, 0, 'success', NULL, '2026-01-16 12:55:01'),
(115, 10, 3, 3, 1, 7, 1, 32, 'success', NULL, '2026-01-16 12:55:01'),
(116, 11, 3, 1, 5, 8, 1, 0, 'success', NULL, '2026-01-16 13:00:02'),
(117, 7, 3, 1, 5, 3, 1, 3, 'success', NULL, '2026-01-16 13:05:01'),
(118, 11, 8, 1, 2, 12, 1, 1, 'success', NULL, '2026-01-16 13:05:01'),
(119, 11, 3, 1, 2, 8, 1, 0, 'success', NULL, '2026-01-16 13:10:02'),
(120, 11, 9, 1, 5, 13, 1, 0, 'success', NULL, '2026-01-16 13:15:01'),
(121, 7, 5, 2, 5, 5, 1, 13, 'success', NULL, '2026-01-16 13:15:01'),
(122, 11, 8, 1, 4, 12, 1, 3, 'success', NULL, '2026-01-16 13:20:01'),
(123, 11, 8, 2, 2, 12, 1, 13, 'success', NULL, '2026-01-16 13:30:02'),
(124, 7, 9, 3, 5, 11, 1, 28, 'success', NULL, '2026-01-16 13:30:02'),
(125, 11, 5, 1, 2, 10, 1, 0, 'success', NULL, '2026-01-16 13:35:02'),
(126, 11, 8, 1, 3, 12, 1, 1, 'success', NULL, '2026-01-16 13:40:01'),
(127, 11, 8, 2, 3, 12, 1, 16, 'success', NULL, '2026-01-16 13:55:01'),
(128, 11, 3, 3, 3, 8, 1, 31, 'success', NULL, '2026-01-16 14:10:02'),
(129, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-17 17:35:02'),
(130, 7, 9, 2, 2, 11, 1, 15, 'success', NULL, '2026-01-17 17:50:01'),
(131, 7, 9, 1, 3, 11, 1, 3, 'success', NULL, '2026-01-17 17:55:01'),
(132, 7, 5, 2, 2, 5, 1, 13, 'success', NULL, '2026-01-17 18:05:02'),
(133, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-17 18:10:02'),
(134, 7, 8, 1, 3, 16, 1, 2, 'success', NULL, '2026-01-17 18:20:01'),
(135, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-17 18:25:02'),
(136, 7, 8, 1, 4, 16, 1, 2, 'success', NULL, '2026-01-17 18:30:01'),
(137, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-17 18:35:01'),
(138, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-17 18:40:01'),
(139, 7, 9, 1, 1, 11, 1, 3, 'success', NULL, '2026-01-17 18:45:01'),
(140, 7, 9, 1, 1, 11, 1, 0, 'success', NULL, '2026-01-17 18:50:02'),
(141, 7, 5, 1, 3, 5, 1, 3, 'success', NULL, '2026-01-17 18:55:02'),
(142, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-17 19:00:01'),
(143, 7, 5, 2, 3, 5, 1, 15, 'success', NULL, '2026-01-17 19:15:02'),
(144, 7, 3, 3, 1, 3, 1, 30, 'success', NULL, '2026-01-17 19:30:02'),
(145, 7, 5, 1, 1, 5, 1, 1, 'success', NULL, '2026-01-17 19:40:01'),
(146, 7, 8, 1, 2, 16, 1, 1, 'success', NULL, '2026-01-17 19:45:02'),
(147, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-17 19:50:01'),
(148, 7, 8, 1, 2, 16, 1, 0, 'success', NULL, '2026-01-17 19:55:02'),
(149, 7, 8, 1, 1, 16, 1, 0, 'success', NULL, '2026-01-17 20:00:01'),
(150, 7, 5, 1, 3, 5, 1, 0, 'success', NULL, '2026-01-17 20:05:02'),
(151, 7, 8, 1, 3, 16, 1, 0, 'success', NULL, '2026-01-17 20:10:01'),
(152, 7, 8, 1, 5, 16, 1, 2, 'success', NULL, '2026-01-17 20:15:02'),
(153, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-17 20:20:02'),
(154, 7, 8, 1, 1, 16, 1, 0, 'success', NULL, '2026-01-17 20:25:01'),
(155, 7, 9, 1, 3, 11, 1, 0, 'success', NULL, '2026-01-17 20:30:01'),
(156, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-17 20:35:01'),
(157, 7, 3, 1, 5, 3, 1, 2, 'success', NULL, '2026-01-17 20:40:01'),
(158, 7, 9, 2, 5, 11, 1, 17, 'success', NULL, '2026-01-17 20:55:01'),
(159, 7, 8, 1, 4, 16, 1, 0, 'success', NULL, '2026-01-17 21:05:01'),
(160, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-17 21:10:01'),
(161, 7, 9, 1, 1, 11, 1, 0, 'success', NULL, '2026-01-17 21:15:02'),
(162, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-17 21:20:01'),
(163, 7, 5, 1, 3, 5, 1, 3, 'success', NULL, '2026-01-17 21:25:01'),
(164, 7, 8, 1, 3, 17, 1, 3, 'success', NULL, '2026-01-17 21:30:01'),
(165, 7, 8, 1, 5, 17, 1, 4, 'success', NULL, '2026-01-17 21:35:01'),
(166, 7, 8, 1, 2, 17, 1, 3, 'success', NULL, '2026-01-17 21:45:01'),
(167, 7, 8, 2, 1, 17, 1, 13, 'success', NULL, '2026-01-17 21:55:02'),
(168, 7, 9, 3, 4, 11, 1, 28, 'success', NULL, '2026-01-17 22:10:01'),
(169, 7, 3, 1, 1, 3, 1, 2, 'success', NULL, '2026-01-17 22:35:01'),
(170, 7, 9, 1, 5, 11, 1, 3, 'success', NULL, '2026-01-17 22:40:01'),
(171, 7, 8, 1, 5, 17, 1, 0, 'success', NULL, '2026-01-17 22:45:01'),
(172, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-17 22:50:02'),
(173, 7, 8, 1, 5, 17, 1, 3, 'success', NULL, '2026-01-17 22:55:01'),
(174, 7, 8, 1, 2, 17, 1, 0, 'success', NULL, '2026-01-17 23:00:01'),
(175, 7, 9, 1, 1, 11, 1, 3, 'success', NULL, '2026-01-17 23:05:01'),
(176, 7, 9, 1, 4, 11, 1, 2, 'success', NULL, '2026-01-17 23:10:02'),
(177, 7, 5, 1, 3, 5, 1, 1, 'success', NULL, '2026-01-17 23:20:01'),
(178, 7, 5, 1, 3, 5, 1, 1, 'success', NULL, '2026-01-17 23:30:02'),
(179, 7, 5, 2, 1, 5, 1, 16, 'success', NULL, '2026-01-17 23:45:01'),
(180, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-17 23:55:02'),
(181, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-18 00:00:02'),
(182, 7, 8, 1, 2, 17, 1, 0, 'success', NULL, '2026-01-18 00:05:01'),
(183, 7, 8, 1, 3, 17, 1, 3, 'success', NULL, '2026-01-18 00:15:01'),
(184, 7, 3, 2, 4, 3, 1, 13, 'success', NULL, '2026-01-18 00:25:01'),
(185, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-18 00:30:02'),
(186, 7, 9, 1, 1, 11, 1, 0, 'success', NULL, '2026-01-18 00:40:01'),
(187, 7, 3, 1, 2, 3, 1, 3, 'success', NULL, '2026-01-18 00:45:01'),
(188, 7, 8, 1, 3, 17, 1, 0, 'success', NULL, '2026-01-18 00:50:02'),
(189, 7, 5, 1, 1, 5, 1, 2, 'success', NULL, '2026-01-18 00:55:01'),
(190, 7, 8, 1, 2, 17, 1, 1, 'success', NULL, '2026-01-18 01:05:02'),
(191, 7, 9, 1, 5, 11, 1, 3, 'success', NULL, '2026-01-18 01:10:01'),
(192, 7, 8, 1, 3, 17, 1, 2, 'success', NULL, '2026-01-18 01:20:01'),
(193, 7, 3, 1, 5, 3, 1, 2, 'success', NULL, '2026-01-18 01:35:02'),
(194, 7, 3, 2, 2, 3, 1, 17, 'success', NULL, '2026-01-18 01:50:01'),
(195, 7, 8, 3, 3, 17, 1, 32, 'success', NULL, '2026-01-18 02:05:02'),
(196, 7, 9, 1, 3, 19, 1, 1, 'success', NULL, '2026-01-18 02:45:02'),
(197, 7, 3, 2, 3, 3, 1, 16, 'success', NULL, '2026-01-18 03:00:02'),
(198, 7, 5, 3, 5, 5, 1, 31, 'success', NULL, '2026-01-18 03:15:02'),
(199, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-18 19:40:01'),
(200, 7, 9, 1, 4, 19, 1, 3, 'success', NULL, '2026-01-18 19:45:01'),
(201, 7, 9, 1, 1, 19, 1, 1, 'success', NULL, '2026-01-18 19:50:02'),
(202, 7, 9, 1, 5, 19, 1, 3, 'success', NULL, '2026-01-18 19:55:01'),
(203, 7, 5, 2, 3, 5, 1, 13, 'success', NULL, '2026-01-18 20:05:01'),
(204, 7, 5, 3, 4, 5, 1, 28, 'success', NULL, '2026-01-18 20:20:02'),
(205, 7, 5, 1, 2, 5, 1, 0, 'success', NULL, '2026-01-19 15:55:01'),
(206, 11, 9, 1, 2, 13, 1, 0, 'success', NULL, '2026-01-19 16:40:02'),
(207, 11, 5, 1, 2, 10, 1, 1, 'success', NULL, '2026-01-19 16:45:02'),
(208, 11, 8, 1, 3, 12, 1, 1, 'success', NULL, '2026-01-19 16:55:02'),
(209, 11, 8, 1, 4, 12, 1, 3, 'success', NULL, '2026-01-19 17:00:01'),
(210, 11, 5, 1, 3, 10, 1, 0, 'success', NULL, '2026-01-19 17:05:02'),
(211, 11, 5, 1, 1, 10, 1, 0, 'success', NULL, '2026-01-19 17:10:01'),
(212, 11, 5, 1, 4, 10, 1, 0, 'success', NULL, '2026-01-19 17:15:02'),
(213, 11, 8, 1, 3, 12, 1, 0, 'success', NULL, '2026-01-19 17:20:01'),
(214, 11, 5, 1, 5, 10, 1, 0, 'success', NULL, '2026-01-19 17:25:01'),
(215, 11, 5, 1, 3, 10, 1, 0, 'success', NULL, '2026-01-19 17:30:02'),
(216, 11, 9, 1, 1, 13, 1, 3, 'success', NULL, '2026-01-19 17:35:01'),
(217, 11, 5, 2, 1, 10, 1, 13, 'success', NULL, '2026-01-19 17:45:01'),
(218, 11, 9, 3, 2, 13, 1, 28, 'success', NULL, '2026-01-19 18:00:01'),
(219, 7, 9, 1, 1, 19, 1, 0, 'success', NULL, '2026-01-20 02:45:01'),
(220, 7, 9, 1, 5, 19, 1, 1, 'success', NULL, '2026-01-20 03:00:02'),
(221, 7, 3, 1, 3, 3, 1, 0, 'success', NULL, '2026-01-20 03:15:01'),
(222, 7, 8, 1, 4, 17, 1, 0, 'success', NULL, '2026-01-20 03:25:01'),
(223, 7, 8, 1, 2, 17, 1, 0, 'success', NULL, '2026-01-20 03:30:01'),
(224, 7, 3, 1, 1, 3, 1, 4, 'success', NULL, '2026-01-20 03:35:01'),
(225, 7, 5, 2, 4, 5, 1, 14, 'success', NULL, '2026-01-20 03:45:01'),
(226, 7, 3, 1, 4, 3, 1, 4, 'success', NULL, '2026-01-20 03:55:01'),
(227, 7, 9, 1, 1, 19, 1, 1, 'success', NULL, '2026-01-20 04:05:02'),
(228, 7, 8, 1, 3, 17, 1, 2, 'success', NULL, '2026-01-20 04:15:01'),
(229, 7, 8, 1, 2, 17, 1, 3, 'success', NULL, '2026-01-20 04:20:02'),
(230, 7, 9, 2, 5, 19, 1, 13, 'success', NULL, '2026-01-20 04:30:01'),
(231, 7, 9, 1, 4, 19, 1, 0, 'success', NULL, '2026-01-20 04:45:01'),
(232, 7, 5, 1, 4, 5, 1, 4, 'success', NULL, '2026-01-20 04:50:01'),
(233, 7, 5, 2, 2, 5, 1, 14, 'success', NULL, '2026-01-20 05:00:01'),
(234, 7, 9, 1, 5, 19, 1, 0, 'success', NULL, '2026-01-20 05:15:02'),
(235, 7, 8, 1, 5, 17, 1, 0, 'success', NULL, '2026-01-20 05:20:01'),
(236, 7, 5, 1, 4, 5, 1, 2, 'success', NULL, '2026-01-20 05:35:01'),
(237, 7, 8, 2, 4, 17, 1, 17, 'success', NULL, '2026-01-20 05:50:02'),
(238, 7, 9, 1, 3, 19, 1, 0, 'success', NULL, '2026-01-20 05:55:01'),
(239, 7, 9, 1, 2, 19, 1, 4, 'success', NULL, '2026-01-20 06:00:01'),
(240, 7, 9, 1, 1, 19, 1, 3, 'success', NULL, '2026-01-20 06:05:02'),
(241, 7, 9, 1, 3, 19, 1, 4, 'success', NULL, '2026-01-20 06:10:01'),
(242, 7, 3, 2, 3, 3, 1, 14, 'success', NULL, '2026-01-20 06:20:01'),
(243, 7, 8, 1, 2, 17, 1, 2, 'success', NULL, '2026-01-20 06:30:01'),
(244, 7, 9, 1, 1, 19, 1, 3, 'success', NULL, '2026-01-20 06:40:02'),
(245, 7, 3, 1, 5, 3, 1, 3, 'success', NULL, '2026-01-20 06:50:01'),
(246, 7, 5, 1, 1, 5, 1, 2, 'success', NULL, '2026-01-20 06:55:01'),
(247, 7, 5, 1, 2, 5, 1, 1, 'success', NULL, '2026-01-20 07:10:01'),
(248, 7, 5, 2, 4, 5, 1, 16, 'success', NULL, '2026-01-20 07:25:02'),
(249, 7, 8, 3, 2, 17, 1, 31, 'success', NULL, '2026-01-20 07:40:02'),
(250, 11, 8, 1, 1, 12, 1, 0, 'success', NULL, '2026-01-20 18:45:01'),
(251, 11, 8, 1, 1, 12, 1, 0, 'success', NULL, '2026-01-20 18:50:01'),
(252, 11, 5, 1, 2, 10, 1, 0, 'success', NULL, '2026-01-20 19:00:02'),
(253, 11, 5, 1, 3, 10, 1, 1, 'success', NULL, '2026-01-20 19:05:01'),
(254, 11, 9, 2, 2, 13, 1, 16, 'success', NULL, '2026-01-20 19:20:01'),
(255, 11, 9, 3, 4, 13, 1, 31, 'success', NULL, '2026-01-20 19:35:02'),
(256, 11, 9, 1, 2, 13, 1, 1, 'success', NULL, '2026-01-20 21:10:01'),
(257, 11, 3, 2, 3, 8, 1, 16, 'success', NULL, '2026-01-20 21:25:02'),
(258, 11, 3, 3, 4, 8, 1, 31, 'success', NULL, '2026-01-20 21:40:02'),
(259, 7, 9, 1, 1, 19, 1, 3, 'success', NULL, '2026-01-21 01:25:01'),
(260, 7, 9, 2, 1, 19, 1, 13, 'success', NULL, '2026-01-21 01:35:02'),
(261, 7, 8, 1, 2, 17, 1, 3, 'success', NULL, '2026-01-21 01:40:01'),
(262, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-21 01:45:01'),
(263, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-21 01:50:01'),
(264, 7, 8, 2, 2, 17, 1, 15, 'success', NULL, '2026-01-21 02:05:01'),
(265, 12, 9, 1, 4, 21, 1, 0, 'success', NULL, '2026-01-21 02:10:02'),
(266, 12, 5, 1, 1, 22, 1, 1, 'success', NULL, '2026-01-21 02:15:01'),
(267, 12, 8, 1, 3, 23, 1, 1, 'success', NULL, '2026-01-21 02:25:02'),
(268, 12, 5, 2, 2, 22, 1, 16, 'success', NULL, '2026-01-21 02:40:01'),
(269, 12, 8, 3, 4, 23, 1, 31, 'success', NULL, '2026-01-21 02:55:01'),
(270, 12, 9, 1, 4, 21, 1, 1, 'success', NULL, '2026-01-21 03:20:01'),
(271, 12, 8, 1, 5, 23, 1, 1, 'success', NULL, '2026-01-21 03:25:01'),
(272, 12, 9, 1, 5, 21, 1, 0, 'success', NULL, '2026-01-21 03:35:01'),
(273, 12, 8, 1, 3, 23, 1, 3, 'success', NULL, '2026-01-21 03:40:01'),
(274, 12, 3, 2, 2, 24, 1, 13, 'success', NULL, '2026-01-21 03:50:02'),
(275, 12, 9, 1, 4, 21, 1, 2, 'success', NULL, '2026-01-21 03:55:01'),
(276, 12, 3, 1, 2, 24, 1, 0, 'success', NULL, '2026-01-21 04:00:01'),
(277, 12, 8, 1, 4, 23, 1, 1, 'success', NULL, '2026-01-21 04:05:02'),
(278, 12, 5, 1, 4, 22, 1, 1, 'success', NULL, '2026-01-21 04:10:02'),
(279, 12, 3, 1, 3, 24, 1, 0, 'success', NULL, '2026-01-21 04:20:01'),
(280, 12, 9, 1, 2, 21, 1, 4, 'success', NULL, '2026-01-21 04:25:02'),
(281, 12, 9, 1, 3, 21, 1, 4, 'success', NULL, '2026-01-21 04:30:01'),
(282, 12, 5, 1, 4, 22, 1, 0, 'success', NULL, '2026-01-21 04:40:02'),
(283, 12, 3, 1, 3, 24, 1, 0, 'success', NULL, '2026-01-21 04:45:01'),
(284, 12, 3, 1, 4, 24, 1, 2, 'success', NULL, '2026-01-21 04:50:01'),
(285, 12, 8, 1, 1, 23, 1, 1, 'success', NULL, '2026-01-21 04:55:01'),
(286, 12, 8, 1, 4, 23, 1, 1, 'success', NULL, '2026-01-21 05:00:01'),
(287, 12, 5, 2, 5, 22, 1, 16, 'success', NULL, '2026-01-21 05:15:01'),
(288, 12, 5, 1, 2, 22, 1, 1, 'success', NULL, '2026-01-21 05:30:01'),
(289, 12, 3, 1, 2, 24, 1, 4, 'success', NULL, '2026-01-21 05:40:01'),
(290, 12, 5, 1, 3, 22, 1, 0, 'success', NULL, '2026-01-21 05:45:02'),
(291, 12, 8, 1, 2, 23, 1, 2, 'success', NULL, '2026-01-21 06:00:01'),
(292, 12, 5, 2, 3, 22, 1, 17, 'success', NULL, '2026-01-21 06:15:01'),
(293, 12, 5, 1, 4, 22, 1, 3, 'success', NULL, '2026-01-21 06:25:02'),
(294, 12, 3, 1, 1, 24, 1, 0, 'success', NULL, '2026-01-21 06:30:01'),
(295, 12, 8, 1, 1, 23, 1, 3, 'success', NULL, '2026-01-21 06:35:01'),
(296, 12, 9, 1, 4, 21, 1, 1, 'success', NULL, '2026-01-21 06:40:01'),
(297, 12, 9, 1, 1, 21, 1, 4, 'success', NULL, '2026-01-21 06:50:01'),
(298, 12, 5, 1, 4, 22, 1, 3, 'success', NULL, '2026-01-21 06:55:01'),
(299, 12, 8, 2, 1, 23, 1, 13, 'success', NULL, '2026-01-21 07:05:02'),
(300, 12, 5, 3, 1, 22, 1, 28, 'success', NULL, '2026-01-21 07:20:02'),
(301, 12, 9, 1, 4, 21, 1, 0, 'success', NULL, '2026-01-21 07:35:02'),
(302, 12, 9, 2, 2, 21, 1, 15, 'success', NULL, '2026-01-21 07:50:02'),
(303, 12, 3, 3, 5, 24, 1, 30, 'success', NULL, '2026-01-21 08:05:02'),
(304, 7, 3, 1, 5, 3, 1, 4, 'success', NULL, '2026-01-22 13:05:01'),
(305, 7, 3, 2, 3, 3, 1, 14, 'success', NULL, '2026-01-22 13:15:01'),
(306, 7, 3, 3, 2, 3, 1, 29, 'success', NULL, '2026-01-22 13:30:01'),
(307, 7, 9, 1, 3, 19, 1, 3, 'success', NULL, '2026-01-22 14:25:01'),
(308, 7, 3, 2, 1, 3, 1, 13, 'success', NULL, '2026-01-22 14:35:02'),
(309, 7, 3, 3, 1, 3, 1, 28, 'success', NULL, '2026-01-22 14:50:01'),
(310, 7, 3, 1, 1, 3, 1, 4, 'success', NULL, '2026-01-22 15:00:02'),
(311, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-22 15:10:01'),
(312, 7, 9, 1, 2, 19, 1, 4, 'success', NULL, '2026-01-22 15:15:01'),
(313, 7, 8, 2, 5, 17, 1, 14, 'success', NULL, '2026-01-22 15:25:02'),
(314, 7, 3, 3, 5, 3, 1, 29, 'success', NULL, '2026-01-22 15:40:01'),
(315, 7, 8, 2, 5, 17, 1, 14, 'success', NULL, '2026-01-23 04:30:01'),
(316, 7, 5, 1, 5, 5, 1, 2, 'success', NULL, '2026-01-23 04:35:02'),
(317, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-23 04:50:02'),
(318, 7, 8, 1, 4, 17, 1, 1, 'success', NULL, '2026-01-23 04:55:02'),
(319, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-23 05:00:02'),
(320, 7, 5, 2, 3, 5, 1, 15, 'success', NULL, '2026-01-23 05:15:02'),
(321, 7, 3, 1, 2, 3, 1, 0, 'success', NULL, '2026-01-23 05:20:01'),
(322, 7, 8, 1, 1, 17, 1, 4, 'success', NULL, '2026-01-23 05:25:02'),
(323, 7, 9, 2, 4, 19, 1, 14, 'success', NULL, '2026-01-23 05:35:02'),
(324, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-23 05:45:02'),
(325, 7, 8, 1, 2, 17, 1, 0, 'success', NULL, '2026-01-23 05:55:01'),
(326, 7, 5, 1, 5, 5, 1, 3, 'success', NULL, '2026-01-23 06:00:02'),
(327, 7, 5, 2, 4, 5, 1, 13, 'success', NULL, '2026-01-23 06:10:02'),
(328, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-23 06:25:02'),
(329, 7, 8, 1, 1, 17, 1, 1, 'success', NULL, '2026-01-23 06:35:02'),
(330, 7, 9, 1, 1, 19, 1, 4, 'success', NULL, '2026-01-23 06:45:02'),
(331, 7, 5, 2, 3, 5, 1, 14, 'success', NULL, '2026-01-23 06:55:02'),
(332, 7, 3, 1, 3, 3, 1, 2, 'success', NULL, '2026-01-23 07:10:02'),
(333, 7, 9, 1, 5, 19, 1, 0, 'success', NULL, '2026-01-23 07:25:02'),
(334, 7, 5, 2, 1, 5, 1, 15, 'success', NULL, '2026-01-23 07:40:02'),
(335, 7, 5, 3, 5, 5, 1, 30, 'success', NULL, '2026-01-23 07:55:02'),
(336, 7, 5, 1, 2, 5, 1, 2, 'success', NULL, '2026-01-23 08:35:02'),
(337, 7, 9, 1, 3, 19, 1, 0, 'success', NULL, '2026-01-23 08:40:02'),
(338, 7, 9, 1, 3, 19, 1, 4, 'success', NULL, '2026-01-23 08:45:02'),
(339, 7, 5, 1, 3, 5, 1, 1, 'success', NULL, '2026-01-23 08:55:02'),
(340, 7, 3, 1, 4, 3, 1, 1, 'success', NULL, '2026-01-23 09:05:02'),
(341, 7, 3, 1, 2, 3, 1, 2, 'success', NULL, '2026-01-23 09:10:02'),
(342, 7, 9, 2, 2, 19, 1, 17, 'success', NULL, '2026-01-23 09:25:02'),
(343, 7, 9, 3, 5, 19, 1, 32, 'success', NULL, '2026-01-23 09:40:02'),
(344, 7, 9, 1, 2, 19, 1, 0, 'success', NULL, '2026-01-23 10:25:02'),
(345, 7, 3, 1, 2, 3, 1, 1, 'success', NULL, '2026-01-23 10:30:02'),
(346, 7, 8, 1, 5, 17, 1, 0, 'success', NULL, '2026-01-23 10:35:02'),
(347, 7, 9, 1, 1, 19, 1, 4, 'success', NULL, '2026-01-23 10:40:02'),
(348, 7, 5, 2, 2, 5, 1, 14, 'success', NULL, '2026-01-23 10:50:02'),
(349, 7, 8, 3, 5, 17, 1, 29, 'success', NULL, '2026-01-23 11:05:02'),
(350, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-23 12:30:02'),
(351, 7, 3, 1, 4, 3, 1, 2, 'success', NULL, '2026-01-23 12:35:02'),
(352, 7, 9, 2, 4, 19, 1, 17, 'success', NULL, '2026-01-23 12:50:02'),
(353, 7, 5, 1, 3, 5, 1, 1, 'success', NULL, '2026-01-23 12:55:02'),
(354, 7, 9, 1, 4, 19, 1, 0, 'success', NULL, '2026-01-23 13:10:02'),
(355, 7, 9, 1, 3, 19, 1, 0, 'success', NULL, '2026-01-23 13:15:02'),
(356, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-23 13:20:02'),
(357, 7, 5, 1, 2, 5, 1, 0, 'success', NULL, '2026-01-23 13:25:01'),
(358, 7, 9, 1, 5, 19, 1, 0, 'success', NULL, '2026-01-23 13:30:01'),
(359, 7, 8, 1, 2, 17, 1, 0, 'success', NULL, '2026-01-23 13:35:02'),
(360, 7, 8, 1, 5, 17, 1, 0, 'success', NULL, '2026-01-23 13:40:02'),
(361, 7, 9, 1, 1, 19, 1, 4, 'success', NULL, '2026-01-23 13:45:02'),
(362, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-23 13:50:02'),
(363, 7, 8, 1, 3, 17, 1, 0, 'success', NULL, '2026-01-23 13:55:02'),
(364, 7, 9, 1, 4, 19, 1, 0, 'success', NULL, '2026-01-23 14:00:02'),
(365, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-23 14:05:01'),
(366, 7, 8, 1, 4, 17, 1, 0, 'success', NULL, '2026-01-23 14:10:02'),
(367, 7, 9, 1, 5, 19, 1, 0, 'success', NULL, '2026-01-23 14:15:02'),
(368, 7, 5, 1, 5, 5, 1, 0, 'success', NULL, '2026-01-23 14:20:02'),
(369, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-23 14:25:01'),
(370, 7, 3, 1, 1, 3, 1, 0, 'success', NULL, '2026-01-23 14:30:05'),
(371, 7, 5, 1, 3, 5, 1, 0, 'success', NULL, '2026-01-23 14:35:02'),
(372, 7, 8, 1, 1, 17, 1, 0, 'success', NULL, '2026-01-23 14:40:02'),
(373, 7, 3, 1, 4, 3, 1, 0, 'success', NULL, '2026-01-23 14:45:02'),
(374, 7, 3, 2, 4, 3, 1, 15, 'success', NULL, '2026-01-23 15:00:02'),
(375, 7, 9, 3, 2, 19, 1, 30, 'success', NULL, '2026-01-23 15:15:02'),
(376, 14, 9, 1, 4, 32, 1, 0, 'success', NULL, '2026-01-24 05:10:01'),
(377, 14, 9, 1, 5, 32, 1, 1, 'success', NULL, '2026-01-24 05:15:01'),
(378, 14, 3, 2, 5, 33, 1, 16, 'success', NULL, '2026-01-24 05:30:01'),
(379, 14, 3, 3, 1, 33, 1, 31, 'success', NULL, '2026-01-24 05:45:01'),
(380, 14, 3, 1, 5, 33, 1, 0, 'success', NULL, '2026-01-24 08:35:01'),
(381, 14, 13, 1, 5, 36, 1, 0, 'success', NULL, '2026-01-24 08:40:02'),
(382, 14, 3, 1, 3, 33, 1, 0, 'success', NULL, '2026-01-24 08:45:01'),
(383, 14, 8, 1, 3, 34, 1, 0, 'success', NULL, '2026-01-24 08:50:02'),
(384, 14, 5, 1, 5, 35, 1, 0, 'success', NULL, '2026-01-24 08:55:01'),
(385, 14, 8, 1, 4, 34, 1, 0, 'success', NULL, '2026-01-24 09:10:02'),
(386, 14, 5, 1, 2, 35, 1, 0, 'success', NULL, '2026-01-24 09:20:02'),
(387, 14, 9, 1, 5, 32, 1, 0, 'success', NULL, '2026-01-24 09:25:02'),
(388, 14, 3, 1, 5, 33, 1, 0, 'success', NULL, '2026-01-24 09:30:01'),
(389, 14, 9, 1, 1, 32, 1, 0, 'success', NULL, '2026-01-24 09:35:02'),
(390, 14, 8, 1, 3, 34, 1, 0, 'success', NULL, '2026-01-24 09:40:02'),
(391, 14, 8, 1, 5, 34, 1, 0, 'success', NULL, '2026-01-24 09:45:02'),
(392, 14, 5, 1, 5, 35, 1, 0, 'success', NULL, '2026-01-24 09:50:02'),
(393, 14, 13, 1, 5, 36, 1, 0, 'success', NULL, '2026-01-24 09:55:01'),
(394, 14, 13, 1, 1, 36, 1, 0, 'success', NULL, '2026-01-24 10:00:02'),
(395, 14, 8, 1, 4, 34, 1, 0, 'success', NULL, '2026-01-24 10:05:02'),
(396, 14, 5, 1, 2, 35, 1, 3, 'success', NULL, '2026-01-24 10:10:01'),
(397, 14, 8, 2, 1, 34, 1, 13, 'success', NULL, '2026-01-24 10:20:02'),
(398, 14, 9, 1, 4, 32, 1, 0, 'success', NULL, '2026-01-24 10:30:02'),
(399, 14, 13, 1, 5, 36, 1, 0, 'success', NULL, '2026-01-24 10:35:01'),
(400, 7, 5, 1, 4, 5, 1, 0, 'success', NULL, '2026-01-24 10:45:02'),
(401, 7, 13, 1, 5, 37, 1, 0, 'success', NULL, '2026-01-24 10:50:02'),
(402, 7, 3, 1, 5, 3, 1, 0, 'success', NULL, '2026-01-24 10:55:01'),
(403, 7, 9, 1, 5, 19, 1, 0, 'success', NULL, '2026-01-24 11:00:02'),
(404, 7, 8, 1, 4, 17, 1, 1, 'success', NULL, '2026-01-24 11:05:02'),
(405, 7, 3, 2, 2, 3, 1, 16, 'success', NULL, '2026-01-24 11:20:01'),
(406, 7, 9, 3, 5, 19, 1, 31, 'success', NULL, '2026-01-24 11:35:02');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `welcome_messages`
--

CREATE TABLE `welcome_messages` (
  `id` int(10) UNSIGNED NOT NULL,
  `setting_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'Belirli bir ayar için mi? NULL = hepsi için',
  `message_text` text NOT NULL COMMENT 'Mesaj içeriği',
  `message_type` enum('text','photo','video','audio') NOT NULL DEFAULT 'text',
  `media_path` varchar(255) DEFAULT NULL COMMENT 'Medya dosyası yolu',
  `gender_target` enum('all','male','female') NOT NULL DEFAULT 'all',
  `language_code` varchar(5) DEFAULT 'tr',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `usage_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Karşılama mesaj şablonları';

--
-- Tablo döküm verisi `welcome_messages`
--

INSERT INTO `welcome_messages` (`id`, `setting_id`, `message_text`, `message_type`, `media_path`, `gender_target`, `language_code`, `is_active`, `sort_order`, `usage_count`, `created_at`, `updated_at`) VALUES
(1, NULL, 'Merhaba! Hoş geldin 💕', 'text', NULL, 'all', 'tr', 1, 0, 76, '2026-01-07 10:43:19', '2026-01-24 10:20:01'),
(2, NULL, 'Selam, nasılsın? 😊', 'text', NULL, 'all', 'tr', 1, 1, 81, '2026-01-07 10:43:19', '2026-01-24 11:20:01'),
(3, NULL, 'Hey! Seni görmek güzel 🌟', 'text', NULL, 'all', 'tr', 1, 2, 77, '2026-01-07 10:43:19', '2026-01-24 09:40:01'),
(4, NULL, 'Merhaba, tanışmak ister misin?', 'text', NULL, 'all', 'tr', 1, 3, 83, '2026-01-07 10:43:19', '2026-01-24 11:05:01'),
(5, NULL, 'Selam yakışıklı, nasılsın? 😍', 'text', NULL, 'male', 'tr', 1, 4, 93, '2026-01-07 10:43:19', '2026-01-24 11:35:01'),
(6, NULL, 'Merhaba güzelim, hoş geldin 💖', 'text', NULL, 'female', 'tr', 1, 5, 0, '2026-01-07 10:43:19', NULL),
(7, 1, 'Hey handsome! Nice to see you online 😉', 'text', NULL, 'male', 'en', 1, 0, 0, '2026-01-23 13:28:33', NULL),
(8, 1, 'Hi! How are you doing today?', 'text', NULL, 'male', 'en', 1, 0, 0, '2026-01-23 13:28:33', NULL),
(9, 1, 'Hello beautiful! Welcome back ✨', 'text', NULL, 'female', 'en', 1, 0, 0, '2026-01-23 13:28:33', NULL);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `welcome_settings`
--

CREATE TABLE `welcome_settings` (
  `id` int(10) UNSIGNED NOT NULL,
  `minutes_online` int(11) NOT NULL COMMENT 'Kaç dakika online olduktan sonra tetiklensin (0=yeni)',
  `min_messages` int(11) NOT NULL DEFAULT 1 COMMENT 'Minimum gönderilecek mesaj sayısı',
  `max_messages` int(11) NOT NULL DEFAULT 3 COMMENT 'Maximum gönderilecek mesaj sayısı',
  `min_interval_seconds` int(11) NOT NULL DEFAULT 30 COMMENT 'Mesajlar arası minimum bekleme (saniye)',
  `max_interval_seconds` int(11) NOT NULL DEFAULT 120 COMMENT 'Mesajlar arası maximum bekleme (saniye)',
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Aktif mi?',
  `priority` int(11) NOT NULL DEFAULT 0 COMMENT 'Öncelik sırası',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Karşılama botu ayarları - online süresine göre';

--
-- Tablo döküm verisi `welcome_settings`
--

INSERT INTO `welcome_settings` (`id`, `minutes_online`, `min_messages`, `max_messages`, `min_interval_seconds`, `max_interval_seconds`, `is_active`, `priority`, `created_at`, `updated_at`) VALUES
(1, 0, 1, 2, 30, 90, 1, 1, '2026-01-07 10:43:19', NULL),
(2, 15, 1, 3, 30, 120, 1, 2, '2026-01-07 10:43:19', NULL),
(3, 30, 2, 4, 30, 90, 1, 3, '2026-01-07 10:43:19', NULL);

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
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `bot_call_history`
--
ALTER TABLE `bot_call_history`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_id` (`customer_id`),
  ADD KEY `bot_id` (`bot_id`);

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
-- Tablo için indeksler `gift_transactions`
--
ALTER TABLE `gift_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sender` (`sender_id`),
  ADD KEY `idx_receiver` (`receiver_id`),
  ADD KEY `idx_gift` (`gift_id`),
  ADD KEY `idx_created` (`created_at`);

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
  ADD KEY `idx_created` (`created_at` DESC),
  ADD KEY `idx_user_read` (`user_id`,`is_read`),
  ADD KEY `idx_priority` (`priority`);

--
-- Tablo için indeksler `notification_settings`
--
ALTER TABLE `notification_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_user` (`user_id`);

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
-- Tablo için indeksler `reminder_logs`
--
ALTER TABLE `reminder_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_bot` (`bot_id`),
  ADD KEY `idx_setting` (`setting_id`),
  ADD KEY `idx_conversation` (`conversation_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_created` (`created_at`),
  ADD KEY `idx_customer_date` (`customer_id`,`created_at`);

--
-- Tablo için indeksler `reminder_messages`
--
ALTER TABLE `reminder_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_setting` (`setting_id`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_type` (`message_type`),
  ADD KEY `idx_gender` (`gender_target`);

--
-- Tablo için indeksler `reminder_settings`
--
ALTER TABLE `reminder_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_hours` (`hours_inactive`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_priority` (`priority`);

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
-- Tablo için indeksler `unlocked_messages`
--
ALTER TABLE `unlocked_messages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_unlock` (`user_id`,`message_id`),
  ADD KEY `message_id` (`message_id`);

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
-- Tablo için indeksler `user_blocks`
--
ALTER TABLE `user_blocks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_block` (`blocker_id`,`blocked_id`),
  ADD KEY `idx_blocker` (`blocker_id`),
  ADD KEY `idx_blocked` (`blocked_id`);

--
-- Tablo için indeksler `user_devices`
--
ALTER TABLE `user_devices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `fcm_token` (`fcm_token`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_fcm_token` (`fcm_token`),
  ADD KEY `idx_is_active` (`is_active`);

--
-- Tablo için indeksler `user_highlights`
--
ALTER TABLE `user_highlights`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_id` (`user_id`),
  ADD KEY `idx_expires_at` (`expires_at`);

--
-- Tablo için indeksler `user_media`
--
ALTER TABLE `user_media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_type` (`type`),
  ADD KEY `idx_profile_photo` (`is_profile_photo`),
  ADD KEY `idx_active` (`is_active`),
  ADD KEY `idx_is_approved` (`is_approved`),
  ADD KEY `idx_user_approved` (`user_id`,`is_approved`),
  ADD KEY `user_media_approved_by_fk` (`approved_by`);

--
-- Tablo için indeksler `user_media_views`
--
ALTER TABLE `user_media_views`
  ADD PRIMARY KEY (`id`);

--
-- Tablo için indeksler `user_profiles`
--
ALTER TABLE `user_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`);

--
-- Tablo için indeksler `user_reports`
--
ALTER TABLE `user_reports`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_report` (`reporter_id`,`reported_id`),
  ADD KEY `idx_reporter` (`reporter_id`),
  ADD KEY `idx_reported` (`reported_id`),
  ADD KEY `idx_status` (`status`);

--
-- Tablo için indeksler `user_swipes`
--
ALTER TABLE `user_swipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_swipe` (`user_id`,`target_id`),
  ADD KEY `idx_target` (`target_id`);

--
-- Tablo için indeksler `welcome_logs`
--
ALTER TABLE `welcome_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_customer` (`customer_id`),
  ADD KEY `idx_bot` (`bot_id`),
  ADD KEY `idx_created` (`created_at`),
  ADD KEY `idx_customer_date` (`customer_id`,`created_at`);

--
-- Tablo için indeksler `welcome_messages`
--
ALTER TABLE `welcome_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_setting` (`setting_id`),
  ADD KEY `idx_active` (`is_active`);

--
-- Tablo için indeksler `welcome_settings`
--
ALTER TABLE `welcome_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uk_minutes` (`minutes_online`),
  ADD KEY `idx_active` (`is_active`);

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
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=44;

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
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=96;

--
-- Tablo için AUTO_INCREMENT değeri `bot_call_history`
--
ALTER TABLE `bot_call_history`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=119;

--
-- Tablo için AUTO_INCREMENT değeri `bot_media`
--
ALTER TABLE `bot_media`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- Tablo için AUTO_INCREMENT değeri `bot_media_views`
--
ALTER TABLE `bot_media_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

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
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=39;

--
-- Tablo için AUTO_INCREMENT değeri `conversation_locks`
--
ALTER TABLE `conversation_locks`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `countries`
--
ALTER TABLE `countries`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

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
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=260;

--
-- Tablo için AUTO_INCREMENT değeri `customer_notes`
--
ALTER TABLE `customer_notes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Tablo için AUTO_INCREMENT değeri `customer_stories`
--
ALTER TABLE `customer_stories`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `districts`
--
ALTER TABLE `districts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `error_logs`
--
ALTER TABLE `error_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=78;

--
-- Tablo için AUTO_INCREMENT değeri `favorites`
--
ALTER TABLE `favorites`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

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
-- Tablo için AUTO_INCREMENT değeri `gift_transactions`
--
ALTER TABLE `gift_transactions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Tablo için AUTO_INCREMENT değeri `languages`
--
ALTER TABLE `languages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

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
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1270;

--
-- Tablo için AUTO_INCREMENT değeri `message_queue`
--
ALTER TABLE `message_queue`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=340;

--
-- Tablo için AUTO_INCREMENT değeri `notification_settings`
--
ALTER TABLE `notification_settings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `purchases`
--
ALTER TABLE `purchases`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Tablo için AUTO_INCREMENT değeri `push_tokens`
--
ALTER TABLE `push_tokens`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Tablo için AUTO_INCREMENT değeri `refresh_tokens`
--
ALTER TABLE `refresh_tokens`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=102;

--
-- Tablo için AUTO_INCREMENT değeri `reminder_logs`
--
ALTER TABLE `reminder_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=685;

--
-- Tablo için AUTO_INCREMENT değeri `reminder_messages`
--
ALTER TABLE `reminder_messages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Tablo için AUTO_INCREMENT değeri `reminder_settings`
--
ALTER TABLE `reminder_settings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Tablo için AUTO_INCREMENT değeri `sent_gifts`
--
ALTER TABLE `sent_gifts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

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
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=54;

--
-- Tablo için AUTO_INCREMENT değeri `translations`
--
ALTER TABLE `translations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1274;

--
-- Tablo için AUTO_INCREMENT değeri `unlocked_messages`
--
ALTER TABLE `unlocked_messages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Tablo için AUTO_INCREMENT değeri `user_blocks`
--
ALTER TABLE `user_blocks`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `user_devices`
--
ALTER TABLE `user_devices`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Tablo için AUTO_INCREMENT değeri `user_highlights`
--
ALTER TABLE `user_highlights`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Tablo için AUTO_INCREMENT değeri `user_media`
--
ALTER TABLE `user_media`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- Tablo için AUTO_INCREMENT değeri `user_media_views`
--
ALTER TABLE `user_media_views`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=119;

--
-- Tablo için AUTO_INCREMENT değeri `user_profiles`
--
ALTER TABLE `user_profiles`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=25;

--
-- Tablo için AUTO_INCREMENT değeri `user_reports`
--
ALTER TABLE `user_reports`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Tablo için AUTO_INCREMENT değeri `user_swipes`
--
ALTER TABLE `user_swipes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- Tablo için AUTO_INCREMENT değeri `welcome_logs`
--
ALTER TABLE `welcome_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=407;

--
-- Tablo için AUTO_INCREMENT değeri `welcome_messages`
--
ALTER TABLE `welcome_messages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- Tablo için AUTO_INCREMENT değeri `welcome_settings`
--
ALTER TABLE `welcome_settings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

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

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_admin_performance_summary`  AS SELECT `u`.`id` AS `admin_id`, `u`.`nickname` AS `nickname`, coalesce(sum(case when `ap`.`date` = curdate() then `ap`.`credits_earned` end),0) AS `today_credits`, coalesce(sum(case when `ap`.`date` >= curdate() - interval 7 day then `ap`.`credits_earned` end),0) AS `week_credits`, coalesce(sum(case when `ap`.`date` >= curdate() - interval 30 day then `ap`.`credits_earned` end),0) AS `month_credits`, coalesce(sum(`ap`.`credits_earned`),0) AS `total_credits` FROM (`users` `u` left join `admin_performance` `ap` on(`u`.`id` = `ap`.`admin_id`)) WHERE `u`.`type` in ('admin','superadmin') GROUP BY `u`.`id`, `u`.`nickname` ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_daily_stats`
--
DROP TABLE IF EXISTS `v_daily_stats`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_daily_stats`  AS SELECT cast(`users`.`created_at` as date) AS `date`, count(case when `users`.`type` = 'customer' then 1 end) AS `new_customers`, count(case when `users`.`type` = 'bot' then 1 end) AS `new_bots` FROM `users` WHERE `users`.`created_at` >= curdate() - interval 30 day GROUP BY cast(`users`.`created_at` as date) ORDER BY cast(`users`.`created_at` as date) DESC ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_settings_categories`
--
DROP TABLE IF EXISTS `v_settings_categories`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_settings_categories`  AS SELECT DISTINCT `system_settings`.`category` AS `category`, CASE `category_label` WHEN 'message_send_costs' THEN 'Mesaj Gönderim Maliyetleri' WHEN 'message_read_costs' THEN 'Mesaj Okuma Maliyetleri' WHEN 'call_costs' THEN 'Arama Maliyetleri' WHEN 'profile_costs' THEN 'Profil Maliyetleri' WHEN 'social_costs' THEN 'Sosyal Etkileşim Maliyetleri' WHEN 'gift_costs' THEN 'Hediye Ayarları' WHEN 'ad_settings' THEN 'Reklam Ayarları' WHEN 'bonus_settings' THEN 'Bonus Ayarları' WHEN 'general' THEN 'Genel Ayarlar' ELSE `system_settings`.`category` AS `end` END FROM `system_settings` ORDER BY CASE `system_settings`.`category` WHEN 'message_send_costs' THEN 1 WHEN 'message_read_costs' THEN 2 WHEN 'call_costs' THEN 3 WHEN 'profile_costs' THEN 4 WHEN 'social_costs' THEN 5 WHEN 'gift_costs' THEN 6 WHEN 'ad_settings' THEN 7 WHEN 'bonus_settings' THEN 8 WHEN 'general' THEN 9 ELSE 99 END ASC ;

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
-- Tablo kısıtlamaları `notification_settings`
--
ALTER TABLE `notification_settings`
  ADD CONSTRAINT `notification_settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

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
-- Tablo kısıtlamaları `reminder_messages`
--
ALTER TABLE `reminder_messages`
  ADD CONSTRAINT `reminder_messages_ibfk_1` FOREIGN KEY (`setting_id`) REFERENCES `reminder_settings` (`id`) ON DELETE SET NULL;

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
-- Tablo kısıtlamaları `unlocked_messages`
--
ALTER TABLE `unlocked_messages`
  ADD CONSTRAINT `unlocked_messages_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `unlocked_messages_ibfk_2` FOREIGN KEY (`message_id`) REFERENCES `messages` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_ibfk_1` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `users_ibfk_2` FOREIGN KEY (`city_id`) REFERENCES `cities` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `users_ibfk_3` FOREIGN KEY (`district_id`) REFERENCES `districts` (`id`) ON DELETE SET NULL;

--
-- Tablo kısıtlamaları `user_devices`
--
ALTER TABLE `user_devices`
  ADD CONSTRAINT `user_devices_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Tablo kısıtlamaları `user_media`
--
ALTER TABLE `user_media`
  ADD CONSTRAINT `user_media_approved_by_fk` FOREIGN KEY (`approved_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `user_media_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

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
-- Tablo kısıtlamaları `welcome_messages`
--
ALTER TABLE `welcome_messages`
  ADD CONSTRAINT `welcome_messages_ibfk_1` FOREIGN KEY (`setting_id`) REFERENCES `welcome_settings` (`id`) ON DELETE SET NULL;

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
