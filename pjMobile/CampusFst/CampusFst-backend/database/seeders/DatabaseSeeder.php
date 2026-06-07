<?php
namespace Database\Seeders;

use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([
            UserSeeder::class,
            LieuSeeder::class,  // en premier (blocs dans lieux)
            BlocSeeder::class,  // en deuxième (lit les lieux)
        ]);
    }
}