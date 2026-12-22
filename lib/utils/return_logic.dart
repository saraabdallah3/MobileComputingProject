bool canReturnRental(String status) => status == 'rented';

int restoredAvailableQuantity({
  required int availableQuantity,
  required int returnedQuantity,
  required int totalQuantity,
}) {
  if (availableQuantity < 0) {
    throw ArgumentError.value(availableQuantity, 'availableQuantity');
  }
  if (returnedQuantity < 0) {
    throw ArgumentError.value(returnedQuantity, 'returnedQuantity');
  }
  if (totalQuantity < 0) {
    throw ArgumentError.value(totalQuantity, 'totalQuantity');
  }
  return (availableQuantity + returnedQuantity).clamp(0, totalQuantity);
}
