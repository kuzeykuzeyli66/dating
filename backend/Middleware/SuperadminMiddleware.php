<?php
/**
 * DatingTP - Superadmin Middleware
 */

namespace App\Middleware;

use App\Core\Request;
use App\Core\Response;

class SuperadminMiddleware
{
    /**
     * Handle superadmin authorization
     */
    public function handle(Request $request): ?Response
    {
        $user = $request->getUser();

        if (!$user) {
            return Response::unauthorized('Authentication required');
        }

        if ($user['type'] !== 'superadmin') {
            return Response::forbidden('Superadmin access required');
        }

        return null;
    }
}
