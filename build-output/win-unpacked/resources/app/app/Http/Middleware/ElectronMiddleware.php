<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class ElectronMiddleware
{
    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next): Response
    {
        // Detectar si la request viene de Electron
        $userAgent = $request->header('User-Agent', '');
        $isElectron = str_contains($userAgent, 'Electron') || 
                     env('DESKTOP_MODE', false);

        if ($isElectron) {
            // Configuración básica para Electron
            $request->headers->set('X-Desktop-App', 'true');
        }

        $response = $next($request);

        if ($isElectron) {
            // Headers básicos para Electron
            $response->headers->set('Access-Control-Allow-Origin', 'http://127.0.0.1:8000');
            $response->headers->set('Access-Control-Allow-Credentials', 'true');
        }

        return $response;
    }
}