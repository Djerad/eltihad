# ET-TAHADI — Cooperative Management Desktop App

## Project
Desktop management software for the agricultural cooperative **"ET-TAHADI"** (Oum El Adhaim, Souk Ahras, Algeria).
The office staff uses it daily to:
1. Collect raw milk from breeders (éleveurs) and pay them.
2. Buy and sell livestock feed (Son, Maïs, Orge, Concentré…) and manage stock.
3. Issue legal Algerian invoices and delivery notes.
4. Manage cash, expenses, customer debts and monthly profit.

Users are non-technical office workers. The UI must be simple, fast and readable.
**The whole application is in FRENCH.** Currency: DZD (DA), 2 decimals.

## Language rules
- Every user-facing text is in French: menus, buttons, labels, table headers, dialogs, validation and error messages, snackbars, empty states, PDF documents, tickets and reports.
- Use proper French business vocabulary: Éleveur, Client, Fournisseur, Laiterie, Produit, Bon d'entrée, Bon de livraison, Facture, Avoir, Caisse, Dépenses, Créances, Tableau de bord, Relevé, Règlement, Montant HT/TVA/TTC, Droit de timbre.
- Formats: dates `dd/MM/yyyy`, times `HH:mm`, numbers `1 234 567,89 DA` (space thousands, comma decimals). Use `intl` with locale `fr_FR` and `flutter_localizations` with `Locale('fr')` (French date pickers).
- Put all UI strings in one file `lib/core/strings/fr.dart` (constants), so Arabic can be added later without touching screens.
- Code (variables, classes, comments) stays in English.

## Tech stack (keep it simple)
- Flutter **Windows desktop** only
- **Drift** (SQLite) — single local database file
- **Riverpod** for state
- `pdf` + `printing` for A4 documents and direct printing
- `fl_chart` for dashboard charts
- `bcrypt` for password hashing
- `intl` for dates and number formatting
- `window_manager` for window size
- `archive` (ZIP), `crypto` (checksum), `file_picker` (choose folder/file), `excel` (export)

## Architecture rules — SIMPLE, NO OVER-ENGINEERING
- Feature-first folders. No Clean Architecture layers, no use-cases, no abstract repositories.
- Each feature = `screens/` + `widgets/` + one `*_service.dart` (business logic + Drift queries) + `*_providers.dart`.
- Drift tables live in `lib/database/tables/`, one file per domain.
- All money/tax calculations go in pure Dart functions in `lib/core/calculations/` and **must have unit tests**.
- No code generation besides Drift/Riverpod. No packages unless needed.

```
lib/
  main.dart
  app.dart                 # MaterialApp, theme, router
  core/
    theme/  widgets/  utils/  calculations/  pdf/
  database/
    app_database.dart
    tables/
  features/
    auth/  settings/  eleveurs/  clients/  fournisseurs/
    produits/  stock/  ventes/  achats/  lait/
    caisse/  depenses/  dashboard/  rapports/  backup/
test/
```

## Non-negotiable business rules
1. **Stock is never stored as a number.** Current stock = initial stock + sum(IN movements) − sum(OUT movements), computed from `stock_movements`.
2. **Validated invoices are never edited or deleted.** Cancel only via an Avoir (credit note). Drafts can be edited.
3. **Sequential numbering without gaps** per document type and per year (`N° 01/2026`). The number is assigned only at validation, inside a DB transaction.
4. **Prices and tax rates are copied into document lines** at validation (old invoices must not change if a product price changes).
5. **Tax rates are in a settings table, never hard-coded**: TVA (0% exonéré / 19%), and Droit de timbre applied **only when payment mode = Espèces**. Implement the timbre as a configurable bracket table (default: 1%). The client's accountant will confirm the rates.
6. **One ledger per third party** (`tiers_movements`: debit/credit). A breeder taking feed on credit = debit; milk delivered = credit. The milk payment statement shows the net amount → this is the **compensation (المقاصة)** automatically.
7. Every amount is stored as integer **whole dinars (DA)** (int), never double — no centime subdivision; the cooperative never deals in fractional DA.
8. Every sensitive action (validate, cancel, delete, login, backup) is written to `audit_log`.

## Roles
- **ADMIN**: everything, including profit, users, settings, backup/restore.
- **GERANT**: everything except users and settings.
- **CAISSIER**: data entry only (milk, sales, expenses). Cannot see profit or dashboard financials.
Check permissions in services, not only by hiding buttons.

## UI guidelines
- Fixed left sidebar navigation; top bar with user + date.
- Dense data tables (not cards) with search, filters, date range.
- Big readable numbers. Keyboard shortcuts: F2 new sale, F3 milk entry, Ctrl+F search, Ctrl+P print.
- Forms: Enter moves to next field; Esc closes dialog.
- Light theme, one primary color (green), consistent spacing.

## Responsive rules
The app must work well from small laptop screens to large monitors, and when the window is resized.
- Minimum window size: 1024×640 (set with `window_manager`). Open maximized by default.
- Breakpoints in `lib/core/utils/responsive.dart`:
  - **Compact** < 1200 px: sidebar collapses to icons only (rail), forms in 1 column, dashboard cards 2 per row.
  - **Medium** 1200–1600 px: full sidebar, forms in 2 columns, dashboard cards 3 per row.
  - **Large** > 1600 px: full sidebar, forms in 3 columns, dashboard cards 4 per row, content max width 1800 px centered.
- Use `LayoutBuilder`, `Expanded`, `Flexible`, `Wrap`. **Never hard-code widths** of pages or tables.
- Data tables: horizontal scroll when too narrow, sticky header, less important columns hidden on Compact.
- Dialogs: max width 600–900 px depending on screen, scrollable content.
- Sale and milk entry screens: on Compact, the summary/totals panel moves below the lines instead of on the right.
- Text never overflows: use `ellipsis` + tooltip for long names.
- Test every screen at 1024×640, 1366×768 and 1920×1080 before finishing a phase.

## Working rules for Claude Code
- Work **phase by phase**. At the end of each phase: run `flutter analyze` and `flutter test`, fix all errors, then **stop and give me a short summary** (what was done, how to test it, what's next). Wait for my "OK" before the next phase.
- Seed demo data (5 breeders, 5 clients, 6 products) in debug mode so I can test.
- Keep files under ~300 lines; split widgets.
- Don't invent features not listed here; ask if unclear.

## Phases
**Phase 0 — Setup**
Create the Flutter Windows project, packages, folder structure, theme, sidebar layout with empty pages, Drift database with ALL tables (schema below), seed data.

**Phase 1 — Base**
Login screen, users & roles management, cooperative settings (logo, name, address, NIF, NIS, N° Article, RIB CPA, phone, tax rates), CRUD for: éleveurs, clients, fournisseurs, laiteries.

**Phase 2 — Stock**
Products (designation, unit Qx/Sac 50kg/Kg, purchase price, sale price, TVA, min stock), purchase entries (Bon d'entrée from supplier), stock movements, real-time stock state (initial + in − out = current) with min-stock alert.

**Phase 3 — Sales & invoicing** (most important)
Sales with lines, payment mode (Espèces / Chèque / Virement / Crédit), Bon de livraison + Facture, Avoir, numbering, HT / TVA / Timbre / TTC, amount in French words ("Arrêté la présente facture à la somme de…"), A4 PDF with full header/footer (coop info, client info incl. Carte Fellah/NIF/Article, vehicle plate + driver, print date/time, "Reçu par" and "Cachet et Signature" boxes), direct print. Stock decremented on validation.

**Phase 4 — Milk collection**
Daily entry per breeder (morning/evening liters, density optional, unit price base/subsidized), fast keyboard entry screen for many breeders per day, deliveries to dairies + gap calculation (collected vs delivered), monthly/half-month statement per breeder (liters × price + bonuses − feed credit = net to pay), payment recording, 80mm ticket PDF.

**Phase 5 — Finance**
Cash register (in/out/balance), expenses with categories (Salaires, CNAS, Carburant, Électricité, Loyer, Maintenance…), customer debts and payments, dashboard: turnover (feed sales + milk margin), gross profit (sales − cost of goods sold), net monthly profit (gross − expenses), charts.

**Phase 6 — Search & reports**
Global search on past operations; reports (sales, purchases, milk, stock, expenses, debts) by period, export PDF and Excel.

**Phase 7 — Security & deployment**
Full Backup & Restore module (see section "Backup & Restore"), Excel export of all data, audit log viewer, Windows installer (msix).
Note: add a basic manual "Sauvegarder maintenant" button already in **Phase 1** so the client's test data is never lost.

## Backup & Restore (Sauvegarde et Restauration)
A backup must contain **ALL data**: every table (users and passwords hashes, roles, settings, éleveurs, clients, fournisseurs, produits, stock, documents, milk, cash, expenses, audit log) **plus** files (cooperative logo, generated assets).
- Format: one file `ettahadi_backup_YYYY-MM-DD_HH-mm.etb` = ZIP containing `database.sqlite` (made with `VACUUM INTO`, safe while app is running) + `files/` + `manifest.json` (app version, schema version, date, user, record counts, SHA-256 checksum).
- **Manual backup**: button "Sauvegarder maintenant" → choose folder (or USB) → progress bar → success message with file path.
- **Automatic backup**: daily at app start/close (configurable time), to a local folder + to a USB drive if detected. Keep the last 30 (configurable).
- **Restore**: "Restaurer une sauvegarde" → pick `.etb` file → show manifest info (date, counts) → confirm with ADMIN password → **automatically make a safety backup of the current data first** → verify checksum and schema version → replace data → restart app.
- **Export**: export all data to Excel (one sheet per table, except password hashes) for the client's archives.
- Backup history screen: date, size, location, type (auto/manuel), status.
- Only ADMIN can restore. ADMIN and GERANT can create backups.
- Optional: encrypt backup ZIP with a password.
- Unit test: backup → restore → all record counts identical.

## Database schema (Phase 0 — create all tables)
- `users` (id, username, password_hash, full_name, role, active, created_at)
- `settings` (key, value)
- `tax_brackets` (id, type, min_amount, max_amount, rate)
- `eleveurs` (id, code, nom, prenom, carte_fellah, nif, article, telephone, adresse, active)
- `clients` (id, code, nom, adresse, carte_fellah, nif, nis, article, activite, telephone, is_eleveur_id nullable)
- `fournisseurs` (id, nom, adresse, nif, nis, article, rc, telephone)
- `laiteries` (id, nom, adresse, telephone)
- `produits` (id, code, designation, unite, prix_achat, prix_vente, tva_rate, stock_initial, stock_min, active)
- `produit_unites` (id, nom) — configurable list of units offered in the produit form (seeded with Qx/Sac 50kg/Kg); editable from Paramètres.
- `stock_movements` (id, produit_id, type IN/OUT/ADJUST, quantite, date, document_id, note)
- `documents` (id, type FACTURE/BL/AVOIR/BON_ENTREE, numero, annee, date, tiers_type, tiers_id, statut DRAFT/VALIDATED/CANCELLED, payment_mode, total_ht, total_tva, timbre, total_ttc, vehicule_matricule, chauffeur, avoir_of_id, created_by)
- `document_lines` (id, document_id, produit_id, designation, quantite, prix_unitaire, tva_rate, total_ht)
- `numbering` (doc_type, annee, last_number)
- `milk_collections` (id, eleveur_id, date, litres_matin, litres_soir, densite, prix_unitaire)
- `milk_deliveries` (id, laiterie_id, date, litres, prix_unitaire, note)
- `milk_statements` (id, eleveur_id, period_start, period_end, total_litres, montant_lait, primes, deduction_aliments, net, statut)
- `tiers_movements` (id, tiers_type, tiers_id, date, debit, credit, source_type, source_id, libelle)
- `cash_movements` (id, date, type IN/OUT, montant, source_type, source_id, libelle, user_id)
- `expense_categories` (id, nom)
- `expenses` (id, category_id, date, montant, libelle, payment_mode, user_id)
- `audit_log` (id, user_id, action, entity, entity_id, details, created_at)

All money columns = int (whole dinars, no centimes). All dates = DateTime.