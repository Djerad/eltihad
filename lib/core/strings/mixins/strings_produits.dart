/// Produits: product list screen and the create/edit product dialog.
mixin ProduitsStringsMixin {
  bool get isAr;

  // ProduitsScreen
  String get produitsSearchHint =>
      isAr ? 'البحث عن منتج (الرمز، التسمية)' : 'Rechercher un produit (code, désignation)';
  String get produitsNewProduct => isAr ? 'منتج جديد' : 'Nouveau produit';
  String get produitsEmpty => isAr ? 'لا يوجد منتج.' : 'Aucun produit.';
  String get produitsColCode => isAr ? 'الرمز' : 'Code';
  String get produitsColDesignation => isAr ? 'التسمية' : 'Désignation';
  String get produitsColUnite => isAr ? 'الوحدة' : 'Unité';
  String get produitsColPrixAchat => isAr ? 'سعر الشراء' : "Prix d'achat";
  String get produitsColPrixVente => isAr ? 'سعر البيع' : 'Prix de vente';
  String get produitsColTva => 'TVA';
  String get produitsColStatut => isAr ? 'الحالة' : 'Statut';
  String get produitsStatusActive => isAr ? 'نشط' : 'Actif';
  String get produitsStatusInactive => isAr ? 'غير نشط' : 'Inactif';
  String produitsDeleteTitle(String designation) =>
      isAr ? 'حذف "$designation"؟' : 'Supprimer "$designation" ?';
  String get produitsDeleted => isAr ? 'تم حذف المنتج.' : 'Produit supprimé.';

  // ProduitFormDialog
  String get produitsDialogNew => isAr ? 'منتج جديد' : 'Nouveau produit';
  String get produitsDialogEdit => isAr ? 'تعديل المنتج' : 'Modifier le produit';
  String get produitsCodeRequired => isAr ? 'الرمز مطلوب' : 'Code requis';
  String get produitsDesignationRequired => isAr ? 'التسمية مطلوبة' : 'Désignation requise';
  String get produitsUniteRequired => isAr ? 'الوحدة مطلوبة' : 'Unité requise';
  String get produitsFieldTva => isAr ? 'الرسم على القيمة المضافة (%)' : 'TVA (%)';
  String get produitsFieldPrixAchat => isAr ? 'سعر الشراء (دج)' : "Prix d'achat (DA)";
  String get produitsFieldPrixVente => isAr ? 'سعر البيع (دج)' : 'Prix de vente (DA)';
  String get produitsFieldStockInitial => isAr ? 'المخزون الابتدائي' : 'Stock initial';
  String get produitsFieldStockMin => isAr ? 'المخزون الأدنى (تنبيه)' : 'Stock minimum (alerte)';
  String get produitsInvalidAmount => isAr ? 'مبلغ غير صالح' : 'Montant invalide';

  /// Display label for a product's unit (`Qx` / `Sac 50kg` / `Kg`). The
  /// underlying stored value never changes — only how it is shown to the
  /// user.
  String produitsUniteLabel(String unite) {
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
