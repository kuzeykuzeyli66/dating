<?php
/**
 * DatingTP - Admin Auth Check
 */
session_start();

if (!isset($_SESSION['admin_id'])) {
    header('Location: index.php');
    exit;
}

require_once __DIR__ . '/../autoload.php';

use App\Core\Database;

$db = Database::getInstance();
$adminId = $_SESSION['admin_id'];
$adminNickname = $_SESSION['admin_nickname'];
$adminType = $_SESSION['admin_type'];
