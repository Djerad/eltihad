/// Rapports screen: report type/period filters, the shared report table
/// (export buttons, empty state) and the global search tab (CLAUDE.md
/// Phase 6). The exported PDF/Excel FILE contents stay out of scope here
/// (see `core/pdf/report_pdf.dart` and `core/excel/report_excel.dart`).
mixin RapportsStringsMixin {
  bool get isAr;

  // RapportsScreen tabs
  String get rapportsSearchTabLabel => isAr ? 'البحث الشامل' : 'Recherche globale';

  // ReportsTab filters
  String get rapportsFilterType => isAr ? 'التقرير' : 'Rapport';
  String get rapportsFilterFrom => isAr ? 'من' : 'Du';
  String get rapportsFilterTo => isAr ? 'إلى' : 'Au';
  String get rapportsFilterToBalance => isAr ? 'إلى (تاريخ الرصيد)' : 'Au (date du solde)';
  String get rapportsRefresh => isAr ? 'تحديث' : 'Rafraîchir';
  String rapportsPeriodRange(String start, String end) =>
      isAr ? 'من $start إلى $end' : 'Du $start au $end';
  String rapportsPeriodBalanceAsOf(String date) => isAr ? 'الرصيد في $date' : 'Solde au $date';

  /// Report-type dropdown/title label. [key] is the `ReportType` enum's
  /// `.name` (ventes/achats/lait/stock/depenses/creances) — kept as a plain
  /// string here so this strings file does not need to import the
  /// `rapports_service.dart` enum type.
  String rapportsTypeLabel(String key) {
    switch (key) {
      case 'ventes':
        return isAr ? 'المبيعات' : 'Ventes';
      case 'achats':
        return isAr ? 'المشتريات' : 'Achats';
      case 'lait':
        return isAr ? 'الحليب' : 'Lait';
      case 'stock':
        return isAr ? 'المخزون' : 'Stock';
      case 'depenses':
        return isAr ? 'المصاريف' : 'Dépenses';
      case 'creances':
        return isAr ? 'الديون' : 'Créances';
      default:
        return key;
    }
  }

  // ReportTable
  String get rapportsExportPdf => 'PDF';
  String get rapportsExportExcel => 'Excel';
  String get rapportsNoDataForPeriod =>
      isAr ? 'لا توجد بيانات لهذه الفترة.' : 'Aucune donnée pour cette période.';
  String get rapportsExportPdfError => isAr ? 'خطأ أثناء تصدير PDF.' : "Erreur lors de l'export PDF.";
  String get rapportsExportExcelError =>
      isAr ? 'خطأ أثناء تصدير Excel.' : "Erreur lors de l'export Excel.";
  String rapportsExcelCreated(String path) =>
      isAr ? 'تم إنشاء ملف Excel: $path' : 'Fichier Excel créé : $path';

  // GlobalSearchTab
  String get rapportsSearchHint =>
      isAr ? 'بحث عن عميل، مورّد، مربّي، رقم، فئة...' : 'Rechercher un client, fournisseur, éleveur, numéro, catégorie...';
  String get rapportsSearchPlaceholder =>
      isAr ? 'اكتب للبحث في العمليات السابقة.' : 'Tapez pour rechercher dans les opérations passées.';
  String get rapportsNoResults => isAr ? 'لا توجد نتيجة.' : 'Aucun résultat.';
}
