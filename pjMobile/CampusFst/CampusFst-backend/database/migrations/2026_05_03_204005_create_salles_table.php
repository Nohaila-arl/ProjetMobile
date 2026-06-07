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
    Schema::create('salles', function (Blueprint $table) {
    $table->id();

    $table->foreignId('etage_id')->constrained('etages')->onDelete('cascade');

    $table->string('nom'); // Salle A1
    $table->string('type')->default('salle'); // salle, amphi, service
        $table->integer('capacite')->nullable();
    $table->string('description')->nullable();
   
    $table->string('horaires')->nullable();
    $table->integer('pos_x')->nullable(); // position sur image
    $table->integer('pos_y')->nullable();

    $table->integer('largeur')->nullable();  // taille zone
    $table->integer('hauteur')->nullable();

    

    $table->timestamps();
});
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('salles');
    }
};
