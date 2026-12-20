/// Price of one cart line: price per day x quantity x number of days.
double lineTotal(double pricePerDay, int quantity, int days) {
  if (!pricePerDay.isFinite || pricePerDay < 0) {
    throw ArgumentError.value(pricePerDay, 'pricePerDay');
  }
  if (quantity < 0) throw ArgumentError.value(quantity, 'quantity');
  if (days < 0) throw ArgumentError.value(days, 'days');
  return _roundMoney(pricePerDay * quantity * days);
}

double sumMoney(Iterable<double> amounts) {
  var total = 0.0;
  for (final amount in amounts) {
    if (!amount.isFinite || amount < 0) {
      throw ArgumentError.value(amount, 'amounts');
    }
    total += amount;
  }
  return _roundMoney(total);
}

double _roundMoney(double value) {
  if (!value.isFinite) throw ArgumentError.value(value, 'value');
  return (value * 100).round() / 100;
}
