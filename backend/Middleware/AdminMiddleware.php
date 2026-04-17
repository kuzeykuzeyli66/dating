<?php
/**
 * DatingTP - Admin Middleware
 */

namespace App\Middleware;

use App\Core\Request;
use App\Core\Response;

class AdminMiddleware
{
    /**
     * Handle admin authorization
     */
    public function handle(Request $request): ?Response
    {
        $user = $request->getUser();

        if (!$user) {
            return Response::unauthorized('Authentication required');
        }

        if (!in_array($user['type'], ['admin', 'superadmin'])) {
            return Response::forbidden('Admin access required');
        }

        return null;
    }
}
