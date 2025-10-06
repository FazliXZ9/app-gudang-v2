<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class DashboardController extends Controller
{
    public function index()
    {
        // Menghitung total jenis produk
        $totalProducts = Product::count();

        // Menghitung produk yang stoknya di bawah batas (misal: 10)
        $lowStockProductsCount = Product::where('stock', '<', 10)->count();

        // Menghitung transaksi yang dibuat hari ini
        $todaysTransactions = Transaction::whereDate('created_at', Carbon::today())->count();
        
        // Mengambil beberapa produk yang stoknya menipis untuk ditampilkan
        $lowStockProducts = Product::where('stock', '<', 10)->take(5)->get();

        // Mengembalikan semua data dalam satu respons JSON
        return response()->json([
            'total_products' => $totalProducts,
            'low_stock_products_count' => $lowStockProductsCount,
            'todays_transactions' => $todaysTransactions,
            'low_stock_products' => $lowStockProducts,
        ]);
    }
}