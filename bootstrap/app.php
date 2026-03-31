<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

$app = Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Middleware para aplicación de escritorio - TEMPORALMENTE DESHABILITADO
        // $middleware->web(append: [
        //     \App\Http\Middleware\ElectronMiddleware::class,
        // ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Manejar error 419 (CSRF Token Mismatch / Page Expired)
        $exceptions->render(function (\Illuminate\Session\TokenMismatchException $e, $request) {
            if ($request->expectsJson()) {
                return response()->json([
                    'message' => 'Tu sesión ha expirado. Por favor, recarga la página.',
                    'error' => 'token_mismatch'
                ], 419);
            }
            
            return redirect()->route('login')
                ->with('error', 'Tu sesión ha expirado. Por favor, inicia sesión nuevamente.')
                ->withInput($request->except('password', '_token'));
        });
    })->create();

$storagePath = $_SERVER['APP_STORAGE_PATH'] ?? $_ENV['APP_STORAGE_PATH'] ?? getenv('APP_STORAGE_PATH');
if ($storagePath) {
    $app->useStoragePath($storagePath);
}
$envPath = $_SERVER['APP_ENV_PATH'] ?? $_ENV['APP_ENV_PATH'] ?? getenv('APP_ENV_PATH');
if ($envPath) {
    $app->useEnvironmentPath(dirname($envPath));
}
$bootstrapPath = $_SERVER['APP_BOOTSTRAP_PATH'] ?? $_ENV['APP_BOOTSTRAP_PATH'] ?? getenv('APP_BOOTSTRAP_PATH');
if ($bootstrapPath) {
    $app->useBootstrapPath($bootstrapPath);
}

return $app;
