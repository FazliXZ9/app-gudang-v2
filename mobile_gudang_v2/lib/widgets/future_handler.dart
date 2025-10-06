import 'package:flutter/material.dart';

class FutureHandler<T> extends StatelessWidget {
  final Future<T> future;
  final Widget loadingWidget;
  final Widget Function(BuildContext context, T data) builder;

  const FutureHandler({
    super.key,
    required this.future,
    required this.loadingWidget,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // 1. Saat data sedang dimuat, tampilkan loading widget
          return loadingWidget;
        } else if (snapshot.hasError) {
          // 2. Jika terjadi error, tampilkan pesan
          return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
        } else if (snapshot.hasData) {
          // 3. Jika data berhasil didapat, bangun widget utama
          return builder(context, snapshot.data as T);
        } else {
          // 4. Jika tidak ada data (kasus langka)
          return const Center(child: Text('Tidak ada data.'));
        }
      },
    );
  }
}