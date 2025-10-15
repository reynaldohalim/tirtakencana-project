<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\DboCustomerTTH;
use Carbon\Carbon;

class DboCustomerTTHSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        DboCustomerTTH::create([
            'ID' => 1,
            'TTHNo' => 'TTH-00A-2306-50137',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90079',
            'CustID' => '00A01090002', // Mirza
            'DocDate' => '2023-06-20 00:00:00', // As string
            'Received' => null, // Initial state, or 0 for 'Belum Diberikan'
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
        DboCustomerTTH::create([
            'ID' => 2,
            'TTHNo' => 'TTH-00A-2306-50137', // Same TTHNo, different TTOTTPNo if from same original document
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90084',
            'CustID' => '00A01090002', // Mirza
            'DocDate' => '2023-06-20 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
         DboCustomerTTH::create([
            'ID' => 3,
            'TTHNo' => 'TTH-00A-2306-50137',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90083',
            'CustID' => '00A01090002', // Mirza
            'DocDate' => '2023-06-20 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);

        DboCustomerTTH::create([
            'ID' => 4,
            'TTHNo' => 'TTH-00A-2306-50138',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90081',
            'CustID' => '00A01090018', // Bintang Mandiri
            'DocDate' => '2023-06-20 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
        DboCustomerTTH::create([
            'ID' => 5,
            'TTHNo' => 'TTH-00A-2306-50138',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90082',
            'CustID' => '00A01090018', // Bintang Mandiri
            'DocDate' => '2023-06-20 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);

        // Other TTHs based on your UI screenshot
        DboCustomerTTH::create([
            'ID' => 6,
            'TTHNo' => 'TTH-00A-2306-50139',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90159',
            'CustID' => '00A01090020', // Puga Jaya
            'DocDate' => '2023-06-21 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
        DboCustomerTTH::create([
            'ID' => 7,
            'TTHNo' => 'TTH-00A-2306-50140',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90086',
            'CustID' => '00A01090021', // Mandiri Baru
            'DocDate' => '2023-06-21 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
        DboCustomerTTH::create([
            'ID' => 8,
            'TTHNo' => 'TTH-00A-2306-50141',
            'SalesID' => '00AC1A0103',
            'TTOTTPNo' => 'TTOL-00A-2306-90158',
            'CustID' => '00A01090022', // Varia Muge Profil
            'DocDate' => '2023-06-22 00:00:00',
            'Received' => null,
            'ReceivedDate' => null,
            'FailedReason' => null,
        ]);
    }
}
