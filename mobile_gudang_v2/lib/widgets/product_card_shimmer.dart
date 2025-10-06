import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductCardShimmer extends StatelessWidget {
  const ProductCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          leading: const CircleAvatar(
            backgroundColor: Colors.white,
          ),
          title: Container(
            width: double.infinity,
            height: 16.0,
            color: Colors.white,
          ),
          subtitle: Container(
            width: 100.0,
            height: 12.0,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}