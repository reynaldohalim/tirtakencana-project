<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('CustomerTTH', function (Blueprint $table) {
            $table->tinyIncrements('ID'); // tinyint(4) primary key auto-increment
            $table->string('TTHNo', 18)->nullable();
            $table->string('SalesID', 10)->nullable();
            $table->string('TTOTTPNo', 19)->nullable();
            $table->string('CustID', 11)->nullable(); // Foreign key to dbo.Customer table
            // DocDate is varchar in your template, but datetime is better for dates
            // Let's keep it as string for exact match, but note a datetime type is usually better.
            $table->string('DocDate', 19)->nullable(); // "YYYY-MM-DD HH:MM:SS"
            $table->tinyInteger('Received')->nullable(); // 0 for Tolak, 1 for Terima
            $table->dateTime('ReceivedDate')->nullable(); // Datetime for actual date/time stamp
            $table->string('FailedReason', 100)->nullable();
            // No timestamps needed if not explicitly in your schema
            // $table->timestamps();

            // Foreign key constraint
            $table->foreign('CustID')->references('CustID')->on('Customer')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('CustomerTTH');
    }
};
