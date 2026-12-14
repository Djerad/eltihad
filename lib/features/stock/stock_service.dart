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

  Stream<List<StockState>> watchStockState() {
    final produitsQuery = _db.select(_db.produits)..orderBy([(p) => OrderingTerm.asc(p.designation)]);
    return produitsQuery.watch().asyncMap((produits) async {
      final movements = await _db.select(_db.stockMovements).get();
      final byProduit = <int, List<StockMovement>>{};
      for (final m in movements) {
        byProduit.putIfAbsent(m.produitId, () => []).add(m);
      }
      return [
        for (final produit in produits)
          StockState(
            produit: produit,
            current: computeCurrentStock(
              stockInitial: produit.stockInitial,
              movements: [
                for (final m in byProduit[produit.id] ?? const <StockMovement>[])
                  StockMovementAmount(type: m.type, quantite: m.quantite),
              ],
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
