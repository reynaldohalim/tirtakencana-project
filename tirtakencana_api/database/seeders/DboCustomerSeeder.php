<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\DboCustomer;

class DboCustomerSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        DboCustomer::create([
            'CustID' => '00A01090002',
            'Name' => 'Mirza',
            'Address' => 'Tengku Iskandar 5',
            'BranchCode' => '00A',
            'PhoneNo' => '+6285277163045',
        ]);
        DboCustomer::create([
            'CustID' => '00A01090018',
            'Name' => 'Bintang Mandiri',
            'Address' => 'Tengku Iskandari (Blang Bintang Lama)',
            'BranchCode' => '00A',
            'PhoneNo' => '+6281360084071',
        ]);
        // Adding other customers from your UI design
        DboCustomer::create([
            'CustID' => '00A01090020',
            'Name' => 'Puga Jaya',
            'Address' => 'Kebun Raya Sp.4 Pineung Lamgugop',
            'BranchCode' => '00A',
            'PhoneNo' => '+6285277273340',
        ]);
        DboCustomer::create([
            'CustID' => '00A01090021',
            'Name' => 'Mandiri Baru',
            'Address' => 'TIskandar 4 Lamglumpang',
            'BranchCode' => '00A',
            'PhoneNo' => '+6282367767579',
        ]);
        DboCustomer::create([
            'CustID' => '00A01090022',
            'Name' => 'Varia Muge Profil',
            'Address' => 'T. Iskandar, Lam Glumpang',
            'BranchCode' => '00A',
            'PhoneNo' => '+628126982982',
        ]);
    }
}
