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
        Schema::create('Customer', function (Blueprint $table) {
            $table->string('CustID', 11)->primary(); // CustID as primary key
            $table->string('Name', 17)->nullable();
            $table->string('Address', 37)->nullable();
            $table->string('BranchCode', 3)->nullable();
            $table->string('PhoneNo', 14)->nullable();
            // No timestamps needed if not explicitly in your schema
            // $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('Customer');
    }
};
