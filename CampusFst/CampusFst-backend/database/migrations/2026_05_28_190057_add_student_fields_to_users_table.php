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
    Schema::table('users', function (Blueprint $table) {
        $table->string('niveau')->nullable();
        $table->string('filiere')->nullable();
        $table->string('cne')->nullable();
        $table->string('avatar')->nullable();
    });
}

public function down(): void
{
    Schema::table('users', function (Blueprint $table) {
        $table->dropColumn(['niveau', 'filiere', 'cne', 'avatar']);
    });
}
};
