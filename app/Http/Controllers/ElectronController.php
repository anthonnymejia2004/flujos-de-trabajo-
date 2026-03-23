<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;

class ElectronController extends Controller
{
    /**
     * Obtener token CSRF simple para Electron
     */
    public function getCsrfToken(Request $request)
    {
        $token = csrf_token();
        
        return response()->json([
            'token' => $token,
            'timestamp' => now()->toISOString()
        ]);
    }
    
    /**
     * Verificar estado básico de la aplicación
     */
    public function getStatus()
    {
        return response()->json([
            'status' => 'ok',
            'app_name' => config('app.name'),
            'timestamp' => now()->toISOString()
        ]);
    }
}