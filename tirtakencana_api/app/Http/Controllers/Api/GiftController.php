<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class GiftController extends Controller
{
    public function getTotalGifts()
    {
    // This is a placeholder. You'd need a 'gifts' table or a way to derive this from TTHs
    // For now, let's assume gifts are part of the TTH or a separate static list
    // A more complex setup would involve a 'Gifts' model and TTHs having a 'gift_id'
    $mockGifts = [
        ['name' => 'Emas', 'quantity' => 5, 'unit' => 'Buah'],
        ['name' => 'Voucher', 'quantity' => 10, 'unit' => 'Lembar'],
        ['name' => 'Emas', 'quantity' => 2, 'unit' => 'Buah'],
        ['name' => 'Voucher', 'quantity' => 3, 'unit' => 'Lembar'],
        ['name' => 'Sepeda', 'quantity' => 1, 'unit' => 'Unit'],
    ];

    $groupedGifts = [];
    foreach ($mockGifts as $gift) {
        $giftName = $gift['name'];
        if (isset($groupedGifts[$giftName])) {
            $groupedGifts[$giftName]['quantity'] += $gift['quantity'];
        } else {
            $groupedGifts[$giftName] = [
                'quantity' => $gift['quantity'],
                'unit' => $gift['unit'],
            ];
        }
    }

    $formattedGifts = [];
    foreach ($groupedGifts as $name => $data) {
        $postfix = $data['unit']; // Default
        if ($name == 'Emas') {
            $postfix = 'Buah';
        } elseif ($name == 'Voucher') {
            $postfix = 'Lembar';
        }
        $formattedGifts[] = [
            'name' => $name,
            'quantity' => $data['quantity'],
            'unit' => $postfix,
        ];
    }

    return response()->json([
        'success' => true,
        'data' => $formattedGifts,
    ]);
    }
}
