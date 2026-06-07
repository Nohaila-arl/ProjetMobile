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
        Schema::create('etages', function (Blueprint $table) {
    $table->id();
    $table->foreignId('bloc_id')->constrained()->onDelete('cascade');
    $table->integer('numero');          // 0, 1, 2
    $table->string('nom');              // "RDC", "1er étage", "2ème étage"
    $table->string('plan_image')->nullable(); // image du plan
    $table->timestamps();
});
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('etages');
    }
};
