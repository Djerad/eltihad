/// Stock: stock state screen, adjustment dialog and movement history
/// dialog.
mixin StockStringsMixin {
  bool get isAr;

  // StockScreen
  String get stockSearchHint =>
      isAr ? 'البحث عن منتج (الرمز، التسمية)' : 'Rechercher un produit (code, désignation)';
  String get stockEmpty => isAr ? 'لا يوجد منتج.' : 'Aucun produit.';
  String get stockColCode => isAr ? 'الرمز' : 'Code';
  String get stockColDesignation => isAr ? 'التسمية' : 'Désignation';
  String get stockColUnite => isAr ? 'الوحدة' : 'Unité';
  String get stockColCurrent => isAr ? 'المخزون الحالي' : 'Stock actuel';
  String get stockColMin => isAr ? 'المخزون الأدنى' : 'Stock minimum';
  String get stockColAlert => isAr ? 'تنبيه' : 'Alerte';
  String get stockLowStock => isAr ? 'مخزون منخفض' : 'Stock bas';
  String get stockTooltipHistory => isAr ? 'السجل' : 'Historique';
  String get stockTooltipAdjustment => isAr ? 'تسوية' : 'Ajustement';

  // StockAdjustmentDialog
  String stockAdjustTitle(String designation) =>
      isAr ? 'تسوية المخزون — $designation' : 'Ajustement de stock — $designation';
  String get stockFieldQuantite => isAr ? 'الكمية الجديدة' : 'Nouvelle quantité';
  String stockCurrentStockLabel(String current) => isAr ? 'المخزون الحالي : $current' : 'Stock actuel : $current';
  String get stockInvalidQuantite => isAr ? 'كمية غير صالحة' : 'Quantité invalide';
  String get stockQuantiteUnchanged =>
      isAr ? 'أدخل كمية مختلفة عن المخزون الحالي' : "Entrez une quantité différente du stock actuel";
  String get stockFieldMotif => isAr ? 'السبب (جرد، كسر...)' : 'Motif (inventaire, casse...)';
  String get stockValidate => isAr ? 'تأكيد' : 'Valider';

  // StockHistoryDialog
  String stockHistoryTitle(String designation) =>
      isAr ? 'السجل — $designation' : 'Historique — $designation';
  String get stockNoMovements => isAr ? 'لا توجد حركة.' : 'Aucun mouvement.';
  String get stockMovementIn => isAr ? 'دخول' : 'Entrée';
  String get stockMovementOut => isAr ? 'خروج' : 'Sortie';
  String get stockMovementAdjust => isAr ? 'تسوية' : 'Ajustement';
  String get stockClose => isAr ? 'إغلاق' : 'Fermer';

  /// Display label for a product's unit (`Qx` / `Sac 50kg` / `Kg`). The
  /// underlying stored value never changes — only how it is shown to the
  /// user.
  String stockUniteLabel(String unite) {
    if (!isAr) return unite;
    switch (unite) {
      case 'Qx':
        return 'قنطار';
      case 'Sac 50kg':
        return 'كيس 50 كغ';
      case 'Kg':
        return 'كغ';
      default:
        return unite;
    }
  }
}
