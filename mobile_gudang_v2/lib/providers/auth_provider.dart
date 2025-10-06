// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:mobile_gudang_v2/services/api_service.dart';

// class AuthProvider with ChangeNotifier {
//   String? _token;
//   ApiService _apiService = ApiService();

//   String? get token => _token;
//   bool get isAuth => _token != null;

//   Future<void> login(String email, String password) async {
//     try {
//       final response = await _apiService.login(email, password);
//       _token = response['access_token'];

//       // Simpan token ke perangkat
//       final prefs = await SharedPreferences.getInstance();
//       prefs.setString('authToken', _token!);

//       notifyListeners(); // Beri tahu UI bahwa status login berubah
//     } catch (e) {
//       // Jika login gagal, lemparkan error untuk ditangkap oleh UI
//       throw e;
//     }
//   }
// }