<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\TransactionController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\ReportController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// PASTIKAN KODE INI ADA DI DALAM FILE routes/api.php
Route::get('/products', [ProductController::class, 'index']);
Route::post('/products', [ProductController::class, 'store']);
Route::post('/transactions', [TransactionController::class, 'store']); 
Route::get('/products/{product}', [ProductController::class, 'show']);
Route::put('/products/{product}', [ProductController::class, 'update']);
Route::get('/transactions', [TransactionController::class, 'index']); 
Route::post('/transactions', [TransactionController::class, 'store']);
Route::get('/dashboard', [DashboardController::class, 'index']);
Route::get('/products/{product}/chart-data', [ProductController::class, 'getChartData']);
Route::get('/products/search/{code}', [ProductController::class, 'searchByCode']);
// Route::get('/reports/preview', [ReportController::class, 'preview']);
Route::get('/reports', [ReportController::class, 'generate']);

// <?php

// use Illuminate\Http\Request;
// use Illuminate\Support\Facades\Route;
// use App\Http\Controllers\Api\ProductController;
// use App\Http\Controllers\Api\TransactionController;
// use App\Http\Controllers\Api\DashboardController;
// use App\Http\Controllers\Api\ReportController;
// use App\Http\Controllers\Api\AuthController; // <-- Tambahkan import ini

// /*
// |--------------------------------------------------------------------------
// | API Routes
// |--------------------------------------------------------------------------
// */

// // --- RUTE PUBLIK ---
// // Rute ini tidak memerlukan login
// Route::post('/login', [AuthController::class, 'login']);


// // --- RUTE YANG DILINDUNGI ---
// // Semua rute di dalam grup ini hanya bisa diakses dengan token (setelah login)
// Route::middleware('auth:sanctum')->group(function () {
    
//     // Rute Otentikasi
//     Route::post('/logout', [AuthController::class, 'logout']);
//     Route::get('/user', function (Request $request) {
//         return $request->user();
//     });

//     // Rute Produk
//     Route::get('/products', [ProductController::class, 'index']);
//     Route::post('/products', [ProductController::class, 'store']);
//     Route::get('/products/search/{code}', [ProductController::class, 'searchByCode']);
//     Route::get('/products/{product}', [ProductController::class, 'show']);
//     Route::put('/products/{product}', [ProductController::class, 'update']);
//     Route::get('/products/{product}/chart-data', [ProductController::class, 'getChartData']);
    
//     // Rute Transaksi
//     Route::get('/transactions', [TransactionController::class, 'index']);
//     Route::post('/transactions', [TransactionController::class, 'store']);
    
//     // Rute Dashboard & Laporan
//     Route::get('/dashboard', [DashboardController::class, 'index']);
//     Route::get('/reports', [ReportController::class, 'generate']);

// });