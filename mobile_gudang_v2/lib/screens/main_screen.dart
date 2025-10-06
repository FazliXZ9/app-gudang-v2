import 'package:flutter/material.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/screens/dashboard_screen.dart';
import 'package:mobile_gudang_v2/screens/product_list_screen.dart';
import 'package:mobile_gudang_v2/screens/reports_screen.dart';
import 'package:mobile_gudang_v2/screens/history_screen.dart';
import 'package:mobile_gudang_v2/screens/login_screen.dart'; // <-- TAMBAHKAN IMPORT INI

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    DashboardScreen(),
    ProductListScreen(),
    ReportsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  static const List<String> _pageTitles = ['Dashboard', 'Daftar Barang', 'Laporan'];

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryBlue,
        title: Text(_pageTitles[_selectedIndex]),
        elevation: 2.0,
        actions: [
          // Tampilkan tombol riwayat jika di halaman "Barang"
          if (_selectedIndex == 1)
            IconButton(
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryScreen()),
                );
              },
            ),
          
          // --- TAMBAHKAN TOMBOL LOGOUT DI SINI ---
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Logout', // Teks yang muncul saat ikon ditekan lama
            onPressed: () {
              // Kembali ke halaman Login dan hapus semua halaman sebelumnya
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (Route<dynamic> route) => false, // Kondisi ini menghapus semua route
              );
            },
          ),
        ],
      ),
      
      body: _pages.elementAt(_selectedIndex),
      
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: 'Barang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Laporan',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: primaryBlue,
      ),
    );
  }
}