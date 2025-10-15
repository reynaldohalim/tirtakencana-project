<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DboCustomer extends Model
{
    use HasFactory;

    protected $table = 'Customer'; // Specify the exact table name
    protected $primaryKey = 'CustID';
    public $incrementing = false; // CustID is not auto-incrementing
    protected $keyType = 'string'; // CustID is a string
    public $timestamps = false; // Disable Laravel's default timestamps

    protected $fillable = [
        'CustID',
        'Name',
        'Address',
        'BranchCode',
        'PhoneNo',
    ];

    public function customerTTHs()
    {
        return $this->hasMany(DboCustomerTTH::class, 'CustID', 'CustID');
    }
}
