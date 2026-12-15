// Service-layer tests for Phase 5: cash register, expenses (+ their cash
// impact), client balances/payments, and the dashboard's turnover/profit
// formulas.

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:etahadi/database/app_database.dart';
import 'package:etahadi/features/achats/achats_service.dart';
import 'package:etahadi/features/caisse/caisse_service.dart';
import 'package:etahadi/features/clients/clients_service.dart';
import 'package:etahadi/features/dashboard/dashboard_service.dart';
import 'package:etahadi/features/depenses/depenses_service.dart';
import 'package:etahadi/features/ventes/ventes_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('CaisseService', () {
    test('balance sums IN and subtracts OUT', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final service = CaisseService(db);

      await service.createManualMovement(actingUser: gerant, type: 'IN', montant: 5000, libelle: 'Apport');
      await service.createManualMovement(actingUser: gerant, type: 'OUT', montant: 1200, libelle: 'Retrait');

      final balance = await service.watchBalance().first;
      expect(balance, 3800);
    });

    test('CAISSIER cannot record a manual movement', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      expect(
        () => CaisseService(db).createManualMovement(actingUser: caissier, type: 'IN', montant: 10, libelle: 'x'),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a non-positive amount', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      expect(
        () => CaisseService(db).createManualMovement(actingUser: gerant, type: 'IN', montant: 0, libelle: 'x'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('DepensesService', () {
    test('an Espèces expense posts a matching cash-out movement', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 500,
        paymentMode: 'Espèces',
        libelle: 'Carburant camion',
      );

      final cash = await db.select(db.cashMovements).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'OUT');
      expect(cash.single.montant, 500);
    });

    test('a Chèque expense does not touch the cash register', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 500,
        paymentMode: 'Chèque',
      );

      expect(await db.select(db.cashMovements).get(), isEmpty);
    });

    test('deleting an expense removes its cash movement too', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final categoryId = await _seedCategory(db);
      final service = DepensesService(db);

      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 1),
        montant: 500,
        paymentMode: 'Espèces',
      );
      final expenseId = (await db.select(db.expenses).get()).single.id;

      await service.delete(actingUser: caissier, id: expenseId);

      expect(await db.select(db.expenses).get(), isEmpty);
      expect(await db.select(db.cashMovements).get(), isEmpty);
    });

    test('CAISSIER cannot create a category, but can create an expense', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final service = DepensesService(db);

      expect(
        () => service.createCategory(actingUser: caissier, nom: 'Test'),
        throwsA(isA<StateError>()),
      );

      final categoryId = await _seedCategory(db);
      await service.create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime.now(),
        montant: 10,
        paymentMode: 'Espèces',
      );
      expect(await db.select(db.expenses).get(), hasLength(1));
    });
  });

  group('ClientsService balances/payments', () {
    test('balance reflects a Crédit sale debit, then a payment credits it back', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db);

      final venteId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 3200, tvaRate: 0.19),
        ],
      );
      await VentesService(db).validate(actingUser: caissier, documentId: venteId);

      final clientsService = ClientsService(db);
      var balances = await clientsService.watchBalances().first;
      var balance = balances.firstWhere((b) => b.client.id == clientId).balance;
      expect(balance, greaterThan(0));
      final owed = balance;

      await clientsService.recordPayment(
        actingUser: gerant,
        clientId: clientId,
        montant: owed,
        paymentMode: 'Espèces',
      );

      balances = await clientsService.watchBalances().first;
      balance = balances.firstWhere((b) => b.client.id == clientId).balance;
      expect(balance, 0);

      final cash = await db.select(db.cashMovements).get();
      expect(cash, hasLength(1));
      expect(cash.single.type, 'IN');
      expect(cash.single.montant, owed);
    });

    test('CAISSIER cannot record a client payment', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final clientId = await _seedClient(db);
      expect(
        () => ClientsService(db).recordPayment(
          actingUser: caissier,
          clientId: clientId,
          montant: 10,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('a payment cannot exceed the client\'s current balance (would go negative)', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db);
      final clientId = await _seedClient(db);

      final venteId = await VentesService(db).createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 1),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 1, prixUnitaire: 3200, tvaRate: 0),
        ],
      );
      await VentesService(db).validate(actingUser: gerant, documentId: venteId);

      final clientsService = ClientsService(db);
      final balances = await clientsService.watchBalances().first;
      final owed = balances.firstWhere((b) => b.client.id == clientId).balance;

      expect(
        () => clientsService.recordPayment(
          actingUser: gerant,
          clientId: clientId,
          montant: owed + 1,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );

      // Exactly the balance is still allowed.
      await clientsService.recordPayment(
        actingUser: gerant,
        clientId: clientId,
        montant: owed,
        paymentMode: 'Espèces',
      );
      final finalBalance =
          (await clientsService.watchBalances().first).firstWhere((b) => b.client.id == clientId).balance;
      expect(finalBalance, 0);
    });

    test('a payment is rejected when there is no outstanding balance at all', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final clientId = await _seedClient(db);
      expect(
        () => ClientsService(db).recordPayment(
          actingUser: gerant,
          clientId: clientId,
          montant: 1,
          paymentMode: 'Espèces',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('DashboardService', () {
    test('computeFinance combines feed sales, COGS, milk margin and expenses', () async {
      final caissier = await _seedUser(db, role: 'CAISSIER');
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, prixAchat: 2800, prixVente: 3200);
      final clientId = await _seedClient(db);
      final fournisseurId = await _seedFournisseur(db);
      final eleveurId = await _seedEleveur(db);
      final laiterieId = await _seedLaiterie(db);
      final categoryId = await _seedCategory(db);

      // Feed sale: 10 units at 3200, cost 2800 each -> COGS line = 28 000.
      final venteId = await VentesService(db).createDraft(
        actingUser: caissier,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 5),
        paymentMode: 'Espèces',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 3200, tvaRate: 0),
        ],
      );
      await VentesService(db).validate(actingUser: caissier, documentId: venteId);

      // Unrelated purchase: should NOT affect turnover/COGS.
      final achatId = await AchatsService(db).createDraft(
        actingUser: gerant,
        fournisseurId: fournisseurId,
        date: DateTime(2026, 4, 2),
        paymentMode: 'Crédit',
        lines: [
          AchatLineInput(produitId: produitId, designation: 'Son de blé', quantite: 50, prixUnitaire: 2800, tvaRate: 0),
        ],
      );
      await AchatsService(db).validate(actingUser: gerant, documentId: achatId);

      // Milk: delivered 100L at 60 (revenue 6 000), collected 100L at 45 (cost 4 500) -> margin 1 500.
      await db.into(db.milkDeliveries).insert(
            MilkDeliveriesCompanion.insert(laiterieId: laiterieId, date: DateTime(2026, 4, 10), litres: 100, prixUnitaire: 60),
          );
      await db.into(db.milkCollections).insert(
            MilkCollectionsCompanion.insert(
              eleveurId: eleveurId,
              date: DateTime(2026, 4, 10),
              litresMatin: const Value(100),
              prixUnitaire: 45,
            ),
          );

      // Expense: 800.
      await DepensesService(db).create(
        actingUser: caissier,
        categoryId: categoryId,
        date: DateTime(2026, 4, 15),
        montant: 800,
        paymentMode: 'Espèces',
      );

      final finance = await DashboardService(db).computeFinance(
        start: DateTime(2026, 4, 1),
        end: DateTime(2026, 4, 30),
      );

      expect(finance.feedSalesHt, 32000); // 10 * 3200, no TVA
      expect(finance.cogs, 28000); // 10 * 2800
      expect(finance.milkMargin, 1500); // 6000 - 4500
      expect(finance.turnover, 32000 + 1500);
      expect(finance.grossProfit, 32000 - 28000);
      expect(finance.totalExpenses, 800);
      expect(finance.netProfit, finance.grossProfit - 800);
    });

    test('an AVOIR in the period subtracts back out of turnover and COGS', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final produitId = await _seedProduit(db, prixAchat: 2800, prixVente: 3200);
      final clientId = await _seedClient(db);

      final venteId = await VentesService(db).createDraft(
        actingUser: gerant,
        type: 'FACTURE',
        clientId: clientId,
        date: DateTime(2026, 4, 5),
        paymentMode: 'Crédit',
        lines: [
          VenteLineInput(produitId: produitId, designation: 'Son de blé', quantite: 10, prixUnitaire: 3200, tvaRate: 0),
        ],
      );
      await VentesService(db).validate(actingUser: gerant, documentId: venteId);
      // createAvoir stamps today's real date (a credit note issued later
      // belongs to that later period) — query a wide window so both the
      // original sale and the avoir fall inside it, regardless of when
      // this test actually runs.
      await VentesService(db).createAvoir(actingUser: gerant, factureId: venteId);

      final finance = await DashboardService(db).computeFinance(
        start: DateTime(2020, 1, 1),
        end: DateTime(2030, 12, 31),
      );
      expect(finance.feedSalesHt, 0);
      expect(finance.cogs, 0);
    });

    test('computeCashBalanceNow and computeTotalCreances reflect current state', () async {
      final gerant = await _seedUser(db, role: 'GERANT');
      final clientId = await _seedClient(db);

      await CaisseService(db).createManualMovement(actingUser: gerant, type: 'IN', montant: 2000, libelle: 'Apport');
      await db.into(db.tiersMovements).insert(
            TiersMovementsCompanion.insert(
              tiersType: 'CLIENT',
              tiersId: clientId,
              date: DateTime.now(),
              debit: const Value(500),
            ),
          );
      // The payment must come after the debit exists: a payment can never
      // exceed the balance at the time it's recorded.
      await ClientsService(db).recordPayment(actingUser: gerant, clientId: clientId, montant: 10, paymentMode: 'Chèque');

      final service = DashboardService(db);
      expect(await service.computeCashBalanceNow(), 2000);
      // Debit 500 minus the 10 credit payment just recorded.
      expect(await service.computeTotalCreances(), 490);
    });
  });
}

Future<User> _seedUser(AppDatabase db, {required String role}) async {
  final id = await db.into(db.users).insert(
        UsersCompanion.insert(
          username: 'seed_${role.toLowerCase()}_${DateTime.now().microsecondsSinceEpoch}',
          passwordHash: 'unused',
          fullName: 'Seed $role',
          role: role,
        ),
      );
  return (db.select(db.users)..where((u) => u.id.equals(id))).getSingle();
}

Future<int> _seedCategory(AppDatabase db) {
  return db.into(db.expenseCategories).insert(
        ExpenseCategoriesCompanion.insert(nom: 'Cat-${DateTime.now().microsecondsSinceEpoch}'),
      );
}

Future<int> _seedProduit(AppDatabase db, {int prixAchat = 2800, int prixVente = 3200}) {
  return db.into(db.produits).insert(
        ProduitsCompanion.insert(
          code: 'PRD-${DateTime.now().microsecondsSinceEpoch}',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: prixAchat,
          prixVente: prixVente,
          tvaRate: 0.19,
          // Generous default so these tests (which validate real sales)
          // aren't tripped up by the insufficient-stock guard.
          stockInitial: const Value(1000),
        ),
      );
}

Future<int> _seedClient(AppDatabase db) {
  return db.into(db.clients).insert(
        ClientsCompanion.insert(code: 'CLI-${DateTime.now().microsecondsSinceEpoch}', nom: 'Client Test'),
      );
}

Future<int> _seedFournisseur(AppDatabase db) {
  return db.into(db.fournisseurs).insert(FournisseursCompanion.insert(nom: 'Fournisseur Test'));
}

Future<int> _seedEleveur(AppDatabase db) {
  return db.into(db.eleveurs).insert(
        EleveursCompanion.insert(code: 'ELV-${DateTime.now().microsecondsSinceEpoch}', nom: 'Éleveur Test'),
      );
}

Future<int> _seedLaiterie(AppDatabase db) {
  return db.into(db.laiteries).insert(LaiteriesCompanion.insert(nom: 'Laiterie Test'));
}
