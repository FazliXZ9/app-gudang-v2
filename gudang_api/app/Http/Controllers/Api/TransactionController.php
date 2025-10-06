<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class TransactionController extends Controller
{
    public function store(Request $request)
    {
        // Validasi input
        $validator = Validator::make($request->all(), [
            'product_id' => 'required|exists:products,id',
            'type' => 'required|in:in,out',
            'quantity' => 'required|integer|min:1',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        // Gunakan DB Transaction untuk memastikan integritas data
        try {
            DB::beginTransaction();

            $product = Product::findOrFail($request->product_id);

            // Cek stok jika transaksi keluar
            if ($request->type == 'out' && $product->stock < $request->quantity) {
                return response()->json(['error' => 'Stok tidak mencukupi.'], 400);
            }

            // Buat record transaksi baru
            Transaction::create($request->all());

            // Update stok produk
            if ($request->type == 'in') {
                $product->stock += $request->quantity;
            } else {
                $product->stock -= $request->quantity;
            }
            $product->save();

            DB::commit();

            return response()->json([
                'message' => 'Transaksi berhasil dicatat.',
                'product' => $product
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json(['error' => 'Terjadi kesalahan, transaksi dibatalkan.'], 500);
        }
    }

    public function index()
    {
        // Ambil semua transaksi, beserta data produk terkait ('with('product')')
        // Urutkan dari yang paling baru
        $transactions = Transaction::with('product')->latest()->get();

        return response()->json($transactions);
    }
}