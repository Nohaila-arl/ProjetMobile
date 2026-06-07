<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'etudiant@fst.ma'],
            [
                'name'     => 'Étudiant Test',
                'password' => Hash::make('password'),
                'role'     => 'student',
            ]
        );

        User::updateOrCreate(
            ['email' => 'admin@fst.ma'],
            [
                'name'     => 'Admin Scolarité',
                'password' => Hash::make('password'),
                'role'     => 'admin',
            ]
        );
    }
}
