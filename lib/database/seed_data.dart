import 'package:bcrypt/bcrypt.dart';
import 'package:drift/drift.dart';

import 'app_database.dart';
import 'settings_keys.dart';

/// Inserts the minimum every build needs to be usable at all: one ADMIN
/// account to log in with, baseline cooperative settings, the default
/// Droit de timbre bracket (see CLAUDE.md "default: 1%"), and expense
/// categories. Runs in every build (debug and release) — without this,
/// a fresh release install has no user to log in with.
///
/// Each piece is seeded independently and checked on its own, so this
/// stays safe to call on every startup even on a database that already
/// has some (but not all) of this data — e.g. one seeded back when an
/// earlier phase didn't seed a user yet. A single combined check would
/// silently skip new seed data forever on any already-seeded database.
///
/// Default login: admin / admin123
Future<void> seedEssentialData(AppDatabase db) async {
  if ((await db.select(db.users).get()).isEmpty) {
    await db.into(db.users).insert(
          UsersCompanion.insert(
            username: 'admin',
            passwordHash: BCrypt.hashpw('admin123', BCrypt.gensalt()),
            fullName: 'Administrateur',
            role: 'ADMIN',
          ),
        );
  }

  if ((await db.select(db.taxBrackets).get()).isEmpty) {
    await db.into(db.taxBrackets).insert(
          TaxBracketsCompanion.insert(
            type: 'TIMBRE',
            minAmount: 0,
            maxAmount: const Value(null),
            rate: 0.01,
          ),
        );
  }

  if ((await db.select(db.expenseCategories).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.expenseCategories, [
        for (final nom in const ['Salaires', 'CNAS', 'Carburant', 'Électricité', 'Loyer', 'Maintenance'])
          ExpenseCategoriesCompanion.insert(nom: nom),
      ]);
    });
  }

  if ((await db.select(db.settings).get()).isEmpty) {
    await db.batch((batch) {
      batch.insert(
        db.settings,
        SettingsCompanion.insert(key: SettingsKeys.nom, value: const Value('ET-TAHADI')),
      );
      batch.insert(
        db.settings,
        SettingsCompanion.insert(
          key: SettingsKeys.adresse,
          value: const Value('Oum El Adhaim, Souk Ahras'),
        ),
      );
      batch.insert(
        db.settings,
        SettingsCompanion.insert(key: SettingsKeys.telephone, value: const Value('0661234500')),
      );
    });
  }

  // Checked on its own (not folded into the block above): that block only
  // runs once, the very first time the app starts, so a database already
  // seeded by an earlier phase would otherwise never get these new keys.
  final hasLaitPrices = await (db.select(db.settings)
        ..where((s) => s.key.equals(SettingsKeys.prixLaitBase)))
      .getSingleOrNull();
  if (hasLaitPrices == null) {
    await db.batch((batch) {
      // 45 DA/L base, 65 DA/L subsidized (CLAUDE.md Phase 4).
      batch.insert(
        db.settings,
        SettingsCompanion.insert(key: SettingsKeys.prixLaitBase, value: const Value('45')),
      );
      batch.insert(
        db.settings,
        SettingsCompanion.insert(key: SettingsKeys.prixLaitSubventionne, value: const Value('65')),
      );
    });
  }

  // Same on-its-own-check reasoning as the milk prices above.
  if ((await db.select(db.produitUnites).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.produitUnites, [
        for (final nom in const ['Qx', 'Sac 50kg', 'Kg']) ProduitUnitesCompanion.insert(nom: nom),
      ]);
    });
  }
}

/// Adds demo business records (5 breeders, 5 clients, 6 products, 2
/// suppliers) on top of [seedEssentialData], so the app has data to test
/// against. Debug builds only (see CLAUDE.md "Seed demo data... in debug
/// mode").
Future<void> seedDemoData(AppDatabase db) async {
  await seedEssentialData(db);

  if ((await db.select(db.eleveurs).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.eleveurs, [
        EleveursCompanion.insert(
          code: 'ELV-001',
          nom: 'Bentaleb',
          prenom: const Value('Ahmed'),
          telephone: const Value('0661234501'),
          adresse: const Value('Oum El Adhaim, Souk Ahras'),
        ),
        EleveursCompanion.insert(
          code: 'ELV-002',
          nom: 'Cherif',
          prenom: const Value('Mohamed'),
          telephone: const Value('0661234502'),
          adresse: const Value('Oum El Adhaim, Souk Ahras'),
        ),
        EleveursCompanion.insert(
          code: 'ELV-003',
          nom: 'Ghedir',
          prenom: const Value('Said'),
          telephone: const Value('0661234503'),
          adresse: const Value('Khedara, Souk Ahras'),
        ),
        EleveursCompanion.insert(
          code: 'ELV-004',
          nom: 'Hamidi',
          prenom: const Value('Yacine'),
          telephone: const Value('0661234504'),
          adresse: const Value('Zaarouria, Souk Ahras'),
        ),
        EleveursCompanion.insert(
          code: 'ELV-005',
          nom: 'Lounis',
          prenom: const Value('Karim'),
          telephone: const Value('0661234505'),
          adresse: const Value('Oum El Adhaim, Souk Ahras'),
        ),
      ]);
    });
  }

  if ((await db.select(db.clients).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.clients, [
        ClientsCompanion.insert(
          code: 'CLI-001',
          nom: 'Ferme El Baraka',
          adresse: const Value('Souk Ahras'),
          telephone: const Value('0771234501'),
        ),
        ClientsCompanion.insert(
          code: 'CLI-002',
          nom: 'Ferme Es Salam',
          adresse: const Value('Sedrata, Souk Ahras'),
          telephone: const Value('0771234502'),
        ),
        ClientsCompanion.insert(
          code: 'CLI-003',
          nom: 'Boucherie Ennour',
          adresse: const Value('Souk Ahras centre'),
          telephone: const Value('0771234503'),
        ),
        ClientsCompanion.insert(
          code: 'CLI-004',
          nom: 'Coopérative Avicole El Fedjr',
          adresse: const Value('Mechrouha, Souk Ahras'),
          telephone: const Value('0771234504'),
        ),
        ClientsCompanion.insert(
          code: 'CLI-005',
          nom: 'Zaidi Abdelkader',
          adresse: const Value('Oum El Adhaim, Souk Ahras'),
          telephone: const Value('0771234505'),
        ),
      ]);
    });
  }

  if ((await db.select(db.produits).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.produits, [
        ProduitsCompanion.insert(
          code: 'PRD-001',
          designation: 'Son de blé',
          unite: 'Sac 50kg',
          prixAchat: 2800,
          prixVente: 3200,
          tvaRate: 0.19,
          stockInitial: const Value(100),
          stockMin: const Value(10),
        ),
        ProduitsCompanion.insert(
          code: 'PRD-002',
          designation: 'Maïs concassé',
          unite: 'Qx',
          prixAchat: 4500,
          prixVente: 5000,
          tvaRate: 0.19,
          stockInitial: const Value(50),
          stockMin: const Value(5),
        ),
        ProduitsCompanion.insert(
          code: 'PRD-003',
          designation: 'Orge',
          unite: 'Qx',
          prixAchat: 4000,
          prixVente: 4500,
          tvaRate: 0.19,
          stockInitial: const Value(60),
          stockMin: const Value(5),
        ),
        ProduitsCompanion.insert(
          code: 'PRD-004',
          designation: 'Aliment concentré bovin',
          unite: 'Sac 50kg',
          prixAchat: 3500,
          prixVente: 4000,
          tvaRate: 0.19,
          stockInitial: const Value(80),
          stockMin: const Value(10),
        ),
        ProduitsCompanion.insert(
          code: 'PRD-005',
          designation: 'Tourteau de soja',
          unite: 'Sac 50kg',
          prixAchat: 5000,
          prixVente: 5600,
          tvaRate: 0.19,
          stockInitial: const Value(40),
          stockMin: const Value(5),
        ),
        ProduitsCompanion.insert(
          code: 'PRD-006',
          designation: 'Sel minéralisé',
          unite: 'Kg',
          prixAchat: 80,
          prixVente: 120,
          tvaRate: 0.19,
          stockInitial: const Value(200),
          stockMin: const Value(20),
        ),
      ]);
    });
  }

  if ((await db.select(db.fournisseurs).get()).isEmpty) {
    await db.batch((batch) {
      batch.insertAll(db.fournisseurs, [
        FournisseursCompanion.insert(
          nom: 'Minoterie Souk Ahras',
          adresse: const Value('Zone industrielle, Souk Ahras'),
          telephone: const Value('0661234601'),
        ),
        FournisseursCompanion.insert(
          nom: 'Agro-Semences Est',
          adresse: const Value('Sedrata, Souk Ahras'),
          telephone: const Value('0661234602'),
        ),
      ]);
    });
  }
}
