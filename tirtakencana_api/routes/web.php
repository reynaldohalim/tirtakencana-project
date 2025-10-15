<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\CustomerController;
use App\Http\Controllers\Api\GiftController;

Route::get('/', function () {
    return view('welcome');
});

Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});

// Get list of customers (supports optional cust_id filter)
Route::get('api/customers', [CustomerController::class, 'index']);
// Get list of customers for filter dropdown
Route::get('api/customers-for-filter', [CustomerController::class, 'getCustomersForFilter']);
// Update TTH status
Route::post('api/tths/{id}/update-status', [CustomerController::class, 'updateTTHStatus']);
// Get total gifts summary
Route::get('api/total-gifts', [GiftController::class, 'getTotalGifts']);
