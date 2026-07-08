<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Room;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Seed Admin User
        User::create([
            'name' => 'Admin Kosmate',
            'email' => 'admin@kosmate.com',
            'password' => Hash::make('password'),
            'role' => 'admin',
        ]);

        // Seed Tenant User
        User::create([
            'name' => 'Tenant Kosmate',
            'email' => 'tenant@kosmate.com',
            'password' => Hash::make('password'),
            'role' => 'tenant',
        ]);

        // Seed Rooms
        Room::create([
            'room_number' => '101',
            'type' => 'Regular',
            'price' => 1000000.00,
            'status' => 'tersedia',
        ]);

        Room::create([
            'room_number' => '102',
            'type' => 'Regular',
            'price' => 1000000.00,
            'status' => 'tersedia',
        ]);

        Room::create([
            'room_number' => '201',
            'type' => 'VIP',
            'price' => 1800000.00,
            'status' => 'tersedia',
        ]);

        Room::create([
            'room_number' => '202',
            'type' => 'VIP',
            'price' => 1800000.00,
            'status' => 'tersedia',
        ]);
    }
}
