<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reservations', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');

            $table->enum('type_document', [
                'attestation_scolarite',
                'carte_etudiant',
                'convention_stage',
                'demande_stage',    
                'attestation_reussite',
                'releve_notes',
                'diplome'
            ]);

            $table->enum('filiere', [
                'DEUST', 'LST', 'MST', 'Cycle_Ingenieur'
            ])->nullable();

            $table->string('annee')->nullable();
            $table->enum('type_stage', ['PFA','PFE'])->nullable();
            $table->string('semestre')->nullable();
            $table->text('commentaire')->nullable();

            $table->enum('statut', ['en_attente','en_cours','termine'])
                  ->default('en_attente');

            $table->date('date_retrait')->nullable();
            $table->text('message_admin')->nullable();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('reservations');
    }
};