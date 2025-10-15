<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DboCustomer; // Use the correct model name
use App\Models\DboCustomerTTH; // Use the correct model name
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class CustomerController extends Controller
{
    public function index(Request $request)
    {
        $query = DboCustomer::with(['customerTTHs' => function($q) {
            $q->orderBy('DocDate', 'desc');
        }])
        ->orderBy('Name', 'asc');

        // Implement "List of Customer" filter
        if ($request->has('cust_id') && !empty($request->cust_id) && $request->cust_id != 'all') {
            $query->where('CustID', $request->cust_id);
        }

        $customers = $query->get();

        $formattedCustomers = $customers->map(function ($customer) {
            // Determine overall status based on TTHs
            $overallReceived = $customer->customerTTHs->contains('Received', 1);
            $overallFailed = $customer->customerTTHs->contains(function ($tth) {
                return $tth->Received === 0 && $tth->FailedReason !== null;
            });
            $overallNotGivenYet = $customer->customerTTHs->every(function ($tth) {
                return $tth->Received === null;
            });

            $customerStatus = 'Belum Diberikan';
            if ($overallReceived) {
                $customerStatus = 'Sudah Diterima';
            } elseif ($overallFailed) {
                $customerStatus = 'Gagal Diterima';
            } elseif ($overallNotGivenYet) {
                $customerStatus = 'Belum Diberikan';
            }


            $tthNos = $customer->customerTTHs->pluck('TTOTTPNo')->toArray();


            return [
                'CustID' => $customer->CustID,
                'name' => $customer->Name,
                'address' => $customer->Address,
                'phone' => $customer->PhoneNo,
                'status' => $customerStatus,
                'documents' => $tthNos, // List of TTOTTPNo
                'tths' => $customer->customerTTHs->map(function ($tth) {
                    return [
                        'ID' => $tth->ID,
                        'TTHNo' => $tth->TTHNo,
                        'TTOTTPNo' => $tth->TTOTTPNo,
                        'DocDate' => $tth->DocDate, // Keep as string
                        'Received' => $tth->Received,
                        'ReceivedDate' => $tth->ReceivedDate?->format('Y-m-d H:i:s'),
                        'FailedReason' => $tth->FailedReason,
                    ];
                }),
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $formattedCustomers,
        ]);
    }

    public function updateTTHStatus(Request $request, $id)
    {
        $request->validate([
            'action' => 'required|in:receive,reject',
            'FailedReason' => 'nullable|string|max:100',
        ]);

        $tth = DboCustomerTTH::find($id);

        if (!$tth) {
            return response()->json(['success' => false, 'message' => 'TTH not found.'], 404);
        }

        if ($request->action == 'receive') {
            // Rule 7: Received (Terima) = Fix, cant be changed to failed.
            if ($tth->Received === 1) { // Already received
                return response()->json(['success' => false, 'message' => 'TTH already received. Cannot change from Received to Failed.'], 400);
            }
            $tth->Received = 1;
            $tth->ReceivedDate = Carbon::now();
            $tth->FailedReason = null; // Clear any previous failed reason
            $message = 'TTH status updated to Received.';
        } elseif ($request->action == 'reject') {
            // Rule 7: Failed (Tolak) = temporary, can be changed to Received
            // This means, if it's already received (Received = 1), we should prevent changing to failed.
            // The above check for 'receive' already covers this if it's currently 1.
            // If it's already failed (Received=0, FailedReason set), we can update it.
            if ($tth->Received === 1) {
                return response()->json(['success' => false, 'message' => 'Received TTH cannot be changed to Failed.'], 400);
            }
            $tth->Received = 0; // Set to 0 for rejected
            $tth->ReceivedDate = null; // Clear received date if rejecting
            $tth->FailedReason = $request->input('FailedReason');
            $message = 'TTH status updated to Rejected.';
        }

        $tth->save();

        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $tth,
        ]);
    }

    public function getCustomersForFilter()
    {
        $customers = DboCustomer::select('CustID', 'Name')
                                ->orderBy('Name', 'asc')
                                ->get();
        return response()->json([
            'success' => true,
            'data' => $customers,
        ]);
    }

    public function getTotalGifts()
    {
        $allAvailableGifts = [
            ['name' => 'Emas', 'quantity' => 5, 'unit' => 'Buah'],
            ['name' => 'Voucher', 'quantity' => 10, 'unit' => 'Lembar'],
            ['name' => 'Emas', 'quantity' => 2, 'unit' => 'Buah'],
            ['name' => 'Voucher', 'quantity' => 3, 'unit' => 'Lembar'],
            // Add other gift types if necessary
            ['name' => 'Sepeda', 'quantity' => 1, 'unit' => 'Unit'],
        ];

        $groupedGifts = [];
        foreach ($allAvailableGifts as $gift) {
            $giftName = $gift['name'];
            if (isset($groupedGifts[$giftName])) {
                $groupedGifts[$giftName]['quantity'] += $gift['quantity'];
            } else {
                $groupedGifts[$giftName] = [
                    'quantity' => $gift['quantity'],
                    'unit' => $gift['unit'], // Store original unit for fallback
                ];
            }
        }

        $formattedGifts = [];
        foreach ($groupedGifts as $name => $data) {
            $postfix = '';
            if ($name == 'Emas') {
                $postfix = 'Buah';
            } elseif ($name == 'Voucher') {
                $postfix = 'Lembar';
            } else {
                $postfix = $data['unit']; // Use original unit if no specific rule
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
