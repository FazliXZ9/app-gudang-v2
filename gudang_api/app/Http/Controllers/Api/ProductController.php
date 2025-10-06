<?php

namespace App\Http\Controllers\Api;

use Illuminate\Support\Facades\DB;
use App\Models\Transaction;
use Illuminate\Support\Carbon;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Product;
use Illuminate\Support\Facades\Validator;

class ProductController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        // Mengambil semua data produk dari database
        $products = Product::all();
        // Mengembalikan data sebagai respons JSON
        return response()->json($products);
    }

    public function show(Product $product)
    {
        // Berkat Route Model Binding, Laravel otomatis menemukan produk
        // berdasarkan ID di URL. Kita tinggal mengembalikannya.
        return response()->json($product);
    }

    public function searchByCode($code)
    {
        // Cari satu produk berdasarkan product_code
        $product = Product::where('product_code', $code)->first();

        // Jika produk ditemukan, kembalikan datanya
        if ($product) {
            return response()->json($product);
        }

        // Jika tidak ditemukan, kembalikan respons 404 Not Found
        return response()->json(['message' => 'Produk tidak ditemukan.'], 404);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'product_code' => 'required|unique:products,product_code',
            'name' => 'required|string|max:255',
            'price' => 'required|numeric',
            'stock' => 'required|integer',
            // Tambahkan validasi lain jika perlu
            'unit' => 'required|string',
            'category' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        $product = Product::create($request->all());

        return response()->json($product, 201); // 201 = Created
    }

    public function getChartData(Product $product)
    {
        $endDate = Carbon::today();
        $startDate = Carbon::today()->subDays(6);

        $transactions = Transaction::where('product_id', $product->id)
            ->whereBetween('created_at', [$startDate, $endDate->endOfDay()])
            ->select(
                DB::raw('DATE(created_at) as date'),
                DB::raw('SUM(CASE WHEN type = "in" THEN quantity ELSE 0 END) as stock_in'),
                DB::raw('SUM(CASE WHEN type = "out" THEN quantity ELSE 0 END) as stock_out')
            )
            ->groupBy('date')
            ->orderBy('date', 'asc')
            ->get();

        return response()->json($transactions);
    }

    public function update(Request $request, Product $product)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|required|string|max:255',
            'price' => 'sometimes|required|numeric',
            // ... validasi lainnya
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        $product->update($request->all());

        return response()->json($product);
    }
}
