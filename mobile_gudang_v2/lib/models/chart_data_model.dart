class ChartDataPoint {
  final DateTime date;
  final double stockIn;
  final double stockOut;

  ChartDataPoint({
    required this.date,
    required this.stockIn,
    required this.stockOut,
  });

  factory ChartDataPoint.fromJson(Map<String, dynamic> json) {
    return ChartDataPoint(
      date: DateTime.parse(json['date']),
      stockIn: double.tryParse(json['stock_in'].toString()) ?? 0.0,
      stockOut: double.tryParse(json['stock_out'].toString()) ?? 0.0,
    );
  }
}