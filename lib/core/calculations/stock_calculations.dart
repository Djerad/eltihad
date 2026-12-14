/// Pure stock math (see CLAUDE.md rule 1: stock is never stored as a
/// number, it is always computed from `stock_movements`).
library;

/// One row of `stock_movements`, reduced to what the calculation needs.
class StockMovementAmount {
  const StockMovementAmount({required this.type, required this.quantite});

  /// IN / OUT / ADJUST.
  final String type;
  final double quantite;
}

/// Current stock = stock_initial + sum(IN) - sum(OUT) + sum(ADJUST).
/// ADJUST rows carry their own sign (a negative quantite lowers stock, a
/// positive one raises it), so they are added as-is.
double computeCurrentStock({
  required double stockInitial,
  required List<StockMovementAmount> movements,
}) {
  var current = stockInitial;
  for (final movement in movements) {
    switch (movement.type) {
      case 'IN':
        current += movement.quantite;
      case 'OUT':
        current -= movement.quantite;
      case 'ADJUST':
        current += movement.quantite;
      default:
        throw ArgumentError('Type de mouvement de stock inconnu : ${movement.type}');
    }
  }
  return current;
}

/// Whether the current stock has fallen at or below the product's
/// configured minimum (triggers the low-stock alert).
bool isBelowMinStock({required double current, required double stockMin}) => current <= stockMin;
