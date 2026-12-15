import 'package:drift/drift.dart';

import '../../core/calculations/stock_calculations.dart';
import '../../database/app_database.dart';

/// One product with its live stock state, computed from `stock_movements`
/// (CLAUDE.md rule 1: current stock is never stored, only computed).
class StockState {
  const StockState({required this.produit, required this.current});

  final Produit produit;
  final double current;

  bool get isBelowMin => isBelowMinStock(current: current, stockMin: produit.stockMin);
}

/// Computes the live stock state of every product and records manual
/// adjustments. Purchases/sales create their own IN/OUT movements (see
/// AchatsService); only ADJUST movements are created here.
class StockService {
  StockService(this._db);

  final AppDatabase _db;

  /// A single joined query (rather than a `.watch()` on `produits` plus a
  /// one-shot `.get()` on `stock_movements`) so Drift's reactivity tracks
  /// *both* tables — a new movement (purchase, sale, adjustment) used to
  /// only show up after a hot reload, since inserting it never touches
  /// `produits` and so never re-triggered the old two-step query.
  Stream<List<StockState>> watchStockState() {
    final query = _db.select(_db.produits).join([
      leftOuterJoin(_db.stockMovements, _db.stockMovements.produitId.equalsExp(_db.produits.id)),
    ])
      ..orderBy([OrderingTerm.asc(_db.produits.designation)]);
    return query.watch().map((rows) {
      final produits = <int, Produit>{};
      final byProduit = <int, List<StockMovementAmount>>{};
      for (final row in rows) {
        final produit = row.readTable(_db.produits);
        produits[produit.id] = produit;
        final movement = row.readTableOrNull(_db.stockMovements);
        if (movement != null) {
          byProduit
              .putIfAbsent(produit.id, () => [])
              .add(StockMovementAmount(type: movement.type, quantite: movement.quantite));
        }
      }
      return [
        for (final produit in produits.values)
          StockState(
            produit: produit,
            current: computeCurrentStock(
              stockInitial: produit.stockInitial,
              movements: byProduit[produit.id] ?? const [],
            ),
          ),
      ];
    });
  }

  Stream<List<StockMovement>> watchMovements(int produitId) {
    final query = _db.select(_db.stockMovements)
      ..where((m) => m.produitId.equals(produitId))
      ..orderBy([(m) => OrderingTerm.desc(m.date)]);
    return query.watch();
  }

  Future<void> createAdjustment({
    required User actingUser,
    required int produitId,
    required double quantite,
    required String note,
  }) async {
    _requireManager(actingUser);
    if (quantite == 0) {
      throw StateError('La quantité ne peut pas être nulle.');
    }
    await _db.transaction(() async {
      await _db.into(_db.stockMovements).insert(
            StockMovementsCompanion.insert(
              produitId: produitId,
              type: 'ADJUST',
              quantite: quantite,
              date: DateTime.now(),
              note: Value(note.trim().isEmpty ? null : note.trim()),
            ),
          );
      await _db.into(_db.auditLog).insert(
            AuditLogCompanion.insert(
              userId: Value(actingUser.id),
              action: 'ADJUST',
              entity: const Value('stock_movements'),
              entityId: Value(produitId),
              details: Value('Ajustement de $quantite'),
            ),
          );
    });
  }

  void _requireManager(User actingUser) {
    if (actingUser.role == 'CAISSIER') {
      throw StateError('Action réservée aux gérants et administrateurs.');
    }
  }
}
