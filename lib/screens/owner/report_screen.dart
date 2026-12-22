import 'package:flutter/material.dart';

import '../../models/rental.dart';
import '../../services/report_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../../widgets/rental_tile.dart';

typedef DailyReportLoader = Future<DailyReport> Function(DateTime date);

/// Rentals and returns on a chosen date.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, this.loadReport});

  final DailyReportLoader? loadReport;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime _date = DateTime.now();
  late Future<DailyReport> _report;

  @override
  void initState() {
    super.initState();
    _report = _loadReport(_date);
  }

  Future<DailyReport> _loadReport(DateTime date) {
    final loader = widget.loadReport;
    return loader == null ? ReportService().dailyReport(date) : loader(date);
  }

  void _load() {
    setState(() {
      _report = _loadReport(_date);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    _date = picked;
    _load();
  }

  Widget _summary(String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }

  List<Widget> _section(String title, List<Rental> rentals) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(title, style: Theme.of(context).textTheme.titleLarge),
      ),
      if (rentals.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('No transactions on this date'),
        )
      else
        for (final rental in rentals)
          RentalTile(
            key: ValueKey('$title-${rental.id}'),
            rental: rental,
            showCustomer: true,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(formatDate(_date)),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
                onPressed: _load,
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<DailyReport>(
            future: _report,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final report = snapshot.data;
              if (report == null) {
                return EmptyState(
                  icon: Icons.error_outline,
                  message: 'Could not load the report.\n${snapshot.error}',
                );
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        _summary(
                          'Rentals',
                          '${report.rented.length} '
                              '(${report.itemsRented} items)',
                        ),
                        _summary(
                          'Returns',
                          '${report.returned.length} '
                              '(${report.itemsReturned} items)',
                        ),
                        _summary(
                          'Value of rentals',
                          formatMoney(report.rentalValue),
                        ),
                      ],
                    ),
                  ),
                  ..._section('Rented', report.rented),
                  ..._section('Returned', report.returned),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
