<?php
/**
 * DatingTP - API Entry Point
 * 
 * All API requests should be routed through this file.
 * URL: /api/v1/*
 */

// Error reporting (disable in production)
error_reporting(E_ALL);
ini_set('display_errors', '0');
ini_set('log_errors', '1');

// Fix: Apache CGI/FastCGI strips Authorization header
// Method 1: Check REDIRECT_HTTP_AUTHORIZATION (from mod_rewrite [E=] flag)
if (!isset($_SERVER['HTTP_AUTHORIZATION']) && isset($_SERVER['REDIRECT_HTTP_AUTHORIZATION'])) {
    $_SERVER['HTTP_AUTHORIZATION'] = $_SERVER['REDIRECT_HTTP_AUTHORIZATION'];
}
// Method 2: Recover from apache_request_headers() or getallheaders()
if (!isset($_SERVER['HTTP_AUTHORIZATION'])) {
    if (function_exists('apache_request_headers')) {
        $headers = apache_request_headers();
        if (isset($headers['Authorization'])) {
            $_SERVER['HTTP_AUTHORIZATION'] = $headers['Authorization'];
        } elseif (isset($headers['authorization'])) {
            $_SERVER['HTTP_AUTHORIZATION'] = $headers['authorization'];
        }
    }
    if (!isset($_SERVER['HTTP_AUTHORIZATION']) && function_exists('getallheaders')) {
        $headers = getallheaders();
        if (isset($headers['Authorization'])) {
            $_SERVER['HTTP_AUTHORIZATION'] = $headers['Authorization'];
        } elseif (isset($headers['authorization'])) {
            $_SERVER['HTTP_AUTHORIZATION'] = $headers['authorization'];
        }
    }
}

// Set timezone
date_default_timezone_set('Europe/Istanbul');

// Load environment variables
$envFile = __DIR__ . '/.env';
if (file_exists($envFile)) {
    $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    foreach ($lines as $line) {
        if (strpos(trim($line), '#') === 0) {
            continue;
        }
        if (strpos($line, '=') !== false) {
            [$name, $value] = explode('=', $line, 2);
            $_ENV[trim($name)] = trim($value);
            putenv(trim($name) . '=' . trim($value));
        }
    }
}

// Autoload (backend klasöründe - 2 dizin yukarıda)
require_once __DIR__ . '/../../autoload.php';

use App\Core\Request;
use App\Core\Response;

// Global exception handler
set_exception_handler(function (Throwable $e) {
    $config = require __DIR__ . '/../../config/app.php';

    // Log error
    try {
        $db = \App\Core\Database::getInstance();
        $db->query(
            "INSERT INTO error_logs (level, message, context, file, line, trace) VALUES (?, ?, ?, ?, ?, ?)",
            [
                'error',
                $e->getMessage(),
                json_encode(['code' => $e->getCode()]),
                $e->getFile(),
                $e->getLine(),
                $e->getTraceAsString(),
            ]
        );
    } catch (\Exception $logError) {
        error_log('Failed to log error: ' . $logError->getMessage());
    }

    $response = [
        'success' => false,
        'message' => 'An unexpected error occurred: ' . $e->getMessage(), // Mesajı buraya ekledik
    ];

    // DEBUG: Her zaman detay göster
    if (true) {
        $response['error'] = [
            'message' => $e->getMessage(),
            'file' => $e->getFile(),
            'line' => $e->getLine(),
            'trace' => explode("\n", $e->getTraceAsString()),
        ];
    }

    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($response, JSON_UNESCAPED_UNICODE);
    exit;
});

// Create request
$request = new Request();

// Load routes
$router = require __DIR__ . '/../../routes/api.php';

// Dispatch request
$response = $router->dispatch($request);

// Send response
$response->send();
