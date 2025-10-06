import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ReportPreviewShimmer extends StatelessWidget {
  const ReportPreviewShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: List.generate(4, (index) => _buildShimmerRow()),
        ),
      ),
    );
  }

  Widget _buildShimmerRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(width: 80.0, height: 12.0, color: Colors.white),
          const SizedBox(width: 16),
          Expanded(child: Container(height: 12.0, color: Colors.white)),
        ],
      ),
    );
  }
}