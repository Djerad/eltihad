import 'package:drift/drift.dart';

import '../../core/calculations/finance.dart';
import '../../database/app_database.dart';

/// Turnover/profit for one period (CLAUDE.md Phase 5 dashboard formulas).
class PeriodFinance {
  const PeriodFinance({
    required this.feedSalesHt,
    required this.cogs,
    required this.milkMargin,
    required this.totalExpenses,
    required this.turnover,
    required this.grossProfit,
    required this.netProfit,
  });

  final int feedSalesHt;
  final int cogs;
  final int milkMargin;
  final int totalExpenses;
  final int turnover;
  final int grossProfit;
  final int netProfit;
}

class MonthlyTurnover {
  const MonthlyTurnover({required this.month, required this.turnover});

  final DateTime month;
  final int turnover;
}

/// Dashboard metrics. Nothing is stored: everything is summed fresh from
/// documents/lines, milk collections/deliveries, and expenses (same
/// "never stored, always computed" principle as stock, rule 1). Hidden
/// from CAISSIER at the nav level (CLAUDE.md roles: "cannot see profit or
/// dashboard financials") — this service has no role checks of its own
/// since it's read-only and the route is already gated.
class DashboardService {
  DashboardService(this._db);

  final AppDatabase _db;

  Future<PeriodFinance> computeFinance({required DateTime start, required DateTime end}) async {
    final feedSalesHt =
        await _sumValidatedHt(types: const ['FACTURE', 'BL'], start: start, end: end) -
            await _sumValidatedHt(types: const ['AVOIR'], start: start, end: end);
    final cogs = await _sumCogs(types: const ['FACTURE', 'BL'], start: start, end: end) -
        await _sumCogs(types: const ['AVOIR'], start: start, end: end);
    final deliveryRevenue = await _sumDeliveryRevenue(start, end);
    final collectionCost = await _sumCollectionCost(start, end);
    final milkMargin = computeMilkMargin(deliveryRevenue: deliveryRevenue, collectionCost: collectionCost);
    final totalExpenses = await _sumExpenses(start, end);

    final turnover = computeTurnover(feedSalesHt: feedSalesHt, milkMargin: milkMargin);
    final grossProfit = computeGrossProfit(salesHt: feedSalesHt, cogs: cogs);
    final netProfit = computeNetProfit(grossProfit: grossProfit, expenses: totalExpenses);

    return PeriodFinance(
      feedSalesHt: feedSalesHt,
      cogs: cogs,
      milkMargin: milkMargin,
      totalExpenses: totalExpenses,
      turnover: turnover,
      grossProfit: grossProfit,
      netProfit: netProfit,
    );
  }

  /// Cash on hand right now (not scoped to a period — it's a point-in-time
  /// balance, same as the Caisse screen).
  Future<int> computeCashBalanceNow() async {
    final rows = await _db.select(_db.cashMovements).get();
    return computeCashBalance([for (final m in rows) CashMovementAmount(type: m.type, montant: m.montant)]);
  }

  /// Total outstanding client debt right now (CLAUDE.md "customer debts").
  Future<int> computeTotalCreances() async {
    final rows = await (_db.select(_db.tiersMovements)..where((t) => t.tiersType.equals('CLIENT'))).get();
    final byClient = <int, int>{};
    for (final m in rows) {
      byClient[m.tiersId] = (byClient[m.tiersId] ?? 0) + m.debit - m.credit;
    }
    return byClient.values.where((b) => b > 0).fold<int>(0, (sum, b) => sum + b);
  }

  Future<List<MonthlyTurnover>> watchMonthlyTurnover({required int months}) async {
    final now = DateTime.now();
    final result = <MonthlyTurnover>[];
    for (var i = months - 1; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final start = DateTime(monthDate.year, monthDate.month, 1);
      final end = DateTime(monthDate.year, monthDate.month + 1, 0);
      final finance = await computeFinance(start: start, end: end);
      result.add(MonthlyTurnover(month: monthDate, turnover: finance.turnover));
    }
    return result;
  }

  Future<int> _sumValidatedHt({required List<String> types, required DateTime start, required DateTime end}) async {
    final rows = await (_db.select(_db.documents)
          ..where((d) =>
              d.type.isIn(types) &
              d.statut.equals('VALIDATED') &
              d.date.isBiggerOrEqualValue(start) &
              d.date.isSmallerOrEqualValue(end)))
        .get();
    return rows.fold<int>(0, (sum, d) => sum + d.totalHt);
  }

  Future<int> _sumCogs({required List<String> types, required DateTime start, required DateTime end}) async {
    final query = _db.select(_db.documentLines).join([
      innerJoin(_db.documents, _db.documents.id.equalsExp(_db.documentLines.documentId)),
      innerJoin(_db.produits, _db.produits.id.equalsExp(_db.documentLines.produitId)),
    ])
      ..where(_db.documents.type.isIn(types) &
          _db.documents.statut.equals('VALIDATED') &
          _db.documents.date.isBiggerOrEqualValue(start) &
          _db.documents.date.isSmallerOrEqualValue(end));
    final rows = await query.get();
    var total = 0;
    for (final row in rows) {
      final line = row.readTable(_db.documentLines);
      final produit = row.readTable(_db.produits);
      total += (line.quantite * produit.prixAchat).round();
    }
    return total;
  }

  Future<int> _sumDeliveryRevenue(DateTime start, DateTime end) async {
    final rows = await (_db.select(_db.milkDeliveries)
          ..where((d) => d.date.isBiggerOrEqualValue(start) & d.date.isSmallerOrEqualValue(end)))
        .get();
    return rows.fold<int>(0, (sum, d) => sum + (d.litres * d.prixUnitaire).round());
  }

  Future<int> _sumCollectionCost(DateTime start, DateTime end) async {
    final rows = await (_db.select(_db.milkCollections)
          ..where((c) => c.date.isBiggerOrEqualValue(start) & c.date.isSmallerOrEqualValue(end)))
        .get();
    return rows.fold<int>(
      0,
      (sum, c) => sum + (((c.litresMatin ?? 0) + (c.litresSoir ?? 0)) * c.prixUnitaire).round(),
    );
  }

  Future<int> _sumExpenses(DateTime start, DateTime end) async {
    final rows = await (_db.select(_db.expenses)
          ..where((e) => e.date.isBiggerOrEqualValue(start) & e.date.isSmallerOrEqualValue(end)))
        .get();
    return rows.fold<int>(0, (sum, e) => sum + e.montant);
  }
}
