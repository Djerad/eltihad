/// Tableau de bord (dashboard): finance cards, turnover chart and the
/// screen's own refresh/error text (CLAUDE.md Phase 5).
mixin DashboardStringsMixin {
  bool get isAr;

  // Header
  String get dashboardRefresh => isAr ? 'تحديث' : 'Rafraîchir';

  // Finance cards
  String get dashboardTurnover => isAr ? 'رقم الأعمال' : "Chiffre d'affaires";
  String dashboardTurnoverSubtitle(String amount) =>
      isAr ? 'منها هامش الحليب: $amount' : 'dont marge lait : $amount';
  String get dashboardGrossProfit => isAr ? 'الربح الإجمالي' : 'Bénéfice brut';
  String get dashboardGrossProfitSubtitle =>
      isAr ? 'المبيعات − تكلفة البضائع' : 'ventes − coût des marchandises';
  String get dashboardNetProfit => isAr ? 'الربح الصافي للشهر' : 'Bénéfice net du mois';
  String dashboardNetProfitSubtitle(String amount) =>
      isAr ? 'الإجمالي − المصاريف ($amount)' : 'brut − dépenses ($amount)';
  String get dashboardCashBalance => isAr ? 'رصيد الصندوق' : 'Solde caisse';
  String get dashboardClientDebts => isAr ? 'ديون العملاء' : 'Créances clients';

  // Turnover chart
  String get dashboardTurnoverChartTitle =>
      isAr ? 'رقم الأعمال (آخر 6 أشهر)' : "Chiffre d'affaires (6 derniers mois)";
}
