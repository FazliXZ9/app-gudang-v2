<?php

namespace App\Http\Controllers\Api;

use App\Exports\ReportExport;
use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Maatwebsite\Excel\Facades\Excel; // Import Excel Facade
use Barryvdh\DomPDF\Facade\Pdf;       // Import PDF Facade

class ReportController extends Controller
{
    public function generate(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'required|in:in,out,stock',
            'start_date' => 'required_if:type,in,out|date',
            'end_date' => 'required_if:type,in,out|date',
            'export' => 'nullable|in:pdf,excel', // Parameter baru untuk export
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 400);
        }

        $type = $request->query('type');
        $data = $this->getData($request); // Ambil data menggunakan helper
        
        // Jika ada parameter 'export', jalankan logika export
        if ($request->has('export')) {
            list($exportData, $headings, $title) = $this->prepareExportData($data, $type);
            
            if ($request->query('export') == 'pdf') {
                $pdf = Pdf::loadView('reports.report_pdf', [
                    'data' => $exportData, 
                    'headings' => $headings, 
                    'title' => $title
                ]);
                return $pdf->download('laporan-' . $type . '.pdf');
            }
            
            if ($request->query('export') == 'excel') {
                return Excel::download(new ReportExport($exportData, $headings), 'laporan-' . $type . '.xlsx');
            }
        }
        
        // Jika tidak ada parameter 'export', kembalikan JSON untuk pratinjau
        return response()->json($data);
    }

    // Helper untuk mengambil data dari database
    private function getData(Request $request) {
        $type = $request->query('type');
        switch ($type) {
            case 'in':
            case 'out':
                return Transaction::with('product')
                    ->where('type', $type)
                    ->whereBetween('created_at', [$request->query('start_date'), $request->query('end_date') . ' 23:59:59'])
                    ->latest()->get();
            case 'stock':
                return Product::orderBy('name', 'asc')->get();
        }
        return [];
    }

    // Helper untuk menyiapkan data sebelum di-export
    private function prepareExportData($data, $type) {
        $headings = [];
        $exportData = collect([]);
        $title = '';

        if ($type == 'stock') {
            $title = 'Laporan Stok Barang';
            $headings = ['Kode Produk', 'Nama Barang', 'Stok', 'Satuan'];
            $exportData = $data->map(function($item) {
                return [
                    'product_code' => $item->product_code,
                    'name' => $item->name,
                    'stock' => $item->stock,
                    'unit' => $item->unit,
                ];
            });
        } else {
            $title = $type == 'in' ? 'Laporan Penerimaan Barang' : 'Laporan Pengeluaran Barang';
            $headings = ['Tanggal', 'Kode Produk', 'Nama Barang', 'Jumlah', 'Sumber/Tujuan'];
            $exportData = $data->map(function($item) {
                return [
                    'date' => $item->created_at->format('Y-m-d'),
                    'product_code' => $item->product->product_code,
                    'name' => $item->product->name,
                    'quantity' => $item->quantity,
                    'source_destination' => $item->source_destination,
                ];
            });
        }
        return [$exportData, $headings, $title];
    }
}