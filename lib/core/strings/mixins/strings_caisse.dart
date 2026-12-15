/// Caisse (cash register): balance, movement history, manual movement
/// dialog.
mixin CaisseStringsMixin {
  bool get isAr;

  // CaisseScreen
  String get caisseBalanceLabel => isAr ? 'رصيد الصندوق : ' : 'Solde caisse : ';
  String get caisseBalanceLoadError => isAr ? 'خطأ' : 'Erreur';
  String get caisseManualMovementButton => isAr ? 'عملية يدوية' : 'Mouvement manuel';
  String get caisseNoMovements => isAr ? 'لا توجد عملية صندوق.' : 'Aucun mouvement de caisse.';
  String get caisseColDate => isAr ? 'التاريخ' : 'Date';
  String get caisseColType => isAr ? 'النوع' : 'Type';
  String get caisseColAmount => isAr ? 'المبلغ' : 'Montant';
  String get caisseColSource => isAr ? 'المصدر' : 'Origine';
  String get caisseColLabel => isAr ? 'البيان' : 'Libellé';
  String get caisseTypeIn => isAr ? 'دخول' : 'Entrée';
  String get caisseTypeOut => isAr ? 'خروج' : 'Sortie';
  String get caisseSourceVente => isAr ? 'بيع' : 'Vente';
  String get caisseSourceDepense => isAr ? 'مصروف' : 'Dépense';
  String get caisseSourceMilkPayment => isAr ? 'دفع ثمن الحليب' : 'Paiement lait';
  String get caisseSourceClientPayment => isAr ? 'دفع العميل' : 'Paiement client';
  String get caisseSourceAvoir => isAr ? 'إشعار دائن' : 'Avoir';
  String get caisseSourceManuel => isAr ? 'يدوي' : 'Manuel';
  String get caisseSourceAchat => isAr ? 'شراء' : 'Achat';
  String get caisseSourceFournisseurPayment => isAr ? 'دفع للمورد' : 'Paiement fournisseur';
  String get caisseSourceRetourAchat => isAr ? 'مرتجع للمورد' : 'Retour fournisseur';

  // CashMovementFormDialog
  String get caisseDialogTitle => isAr ? 'عملية صندوق' : 'Mouvement de caisse';
  String get caisseFieldAmount => isAr ? 'المبلغ (دج)' : 'Montant (DA)';
  String get caisseAmountInvalid => isAr ? 'مبلغ غير صالح' : 'Montant invalide';
  String get caisseFieldLabel => isAr ? 'البيان' : 'Libellé';
  String get caisseLabelRequired => isAr ? 'البيان مطلوب' : 'Libellé requis';
}
