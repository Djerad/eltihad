/// Fournisseurs (suppliers): list screen and create/edit form dialog.
mixin FournisseursStringsMixin {
  bool get isAr;

  // FournisseursScreen
  String get fournisseursSearchHint => isAr ? 'بحث عن مورّد' : 'Rechercher un fournisseur';
  String get fournisseursNewLabel => isAr ? 'مورّد جديد' : 'Nouveau fournisseur';
  String get fournisseursEmptyLabel => isAr ? 'لا يوجد مورّد.' : 'Aucun fournisseur.';
  String get fournisseursFieldNom => isAr ? 'الاسم' : 'Nom';
  String get fournisseursFieldRc => isAr ? 'السجل التجاري (RC)' : 'RC';
  String get fournisseursFieldTelephone => isAr ? 'الهاتف' : 'Téléphone';
  String get fournisseursFieldAdresse => isAr ? 'العنوان' : 'Adresse';
  String get fournisseursColSolde => isAr ? 'الرصيد' : 'Solde';
  String get fournisseursHistoryTooltip => isAr ? 'السجل' : 'Historique';
  String get fournisseursPaymentTooltip => isAr ? 'تسجيل دفعة' : 'Enregistrer un paiement';
  String fournisseursDeleteTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get fournisseursDeleted => isAr ? 'تم حذف المورّد.' : 'Fournisseur supprimé.';

  // FournisseurFormDialog
  String get fournisseursEditTitle => isAr ? 'تعديل المورّد' : 'Modifier le fournisseur';
  String get fournisseursNomRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';
  String get fournisseursFieldNif => isAr ? 'الرقم الجبائي (NIF)' : 'NIF';
  String get fournisseursFieldNis => isAr ? 'الرقم الإحصائي (NIS)' : 'NIS';
  String get fournisseursFieldArticle => isAr ? 'رقم المقال (Article)' : "N° Article";

  // FournisseurHistoryDialog
  String fournisseursHistoryTitle(String nom) => isAr ? 'السجل — $nom' : 'Historique — $nom';
  String get fournisseursNoMovements => isAr ? 'لا توجد حركة.' : 'Aucun mouvement.';
  String get fournisseursDebitLabel => isAr ? 'مدين' : 'Débit';
  String get fournisseursCreditLabel => isAr ? 'دائن' : 'Crédit';
  String get fournisseursCloseLabel => isAr ? 'إغلاق' : 'Fermer';

  // FournisseurPaymentDialog
  String fournisseursPaymentTitle(String nom) => isAr ? 'دفعة — $nom' : 'Paiement — $nom';
  String get fournisseursCurrentBalanceLabel => isAr ? 'الرصيد الحالي :' : 'Solde actuel :';
  String get fournisseursFieldMontantPaye => isAr ? 'المبلغ المدفوع (دج)' : 'Montant payé (DA)';
  String get fournisseursInvalidMontant => isAr ? 'مبلغ غير صالح' : 'Montant invalide';
  String get fournisseursMontantExceedsBalance =>
      isAr ? 'لا يمكن أن يتجاوز المبلغ الرصيد الحالي' : 'Le montant ne peut pas dépasser le solde actuel';
  String get fournisseursFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';
  String get fournisseursFieldLibelle => isAr ? 'البيان (اختياري)' : 'Libellé (optionnel)';
}
