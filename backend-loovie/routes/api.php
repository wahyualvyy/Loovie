<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\TransactionController;
use App\Http\Controllers\Api\DailyNoteController;
use App\Http\Controllers\Api\WorkLogController;
use App\Http\Controllers\Api\UserLocationController;
use App\Http\Controllers\Api\DashboardController;

Route::post('auth/register', [AuthController::class, 'register']);
Route::post('auth/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('auth/logout', [AuthController::class, 'logout']);
    Route::get('auth/me', [AuthController::class, 'me']);
    Route::put('auth/profile', [AuthController::class, 'updateProfile']);

    Route::apiResource('categories', CategoryController::class);
    Route::apiResource('transactions', TransactionController::class);
    Route::get('transactions/balance', [TransactionController::class, 'balance']);

    Route::apiResource('daily-notes', DailyNoteController::class);

    Route::apiResource('work-logs', WorkLogController::class);
    Route::get('work-logs/weekly-summary', [WorkLogController::class, 'weeklySummary']);

    Route::apiResource('locations', UserLocationController::class);
    Route::get('locations/shared', [UserLocationController::class, 'shared']);

    Route::get('dashboard/summary', [DashboardController::class, 'summary']);
    Route::get('dashboard/weekly-comparison', [DashboardController::class, 'weeklyComparison']);
    Route::get('dashboard/category-breakdown', [DashboardController::class, 'categoryBreakdown']);
    Route::get('dashboard/monthly-trend', [DashboardController::class, 'monthlyTrend']);
});
