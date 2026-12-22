class ReportDateRange {
  const ReportDateRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  bool contains(DateTime value) =>
      !value.isBefore(start) && value.isBefore(end);
}

/// Builds midnight boundaries in the device's local timezone.
ReportDateRange reportDateRange(DateTime date) {
  return ReportDateRange(
    start: DateTime(date.year, date.month, date.day),
    end: DateTime(date.year, date.month, date.day + 1),
  );
}
