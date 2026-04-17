<?php
/**
 * DatingTP - User Model
 */

namespace App\Models;

use App\Core\Database;

class User extends BaseModel
{
    protected static string $table = 'users';

    protected static array $fillable = [
        'type',
        'email',
        'password_hash',
        'google_id',
        'apple_id',
        'gender',
        'nickname',
        'country_id',
        'city_id',
        'district_id',
        'credits',
        'is_online',
        'is_verified',
        'is_banned',
        'ban_reason',
        'last_online_at',
        'email_verified_at',
        'email_verification_token',
        'email_verification_expires_at',
        'password_reset_token',
        'password_reset_expires_at',
        'language_code',
    ];

    protected static array $hidden = [
        'password_hash',
        'email_verification_token',
        'password_reset_token',
        'email_verification_expires_at',
        'password_reset_expires_at',
    ];

    /**
     * Find user by email
     */
    public static function findByEmail(string $email): ?self
    {
        return self::findBy('email', $email);
    }

    /**
     * Find user by nickname
     */
    public static function findByNickname(string $nickname): ?self
    {
        return self::findBy('nickname', $nickname);
    }

    /**
     * Find user by Google ID
     */
    public static function findByGoogleId(string $googleId): ?self
    {
        return self::findBy('google_id', $googleId);
    }

    /**
     * Find user by Apple ID
     */
    public static function findByAppleId(string $appleId): ?self
    {
        return self::findBy('apple_id', $appleId);
    }

    /**
     * Create new customer with profile
     */
    public static function createCustomer(array $data): self
    {
        $db = self::db();
        $db->beginTransaction();

        try {
            // Create user
            $stmt = $db->query(
                "INSERT INTO users (type, email, password_hash, gender, nickname, country_id, city_id, district_id, credits) 
                 VALUES ('customer', ?, ?, ?, ?, ?, ?, ?, ?)",
                [
                    $data['email'],
                    $data['password_hash'],
                    $data['gender'],
                    $data['nickname'],
                    $data['country_id'] ?? null,
                    $data['city_id'] ?? null,
                    $data['district_id'] ?? null,
                    $data['credits'] ?? 0,
                ]
            );

            $userId = $db->lastInsertId();

            // Create empty profile
            $db->query(
                "INSERT INTO user_profiles (user_id) VALUES (?)",
                [$userId]
            );

            $db->commit();

            return self::find((int) $userId);

        } catch (\Exception $e) {
            $db->rollback();
            throw $e;
        }
    }

    /**
     * Create OAuth user (Google/Apple)
     */
    public static function createOAuthUser(array $data): self
    {
        $db = self::db();
        $db->beginTransaction();

        try {
            $columns = ['type', 'gender', 'nickname', 'credits'];
            $values = ['customer', $data['gender'], $data['nickname'], $data['credits'] ?? 0];
            $placeholders = ['?', '?', '?', '?'];

            if (!empty($data['email'])) {
                $columns[] = 'email';
                $values[] = $data['email'];
                $placeholders[] = '?';
            }

            if (!empty($data['google_id'])) {
                $columns[] = 'google_id';
                $values[] = $data['google_id'];
                $placeholders[] = '?';
            }

            if (!empty($data['apple_id'])) {
                $columns[] = 'apple_id';
                $values[] = $data['apple_id'];
                $placeholders[] = '?';
            }

            if (!empty($data['country_id'])) {
                $columns[] = 'country_id';
                $values[] = $data['country_id'];
                $placeholders[] = '?';
            }

            if (!empty($data['city_id'])) {
                $columns[] = 'city_id';
                $values[] = $data['city_id'];
                $placeholders[] = '?';
            }

            if (!empty($data['district_id'])) {
                $columns[] = 'district_id';
                $values[] = $data['district_id'];
                $placeholders[] = '?';
            }

            $sql = "INSERT INTO users (" . implode(', ', $columns) . ") VALUES (" . implode(', ', $placeholders) . ")";
            $db->query($sql, $values);

            $userId = $db->lastInsertId();

            // Create empty profile
            $db->query("INSERT INTO user_profiles (user_id) VALUES (?)", [$userId]);

            $db->commit();

            return self::find((int) $userId);

        } catch (\Exception $e) {
            $db->rollback();
            throw $e;
        }
    }

    /**
     * Verify password
     */
    public function verifyPassword(string $password): bool
    {
        return password_verify($password, $this->password_hash ?? '');
    }

    /**
     * Update password
     */
    public function updatePassword(string $newPassword): bool
    {
        $hash = password_hash($newPassword, PASSWORD_BCRYPT, ['cost' => 12]);

        self::db()->query(
            "UPDATE users SET password_hash = ?, password_reset_token = NULL, password_reset_expires_at = NULL WHERE id = ?",
            [$hash, $this->id]
        );

        $this->attributes['password_hash'] = $hash;

        return true;
    }

    /**
     * Generate password reset token
     */
    public function generatePasswordResetToken(): string
    {
        $token = bin2hex(random_bytes(32));
        $expiresAt = date('Y-m-d H:i:s', strtotime('+1 hour'));

        self::db()->query(
            "UPDATE users SET password_reset_token = ?, password_reset_expires_at = ? WHERE id = ?",
            [$token, $expiresAt, $this->id]
        );

        $this->attributes['password_reset_token'] = $token;
        $this->attributes['password_reset_expires_at'] = $expiresAt;

        return $token;
    }

    /**
     * Find by password reset token
     */
    public static function findByPasswordResetToken(string $token): ?self
    {
        $stmt = self::db()->query(
            "SELECT * FROM users WHERE password_reset_token = ? AND password_reset_expires_at > NOW() AND deleted_at IS NULL",
            [$token]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return null;
        }

        $model = new self($row);
        $model->exists = true;
        return $model;
    }

    /**
     * Generate email verification token
     */
    public function generateEmailVerificationToken(): string
    {
        $token = bin2hex(random_bytes(32));
        $expiresAt = date('Y-m-d H:i:s', strtotime('+24 hours'));

        self::db()->query(
            "UPDATE users SET email_verification_token = ?, email_verification_expires_at = ? WHERE id = ?",
            [$token, $expiresAt, $this->id]
        );

        return $token;
    }

    /**
     * Verify email
     */
    public static function verifyEmail(string $token): ?self
    {
        $stmt = self::db()->query(
            "SELECT * FROM users WHERE email_verification_token = ? AND email_verification_expires_at > NOW() AND deleted_at IS NULL",
            [$token]
        );

        $row = $stmt->fetch();

        if (!$row) {
            return null;
        }

        self::db()->query(
            "UPDATE users SET is_verified = 1, email_verified_at = NOW(), email_verification_token = NULL WHERE id = ?",
            [$row['id']]
        );

        $model = new self($row);
        $model->exists = true;
        $model->attributes['is_verified'] = 1;

        return $model;
    }

    /**
     * Add credits to user
     */
    public function addCredits(int $amount, string $action, string $type = 'earn', int $referenceId = null): bool
    {
        $db = self::db();
        $db->beginTransaction();

        try {
            // Update credits
            $db->query(
                "UPDATE users SET credits = credits + ? WHERE id = ?",
                [$amount, $this->id]
            );

            // Get new balance
            $stmt = $db->query("SELECT credits FROM users WHERE id = ?", [$this->id]);
            $newBalance = $stmt->fetch()['credits'];

            // Record transaction
            $db->query(
                "INSERT INTO credit_transactions (user_id, amount, balance_after, type, action, reference_id) 
                 VALUES (?, ?, ?, ?, ?, ?)",
                [$this->id, $amount, $newBalance, $type, $action, $referenceId]
            );

            $db->commit();

            $this->attributes['credits'] = $newBalance;

            return true;

        } catch (\Exception $e) {
            $db->rollback();
            throw $e;
        }
    }

    /**
     * Spend credits
     */
    public function spendCredits(int $amount, string $action, int $referenceId = null): bool
    {
        if ($this->credits < $amount) {
            return false;
        }

        $db = self::db();

        // Update credits
        $db->query(
            "UPDATE users SET credits = credits - ? WHERE id = ? AND credits >= ?",
            [$amount, $this->id, $amount]
        );

        // Get new balance
        $stmt = $db->query("SELECT credits FROM users WHERE id = ?", [$this->id]);
        $newBalance = $stmt->fetch()['credits'];

        // Record transaction
        $db->query(
            "INSERT INTO credit_transactions (user_id, amount, balance_after, type, action, reference_id, created_at) 
             VALUES (?, ?, ?, 'spend', ?, ?, NOW())",
            [$this->id, -$amount, $newBalance, $action, $referenceId]
        );

        $this->attributes['credits'] = $newBalance;

        return true;
    }

    /**
     * Get user profile
     */
    public function getProfile(): ?array
    {
        $stmt = self::db()->query(
            "SELECT * FROM user_profiles WHERE user_id = ?",
            [$this->id]
        );

        return $stmt->fetch() ?: null;
    }

    /**
     * Get user with profile data
     */
    public function toArrayWithProfile(): array
    {
        $data = $this->toArray();
        $profile = $this->getProfile();

        if ($profile) {
            unset($profile['id'], $profile['user_id']);
            $data['profile'] = $profile;
        }

        return $data;
    }

    /**
     * Check if user is admin
     */
    public function isAdmin(): bool
    {
        return in_array($this->type, ['admin', 'superadmin']);
    }

    /**
     * Check if user is superadmin
     */
    public function isSuperadmin(): bool
    {
        return $this->type === 'superadmin';
    }

    /**
     * Check if user is bot
     */
    public function isBot(): bool
    {
        return $this->type === 'bot';
    }

    /**
     * Check if user is customer
     */
    public function isCustomer(): bool
    {
        return $this->type === 'customer';
    }
}
