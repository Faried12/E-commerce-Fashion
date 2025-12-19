import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

class SaleRecord {
  final DateTime date;
  final int orders;
  final double revenue;
  final int itemsSold;

  const SaleRecord({
    required this.date,
    required this.orders,
    required this.revenue,
    required this.itemsSold,
  });
}

class SalesReportProvider with ChangeNotifier {
  SalesReportProvider() {
    _generateMockData();
  }

  final List<SaleRecord> _allRecords = [];
  String _selectedRange = '7d';

  final currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String get selectedRange => _selectedRange;

  List<SaleRecord> get visibleRecords {
    final days = _selectedRange == '7d' ? 7 : 30;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _allRecords.where((record) => record.date.isAfter(cutoff)).toList();
  }

  double get totalRevenue =>
      visibleRecords.fold(0, (sum, record) => sum + record.revenue);
  int get totalOrders =>
      visibleRecords.fold(0, (sum, record) => sum + record.orders);
  int get totalItems =>
      visibleRecords.fold(0, (sum, record) => sum + record.itemsSold);

  void changeRange(String range) {
    if (_selectedRange == range) return;
    _selectedRange = range;
    notifyListeners();
  }

  void _generateMockData() {
    final now = DateTime.now();
    for (var i = 0; i < 60; i++) {
      final date = now.subtract(Duration(days: i));
      final orders = 5 + (i % 8);
      final revenue = 500000 + (i * 12000);
      final items = orders * 2;
      _allRecords.add(
        SaleRecord(
          date: date,
          orders: orders,
          revenue: revenue.toDouble(),
          itemsSold: items,
        ),
      );
    }
  }
}


