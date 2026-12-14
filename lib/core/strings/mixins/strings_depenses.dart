/// Dépenses (expenses) and their categories.
mixin DepensesStringsMixin {
  bool get isAr;

  // DepensesScreen tabs
  String get depensesTabExpenses => isAr ? 'المصاريف' : 'Dépenses';
  String get depensesTabCategories => isAr ? 'الفئات' : 'Catégories';

  // ExpenseCategoriesTab
  String get depensesCategoryNew => isAr ? 'فئة جديدة' : 'Nouvelle catégorie';
  String get depensesNoCategories => isAr ? 'لا توجد فئة.' : 'Aucune catégorie.';
  String depensesDeleteCategoryTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get depensesCategoryDeleted => isAr ? 'تم حذف الفئة.' : 'Catégorie supprimée.';

  // ExpenseCategoryFormDialog
  String get depensesFieldNom => isAr ? 'الاسم' : 'Nom';
  String get depensesNomRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';

  // ExpenseFormDialog
  String get depensesExpenseNew => isAr ? 'مصروف جديد' : 'Nouvelle dépense';
  String get depensesFieldCategory => isAr ? 'الفئة' : 'Catégorie';
  String get depensesCategoryRequired => isAr ? 'الفئة مطلوبة' : 'Catégorie requise';
  String get depensesFieldDate => isAr ? 'التاريخ' : 'Date';
  String get depensesFieldAmount => isAr ? 'المبلغ (دج)' : 'Montant (DA)';
  String get depensesAmountInvalid => isAr ? 'مبلغ غير صالح' : 'Montant invalide';
  String get depensesFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';
  String get depensesFieldLibelle => isAr ? 'البيان' : 'Libellé';

  /// Display label for a stored expense payment-mode value ('Espèces',
  /// 'Chèque', 'Virement' — see `expensePaymentModes` in
  /// `depenses_service.dart`). The stored value itself is never translated
  /// (CLAUDE.md rule: payment mode is a business value, not just a label).
  String depensesPaymentModeLabel(String? mode) {
    if (!isAr) return mode ?? '-';
    switch (mode) {
      case 'Espèces':
        return 'نقدا';
      case 'Chèque':
        return 'شيك';
      case 'Virement':
        return 'تحويل بنكي';
      default:
        return mode ?? '-';
    }
  }

  // ExpensesTab
  String get depensesNoExpenses => isAr ? 'لا توجد مصاريف.' : 'Aucune dépense.';
  String get depensesColDate => isAr ? 'التاريخ' : 'Date';
  String get depensesColCategory => isAr ? 'الفئة' : 'Catégorie';
  String get depensesColAmount => isAr ? 'المبلغ' : 'Montant';
  String get depensesColPaymentMode => isAr ? 'الدفع' : 'Paiement';
  String get depensesColLabel => isAr ? 'البيان' : 'Libellé';
  String get depensesDeleteExpenseTitle => isAr ? 'حذف هذا المصروف؟' : 'Supprimer cette dépense ?';
  String get depensesExpenseDeleted => isAr ? 'تم حذف المصروف.' : 'Dépense supprimée.';
}
