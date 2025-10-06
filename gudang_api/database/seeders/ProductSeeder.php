<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\Product; // <-- Jangan lupa import model Product

class ProductSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        Product::create([
            'product_code' => 'SKU-001',
            'name' => 'Kopi Robusta 250g (dari API)',
            'description' => 'Biji kopi robusta pilihan dari pegunungan.',
            'unit' => 'pcs',
            'category' => 'Minuman',
            'price' => 55000,
            'rack_location' => 'A1-01',
            'stock' => 50,
        ]);

        Product::create([
            'product_code' => 'SKU-002',
            'name' => 'Teh Hijau Celup (dari API)',
            'description' => 'Teh hijau asli, isi 25 kantong.',
            'unit' => 'box',
            'category' => 'Minuman',
            'price' => 25000,
            'rack_location' => 'A1-02',
            'stock' => 8,
        ]);

        Product::create([
            'product_code' => 'SKU-003',
            'name' => 'Indomie Goreng (dari API)',
            'description' => 'Mi instan goreng rasa original.',
            'unit' => 'dus',
            'category' => 'Makanan',
            'price' => 105000,
            'rack_location' => 'B2-05',
            'stock' => 120,
        ]);
    }
}