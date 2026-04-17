<?php
/**
 * DatingTP - Authentication Middleware
 */

namespace App\Middleware;

use App\Core\Request;
use App\Core\Response;
use App\Core\Database;
use App\Services\JWTService;

class AuthMiddleware
{
    /**
     * Handle authentication
     */
    public function handle(Request $request): ?Response
    {
        $token = $request->getBearerToken();

        if (!$token) {
            return Response::unauthorized('Access token is required');
        }

        $jwtService = new JWTService();
        $user = $jwtService->validateAccessToken($token);

        if (!$user) {
            return Response::unauthorized('Invalid or expired access token');
        }

        // Get full user data from database
        $db = Database::getInstance();
        $stmt = $db->query(
            "SELECT u.*, up.profile_photo 
             FROM users u 
             LEFT JOIN user_profiles up ON u.id = up.user_id 
             WHERE u.id = ? AND u.deleted_at IS NULL",
            [$user['id']]
        );

        $fullUser = $stmt->fetch();

        if (!$fullUser) {
            return Response::unauthorized('User not found');
        }

        if ($fullUser['is_banned']) {
            return Response::forbidden('Your account has been banned');
        }

        // Update last online
        $db->query(
            "UPDATE users SET is_online = 1, last_online_at = NOW() WHERE id = ?",
            [$user['id']]
        );

        // Set user in request
        $request->setUser($fullUser);

        return null; // Continue to next middleware/handler
    }
}
