<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DboCustomerTTH extends Model
{
    use HasFactory;

    protected $table = 'CustomerTTH'; // Specify the exact table name
    protected $primaryKey = 'ID';
    public $incrementing = true; // ID is auto-incrementing
    protected $keyType = 'integer'; // ID is an integer
    public $timestamps = false; // Disable Laravel's default timestamps

    protected $fillable = [
        'TTHNo',
        'SalesID',
        'TTOTTPNo',
        'CustID',
        'DocDate',
        'Received',
        'ReceivedDate',
        'FailedReason',
    ];

    protected $casts = [
        // 'DocDate' => 'datetime', // Keeping as string for exact template match
        'ReceivedDate' => 'datetime',
    ];

    public function customer()
    {
        return $this->belongsTo(DboCustomer::class, 'CustID', 'CustID');
    }
}
