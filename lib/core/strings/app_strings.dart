import 'mixins/strings_achats.dart';
import 'mixins/strings_backup.dart';
import 'mixins/strings_caisse.dart';
import 'mixins/strings_clients.dart';
import 'mixins/strings_dashboard.dart';
import 'mixins/strings_depenses.dart';
import 'mixins/strings_eleveurs.dart';
import 'mixins/strings_fournisseurs.dart';
import 'mixins/strings_lait.dart';
import 'mixins/strings_produits.dart';
import 'mixins/strings_rapports.dart';
import 'mixins/strings_settings.dart';
import 'mixins/strings_shell.dart';
import 'mixins/strings_stock.dart';
import 'mixins/strings_ventes.dart';
import 'mixins/strings_virements.dart';

/// Bilingual (French/Arabic) UI strings for the whole app.
///
/// Each feature's translations live in their own mixin file under
/// `mixins/`, so this class stays a thin composition point — add a new
/// feature's strings by writing `mixins/strings_<feature>.dart` and mixing
/// it in here, without touching anyone else's translations.
///
/// Exception (CLAUDE.md "la facture ... en français uniquement"): the
/// printed Facture, Bon de livraison and Avoir documents built in
/// `core/pdf/invoice_pdf.dart` are NOT part of this system and stay
/// hardcoded French regardless of the selected language.
class AppStrings
    with
        ShellStringsMixin,
        SettingsStringsMixin,
        EleveursStringsMixin,
        ClientsStringsMixin,
        FournisseursStringsMixin,
        ProduitsStringsMixin,
        StockStringsMixin,
        VentesStringsMixin,
        AchatsStringsMixin,
        LaitStringsMixin,
        CaisseStringsMixin,
        DepensesStringsMixin,
        DashboardStringsMixin,
        RapportsStringsMixin,
        BackupStringsMixin,
        VirementsStringsMixin {
  const AppStrings(this.isAr);

  @override
  final bool isAr;
}
