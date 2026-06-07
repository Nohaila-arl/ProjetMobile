<?php

use Illuminate\Support\Facades\Route;

// Controllers
use App\Http\Controllers\LieuController;
use App\Http\Controllers\BlocController;
use App\Http\Controllers\EtageController;
use App\Http\Controllers\SalleController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\EventController;
use App\Http\Controllers\ReservationController;

/*
|--------------------------------------------------------------------------
| ROUTES PUBLIQUES
|--------------------------------------------------------------------------
*/

// Auth
Route::post('/login', [AuthController::class, 'login']);
Route::post('/register', [AuthController::class, 'register']);

// Images événements (public)
Route::get('/events/images/{filename}', [EventController::class, 'showImage'])
    ->where('filename', '[^/]+');

// ─── LIEUX ─────────────────────────────
Route::get('/lieux', [LieuController::class, 'index']);
Route::get('/lieux/{id}', [LieuController::class, 'show']);
Route::post('/lieux', [LieuController::class, 'store']);
Route::put('/lieux/{id}', [LieuController::class, 'update']);
Route::delete('/lieux/{id}', [LieuController::class, 'destroy']);
Route::get('/lieux/{id}/enfants', [LieuController::class, 'enfants']);

// ─── BLOCS ─────────────────────────────
Route::get('/blocs', [BlocController::class, 'index']);
Route::get('/blocs/{id}', [BlocController::class, 'show']);
Route::post('/blocs', [BlocController::class, 'store']);
Route::put('/blocs/{id}', [BlocController::class, 'update']);
Route::delete('/blocs/{id}', [BlocController::class, 'destroy']);
Route::get('/blocs/{id}/etages', [BlocController::class, 'etages']);

// ─── ETAGES ────────────────────────────
Route::get('/etages/{id}', [EtageController::class, 'show']);
Route::get('/etages/{id}/salles', [EtageController::class, 'salles']);
Route::post('/etages', [EtageController::class, 'store']);
Route::put('/etages/{id}', [EtageController::class, 'update']);
Route::delete('/etages/{id}', [EtageController::class, 'destroy']);

// ─── SALLES ────────────────────────────
Route::get('/salles', [SalleController::class, 'index']);
Route::get('/salles/{id}', [SalleController::class, 'show']);
Route::post('/salles', [SalleController::class, 'store']);
Route::put('/salles/{id}', [SalleController::class, 'update']);
Route::delete('/salles/{id}', [SalleController::class, 'destroy']);

// TEST MAP
Route::get('/map', function () {
    return \App\Models\Bloc::with('etages.salles')->get();
});

/*
|--------------------------------------------------------------------------
| ROUTES PROTÉGÉES (AUTH)
|--------------------------------------------------------------------------
*/

Route::middleware('auth:api')->group(function () {

    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Reservations
    Route::post('/reservations', [ReservationController::class, 'store']);
    Route::get('/reservations/mes', [ReservationController::class, 'mesReservations']);
    Route::get('/reservations/{id}', [ReservationController::class, 'show']);
    Route::get('/reservations', [ReservationController::class, 'index']);
    Route::put('/reservations/{id}/statut', [ReservationController::class, 'changerStatut']);

    // Events
    Route::get('/events', [EventController::class, 'index']);
    Route::get('/events/my-registrations', [EventController::class, 'myRegistrations']);
    Route::get('/events/{id}', [EventController::class, 'show']);
    Route::post('/events/{id}/register', [EventController::class, 'register']);
    Route::delete('/events/{id}/register', [EventController::class, 'unregister']);
    Route::get('/events/{id}/stats', [EventController::class, 'stats']);
    /*
    |--------------------------------------------------------------------------
    | ADMIN
    |--------------------------------------------------------------------------
    */
    Route::middleware('admin')->group(function () {
        Route::post('/events', [EventController::class, 'store']);
        Route::put('/events/{id}', [EventController::class, 'update']);
        Route::delete('/events/{id}', [EventController::class, 'destroy']);
        Route::get('/events/{id}/registrations', [EventController::class, 'registrations']);
        Route::get('/events/{id}/stats', [EventController::class, 'stats']);
    });
});