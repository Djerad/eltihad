import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../achats/achats_service.dart';
import '../depenses/depenses_service.dart';
import '../lait/lait_service.dart';
import '../ventes/ventes_service.dart';

/// The six report types CLAUDE.md Phase 6 asks for.
enum ReportType { ventes, achats, lait, stock, depenses, creances }

extension ReportTypeLabel on ReportType {
  String get label {
    switch (this) {
      case ReportType.ventes:
        return 'Ventes';
      case ReportType.achats:
        return 'Achats';
      case ReportType.lait:
        return 'Lait';
      case ReportType.stock:
        return 'Stock';
      case ReportType.depenses:
        return 'Dépenses';
      case ReportType.creances:
        return 'Créances';
    }
  }
}

/// A report's data, already formatted for both the on-screen table and
/// the PDF/Excel export (same shape for all three, so one generic widget
/// renders every report type).
class ReportResult {
  const ReportResult({required this.headers, required this.rows, this.totalsRow});

  final List<String> headers;
  final List<List<String>> rows;
  final List<String>? totalsRow;
}

class SearchResult {
  const SearchResult({required this.type, required this.description, required this.date, required this.amount});

  final String type;
  final String description;
  final DateTime date;
  final String amount;
}

final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);
final _qtyFormat = NumberFormat.decimalPattern('fr_FR');

/// Reports by period and global search across past operations (CLAUDE.md
/// Phase 6). Reuses each feature's own service for the ventes/achats/lait/
/// depenses data rather than re-querying it, so the report always matches
/// what those screens show.
class RapportsService {
  RapportsService(this._db, this._ventes, this._achats, this._lait, this._depenses);

  final AppDatabase _db;
  final VentesService _ventes;
  final AchatsService _achats;
  final LaitService _lait;
  final DepensesService _depenses;

  Future<ReportResult> report(ReportType type, {required DateTime start, required DateTime end}) {
    switch (type) {
      case ReportType.ventes:
        return _ventesReport(start, end);
      case ReportType.achats:
        return _achatsReport(start, end);
      case ReportType.lait:
        return _laitReport(start, end);
      case ReportType.stock:
        return _stockReport(start, end);
      case ReportType.depenses:
        return _depensesReport(start, end);
      case ReportType.creances:
        return _creancesReport(asOf: end);
    }
  }

  Future<ReportResult> _ventesReport(DateTime start, DateTime end) async {
    final all = await _ventes.watchAll().first;
    final inPeriod = all
        .where((v) =>
            v.document.statut == 'VALIDATED' &&
            !v.document.date.isBefore(start) &&
            !v.document.date.isAfter(end))
        .toList();

    var totalTtc = 0;
    final rows = <List<String>>[];
    for (final v in inPeriod) {
      final d = v.document;
      totalTtc += d.type == 'AVOIR' ? -d.totalTtc : d.totalTtc;
      rows.add([
        _dateFormat.format(d.date),
        _typeLabel(d.type),
        d.numero == null ? '-' : '${d.numero}/${d.annee}',
        v.clientNom,
        d.paymentMode ?? '-',
        _amountFormat.format(d.totalTtc / 100),
      ]);
    }

    return ReportResult(
      headers: const ['Date', 'Type', 'N°', 'Client', 'Paiement', 'Total TTC'],
      rows: rows,
      totalsRow: ['', '', '', '', 'TOTAL', _amountFormat.format(totalTtc / 100)],
    );
  }

  Future<ReportResult> _achatsReport(DateTime start, DateTime end) async {
    final all = await _achats.watchAll().first;
    final inPeriod = all
        .where((a) =>
            a.document.statut == 'VALIDATED' &&
            !a.document.date.isBefore(start) &&
            !a.document.date.isAfter(end))
        .toList();

    final totalTtc = inPeriod.fold<int>(0, (sum, a) => sum + a.document.totalTtc);
    final rows = [
      for (final a in inPeriod)
        [
          _dateFormat.format(a.document.date),
          '${a.document.numero}/${a.document.annee}',
          a.fournisseurNom,
          _amountFormat.format(a.document.totalTtc / 100),
        ],
    ];

    return ReportResult(
      headers: const ['Date', 'N°', 'Fournisseur', 'Total TTC'],
      rows: rows,
      totalsRow: ['', '', 'TOTAL', _amountFormat.format(totalTtc / 100)],
    );
  }

  Future<ReportResult> _laitReport(DateTime start, DateTime end) async {
    final all = await _lait.watchStatements().first;
    final inPeriod = all
        .where((s) => !s.statement.periodEnd.isBefore(start) && !s.statement.periodEnd.isAfter(end))
        .toList();

    final totalNet = inPeriod.fold<int>(0, (sum, s) => sum + s.statement.net);
    final rows = [
      for (final s in inPeriod)
        [
          s.eleveurNom,
          '${_dateFormat.format(s.statement.periodStart)} - ${_dateFormat.format(s.statement.periodEnd)}',
          _qtyFormat.format(s.statement.totalLitres),
          _amountFormat.format(s.statement.montantLait / 100),
          _amountFormat.format(s.statement.net / 100),
          _statutLabel(s.statement.statut),
        ],
    ];

    return ReportResult(
      headers: const ['Éleveur', 'Période', 'Litres', 'Montant lait', 'Net', 'Statut'],
      rows: rows,
      totalsRow: ['', '', '', '', 'TOTAL : ${_amountFormat.format(totalNet / 100)}', ''],
    );
  }

  Future<ReportResult> _stockReport(DateTime start, DateTime end) async {
    final query = _db.select(_db.stockMovements).join([
      innerJoin(_db.produits, _db.produits.id.equalsExp(_db.stockMovements.produitId)),
    ])
      ..where(_db.stockMovements.date.isBiggerOrEqualValue(start) & _db.stockMovements.date.isSmallerOrEqualValue(end))
      ..orderBy([OrderingTerm.asc(_db.stockMovements.date)]);
    final result = await query.get();

    final rows = <List<String>>[];
    for (final row in result) {
      final m = row.readTable(_db.stockMovements);
      final produit = row.readTable(_db.produits);
      final sign = m.type == 'OUT' ? '-' : '+';
      rows.add([
        _dateFormat.format(m.date),
        produit.designation,
        _movementTypeLabel(m.type),
        '$sign${_qtyFormat.format(m.quantite)} ${produit.unite}',
        m.note ?? '',
      ]);
    }

    return ReportResult(headers: const ['Date', 'Produit', 'Type', 'Quantité', 'Note'], rows: rows);
  }

  Future<ReportResult> _depensesReport(DateTime start, DateTime end) async {
    final all = await _depenses.watchAll().first;
    final inPeriod = all
        .where((e) => !e.expense.date.isBefore(start) && !e.expense.date.isAfter(end))
        .toList();

    final total = inPeriod.fold<int>(0, (sum, e) => sum + e.expense.montant);
    final rows = [
      for (final e in inPeriod)
        [
          _dateFormat.format(e.expense.date),
          e.categoryNom,
          _amountFormat.format(e.expense.montant / 100),
          e.expense.paymentMode ?? '-',
          e.expense.libelle ?? '',
        ],
    ];

    return ReportResult(
      headers: const ['Date', 'Catégorie', 'Montant', 'Paiement', 'Libellé'],
      rows: rows,
      totalsRow: ['', 'TOTAL', _amountFormat.format(total / 100), '', ''],
    );
  }

  /// Balance "as of" [asOf] (not period-filtered like the others — a
  /// créances report is a snapshot of who currently owes the coop).
  Future<ReportResult> _creancesReport({required DateTime asOf}) async {
    final movements = await (_db.select(_db.tiersMovements)
          ..where((t) => t.tiersType.equals('CLIENT') & t.date.isSmallerOrEqualValue(asOf)))
        .get();
    final balanceByClient = <int, int>{};
    for (final m in movements) {
      balanceByClient[m.tiersId] = (balanceByClient[m.tiersId] ?? 0) + m.debit - m.credit;
    }
    final debtors = balanceByClient.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final clients = await _db.select(_db.clients).get();
    final clientsById = {for (final c in clients) c.id: c};

    var total = 0;
    final rows = <List<String>>[];
    for (final entry in debtors) {
      final client = clientsById[entry.key];
      if (client == null) continue;
      total += entry.value;
      rows.add([client.code, client.nom, client.telephone ?? '', _amountFormat.format(entry.value / 100)]);
    }

    return ReportResult(
      headers: const ['Code', 'Client', 'Téléphone', 'Solde'],
      rows: rows,
      totalsRow: ['', '', 'TOTAL', _amountFormat.format(total / 100)],
    );
  }

  /// Searches ventes, achats, milk statements and expenses by party name,
  /// document number, category or label. Capped and sorted by date desc.
  Future<List<SearchResult>> search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    final results = <SearchResult>[];

    for (final v in await _ventes.watchAll().first) {
      final d = v.document;
      final numero = d.numero == null ? '' : '${d.numero}/${d.annee}';
      if (v.clientNom.toLowerCase().contains(q) || numero.contains(q)) {
        results.add(SearchResult(
          type: _typeLabel(d.type),
          description: '${v.clientNom} — ${numero.isEmpty ? 'Brouillon' : 'N° $numero'}',
          date: d.date,
          amount: _amountFormat.format(d.totalTtc / 100),
        ));
      }
    }

    for (final a in await _achats.watchAll().first) {
      final d = a.document;
      final numero = d.numero == null ? '' : '${d.numero}/${d.annee}';
      if (a.fournisseurNom.toLowerCase().contains(q) || numero.contains(q)) {
        results.add(SearchResult(
          type: "Bon d'entrée",
          description: '${a.fournisseurNom} — ${numero.isEmpty ? 'Brouillon' : 'N° $numero'}',
          date: d.date,
          amount: _amountFormat.format(d.totalTtc / 100),
        ));
      }
    }

    for (final s in await _lait.watchStatements().first) {
      if (s.eleveurNom.toLowerCase().contains(q)) {
        results.add(SearchResult(
          type: 'Relevé lait',
          description: s.eleveurNom,
          date: s.statement.periodEnd,
          amount: _amountFormat.format(s.statement.net / 100),
        ));
      }
    }

    for (final e in await _depenses.watchAll().first) {
      if (e.categoryNom.toLowerCase().contains(q) || (e.expense.libelle ?? '').toLowerCase().contains(q)) {
        results.add(SearchResult(
          type: 'Dépense',
          description: '${e.categoryNom}${e.expense.libelle == null ? '' : ' — ${e.expense.libelle}'}',
          date: e.expense.date,
          amount: _amountFormat.format(e.expense.montant / 100),
        ));
      }
    }

    results.sort((a, b) => b.date.compareTo(a.date));
    return results.take(100).toList();
  }

  String _typeLabel(String type) {
    switch (type) {
      case 'FACTURE':
        return 'Facture';
      case 'BL':
        return 'Bon de livraison';
      case 'AVOIR':
        return 'Avoir';
      default:
        return type;
    }
  }

  String _movementTypeLabel(String type) {
    switch (type) {
      case 'IN':
        return 'Entrée';
      case 'OUT':
        return 'Sortie';
      default:
        return 'Ajustement';
    }
  }

  String _statutLabel(String statut) {
    switch (statut) {
      case 'PAID':
        return 'Payé';
      case 'VALIDATED':
        return 'Validé';
      default:
        return 'Brouillon';
    }
  }
}
