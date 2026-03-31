<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class DesktopApiMiddleware
{
    /**
     * Solo permite acceso desde la app de escritorio Electron (localhost)
     * o desde un entorno de desarrollo local.
     */
    public function handle(Request $request, Closure $next): Response
    {
        $ip = $request->ip();
        $userAgent = $request->header('User-Agent', '');
        $isLocalhost = in_array($ip, ['127.0.0.1', '::1', 'localhost']);
        $isElectron = str_contains($userAgent, 'Electron');
        $isDevEnv = app()->environment('local', 'development');

        // Permitir solo si viene de localhost (Electron embebido) o entorno dev
        if (!$isLocalhost && !$isElectron && !$isDevEnv) {
            return response()->json([
                'success' => false,
                'message' => 'Acceso no autorizado. Esta API es solo para la aplicación de escritorio.',
            ], 403);
        }

        $response = $next($request);

        // Headers CORS para Electron
        $response->headers->set('Access-Control-Allow-Origin', 'http://127.0.0.1:' . ($request->getPort() ?? '8080'));
        $response->headers->set('Access-Control-Allow-Credentials', 'true');
        $response->headers->set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
        $response->headers->set('Access-Control-Allow-Headers', 'Content-Type, X-Requested-With, X-CSRF-TOKEN');

        return $response;
    }
}
