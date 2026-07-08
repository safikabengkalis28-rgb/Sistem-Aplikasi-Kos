<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\RoomController;
use App\Http\Controllers\BookingController;
use App\Http\Controllers\PaymentController;

// Public routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Serve files with CORS for Flutter Web
Route::get('/files/{path}', function ($path) {
    $filePath = storage_path('app/public/' . $path);
    if (!file_exists($filePath)) {
        abort(404);
    }
    return response()->file($filePath);
})->where('path', '.*');

// Protected routes (Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    
    // User profile
    Route::get('/user', function (Request $request) {
        return response()->json([
            'user' => new \App\Http\Resources\UserResource($request->user())
        ]);
    });

    // Rooms (All authenticated users can read, admin gets all, tenant gets available)
    Route::get('/rooms', [RoomController::class, 'index']);
    Route::get('/rooms/{room}', [RoomController::class, 'show']);

    // Bookings (Tenants can book, both can view own/all)
    Route::get('/bookings', [BookingController::class, 'index']);
    Route::post('/bookings', [BookingController::class, 'store'])->middleware('role:tenant');

    // Payments (Tenants can view and upload proof, both can view own/all)
    Route::get('/payments', [PaymentController::class, 'index']);
    Route::post('/payments/{id}/confirm', [PaymentController::class, 'uploadProof']);

    // Admin-only routes
    Route::middleware('role:admin')->group(function () {
        // Room CRUD
        Route::post('/rooms', [RoomController::class, 'store']);
        Route::put('/rooms/{id}', [RoomController::class, 'update']);
        Route::delete('/rooms/{id}', [RoomController::class, 'destroy']);

        // Booking confirmation/rejection
        Route::put('/bookings/{id}/confirm', [BookingController::class, 'confirm']);
        Route::put('/bookings/{id}/reject', [BookingController::class, 'reject']);

        // Payment verification & manual bill generation
        Route::put('/payments/{id}/verify', [PaymentController::class, 'verifyPayment']);
        Route::post('/payments/generate', [PaymentController::class, 'generateMonthlyBills']);

        // Dashboard Stats
        Route::get('/dashboard', [\App\Http\Controllers\DashboardController::class, 'index']);
    });
});
