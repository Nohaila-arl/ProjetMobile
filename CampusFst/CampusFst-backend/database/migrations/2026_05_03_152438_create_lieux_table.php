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
        Schema::create('lieux', function (Blueprint $table) {
    $table->id();
    $table->string('nom');
    $table->string('type'); // batiment, salle, service, amphi
    $table->text('description')->nullable();
    $table->double('latitude', 10, 7);
    $table->double('longitude', 10, 7);
    $table->string('icon')->nullable();
    $table->string('image')->nullable();
    $table->string('horaires')->nullable();
    $table->foreignId('parent_id')->nullable()->constrained('lieux')->onDelete('cascade');
    $table->timestamps();
});
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('lieux');
    }
};
