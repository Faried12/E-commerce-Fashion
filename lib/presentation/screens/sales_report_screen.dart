import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/sales_report_provider.dart';
import '../widgets/navbar.dart';

class SalesReportScreen extends StatelessWidget {
  const SalesReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(title: 'Laporan Penjualan', showCart: false),
      body: Consumer<SalesReportProvider>(
        builder: (context, provider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildRangeSelector(provider),
              const SizedBox(height: 16),
              _SummaryCards(provider: provider),
              const SizedBox(height: 16),
              _buildTrendCard(provider),
              const SizedBox(height: 24),
              Text(
                'Detail Penjualan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildDataTable(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRangeSelector(SalesReportProvider provider) {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: '7d', label: Text('7 Hari')),
        ButtonSegment(value: '30d', label: Text('30 Hari')),
      ],
      selected: {provider.selectedRange},
      onSelectionChanged: (value) => provider.changeRange(value.first),
    );
  }

  Widget _buildTrendCard(SalesReportProvider provider) {
    final records = provider.visibleRecords;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Tren',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.purple.shade700,
              ),
            ),
            const SizedBox(height: 12),
            ...records.take(5).map(
              (record) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: Colors.purple.shade50,
                  child: Text(
                    '${record.date.day}',
                    style: TextStyle(color: Colors.purple.shade700),
                  ),
                ),
                title: Text(
                  provider.currency.format(record.revenue),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${record.orders} pesanan • ${record.itemsSold} item',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTable(SalesReportProvider provider) {
    final records = provider.visibleRecords.take(10).toList();
    return Card(
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Tanggal')),
          DataColumn(label: Text('Pesanan')),
          DataColumn(label: Text('Item')),
          DataColumn(label: Text('Pendapatan')),
        ],
        rows: records
            .map(
              (record) => DataRow(
                cells: [
                  DataCell(Text(
                      '${record.date.day}/${record.date.month}/${record.date.year}')),
                  DataCell(Text('${record.orders}')),
                  DataCell(Text('${record.itemsSold}')),
                  DataCell(Text(provider.currency.format(record.revenue))),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  const _SummaryCards({required this.provider});

  final SalesReportProvider provider;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildCard(
          title: 'Pendapatan',
          value: provider.currency.format(provider.totalRevenue),
          color: Colors.green,
          icon: Icons.payments,
        ),
        const SizedBox(width: 12),
        _buildCard(
          title: 'Pesanan',
          value: '${provider.totalOrders}',
          color: Colors.blue,
          icon: Icons.receipt_long,
        ),
        const SizedBox(width: 12),
        _buildCard(
          title: 'Item Terjual',
          value: '${provider.totalItems}',
          color: Colors.orange,
          icon: Icons.shopping_bag,
        ),
      ],
    );
  }

  Widget _buildCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha((0.12 * 255).round()),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}


