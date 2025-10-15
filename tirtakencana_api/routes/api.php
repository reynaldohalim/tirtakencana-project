<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\CustomerController;
use App\Http\Controllers\API\GiftController;

Route::prefix('api')->group(function () {
    // Get list of customers (supports optional cust_id filter)
    Route::get('customers', [CustomerController::class, 'index']);

    // Get list of customers for filter dropdown
    Route::get('customers-for-filter', [CustomerController::class, 'getCustomersForFilter']);

    // Update TTH status
    Route::post('tths/{id}/update-status', [CustomerController::class, 'updateTTHStatus']);

    // Get total gifts summary
    Route::get('total-gifts', [GiftController::class, 'getTotalGifts']);
});
