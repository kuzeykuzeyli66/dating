<?php
/**
 * DatingTP - JWT Service
 */

namespace App\Services;

use App\Core\Database;

class JWTService
{
    /** @var string */
    private $secret;
    /** @var string */
    private $algorithm;
    /** @var int */
    private $accessTokenTTL;
    /** @var int */
    private $refreshTokenTTL;
    /** @var string */
    private $issuer;

    public function __construct()
    {
        $config = require __DIR__ . '/../config/app.php';
        $jwt = $config['jwt'];

        $this->secret = $jwt['secret'];
        $this->algorithm = $jwt['algorithm'];
        $this->accessTokenTTL = $jwt['access_token_ttl'];
        $this->refreshTokenTTL = $jwt['refresh_token_ttl'];
        $this->issuer = $jwt['issuer'];
    }

    /**
     * Generate access token
     */
    public function generateAccessToken(array $user): string
    {
        $payload = [
            'iss' => $this->issuer,
            'sub' => $user['id'],
            'iat' => time(),
            'exp' => time() + $this->accessTokenTTL,
            'type' => 'access',
            'user' => [
                'id' => $user['id'],
                'type' => $user['type'],
                'nickname' => $user['nickname'],
                'email' => $user['email'] ?? null,
            ],
        ];

        return $this->encode($payload);
    }

    /**
     * Generate refresh token
     */
    public function generateRefreshToken(array $user, string $deviceInfo = null, string $ipAddress = null): string
    {
        $token = bin2hex(random_bytes(32));
        $expiresAt = date('Y-m-d H:i:s', time() + $this->refreshTokenTTL);

        $db = Database::getInstance();
        $db->query(
            "INSERT INTO refresh_tokens (user_id, token, device_info, ip_address, expires_at) 
             VALUES (?, ?, ?, ?, ?)",
            [$user['id'], $token, $deviceInfo, $ipAddress, $expiresAt]
        );

        return $token;
    }

    /**
     * Validate access token
     */
    public function validateAccessToken(string $token): ?array
    {
        $payload = $this->decode($token);

        if (!$payload) {
            return null;
        }

        if ($payload['type'] !== 'access') {
            return null;
        }

        if ($payload['exp'] < time()) {
            return null;
        }

        return $payload['user'];
    }

    /**
     * Validate refresh token
     */
    public function validateRefreshToken(string $token): ?array
    {
        $db = Database::getInstance();

        $stmt = $db->query(
            "SELECT rt.*, u.* FROM refresh_tokens rt
             JOIN users u ON rt.user_id = u.id
             WHERE rt.token = ? AND rt.expires_at > NOW() AND u.deleted_at IS NULL AND u.is_banned = 0",
            [$token]
        );

        $result = $stmt->fetch();

        if (!$result) {
            return null;
        }

        return [
            'id' => $result['user_id'],
            'type' => $result['type'],
            'nickname' => $result['nickname'],
            'email' => $result['email'],
        ];
    }

    /**
     * Revoke refresh token
     */
    public function revokeRefreshToken(string $token): bool
    {
        $db = Database::getInstance();
        $stmt = $db->query("DELETE FROM refresh_tokens WHERE token = ?", [$token]);
        return $stmt->rowCount() > 0;
    }

    /**
     * Revoke all user refresh tokens
     */
    public function revokeAllUserTokens(int $userId): bool
    {
        $db = Database::getInstance();
        $stmt = $db->query("DELETE FROM refresh_tokens WHERE user_id = ?", [$userId]);
        return $stmt->rowCount() > 0;
    }

    /**
     * Cleanup expired tokens
     */
    public function cleanupExpiredTokens(): int
    {
        $db = Database::getInstance();
        $stmt = $db->query("DELETE FROM refresh_tokens WHERE expires_at < NOW()");
        return $stmt->rowCount();
    }

    /**
     * Encode JWT
     */
    private function encode(array $payload): string
    {
        $header = $this->base64UrlEncode(json_encode([
            'typ' => 'JWT',
            'alg' => $this->algorithm,
        ]));

        $payload = $this->base64UrlEncode(json_encode($payload));

        $signature = $this->sign("$header.$payload");

        return "$header.$payload.$signature";
    }

    /**
     * Decode JWT
     */
    private function decode(string $token): ?array
    {
        $parts = explode('.', $token);

        if (count($parts) !== 3) {
            return null;
        }

        [$header, $payload, $signature] = $parts;

        // Verify signature
        $expectedSignature = $this->sign("$header.$payload");

        if (!hash_equals($expectedSignature, $signature)) {
            return null;
        }

        $payload = json_decode($this->base64UrlDecode($payload), true);

        if (!$payload) {
            return null;
        }

        return $payload;
    }

    /**
     * Sign data
     */
    private function sign(string $data): string
    {
        return $this->base64UrlEncode(
            hash_hmac('sha256', $data, $this->secret, true)
        );
    }

    /**
     * Base64 URL encode
     */
    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }

    /**
     * Base64 URL decode
     */
    private function base64UrlDecode(string $data): string
    {
        return base64_decode(strtr($data, '-_', '+/'));
    }
}
