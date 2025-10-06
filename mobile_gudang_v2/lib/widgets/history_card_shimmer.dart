import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class HistoryCardShimmer extends StatelessWidget {
  const HistoryCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const CircleAvatar(backgroundColor: Colors.white),
          title: Container(height: 16, color: Colors.white),
          subtitle: Container(height: 12, width: 150, color: Colors.white),
          trailing: Container(height: 16, width: 40, color: Colors.white),
        ),
      ),
    );
  }
}