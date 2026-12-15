/// Clients: list screen (with balance), create/edit form, ledger history
/// dialog and payment-recording dialog.
mixin ClientsStringsMixin {
  bool get isAr;

  // ClientsScreen
  String get clientsSearchHint => isAr ? 'بحث عن عميل (الاسم، الرمز)' : 'Rechercher un client (nom, code)';
  String get clientsNewLabel => isAr ? 'عميل جديد' : 'Nouveau client';
  String get clientsEmptyLabel => isAr ? 'لا يوجد عميل.' : 'Aucun client.';
  String get clientsFieldCode => isAr ? 'الرمز' : 'Code';
  String get clientsFieldNom => isAr ? 'الاسم' : 'Nom';
  String get clientsFieldActivite => isAr ? 'النشاط' : 'Activité';
  String get clientsFieldTelephone => isAr ? 'الهاتف' : 'Téléphone';
  String get clientsColSolde => isAr ? 'الرصيد' : 'Solde';
  String get clientsHistoryTooltip => isAr ? 'السجل' : 'Historique';
  String get clientsPaymentTooltip => isAr ? 'تسجيل دفعة' : 'Enregistrer un paiement';
  String clientsDeleteTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get clientsDeleted => isAr ? 'تم حذف العميل.' : 'Client supprimé.';

  // ClientFormDialog
  String get clientsEditTitle => isAr ? 'تعديل العميل' : 'Modifier le client';
  String get clientsCodeRequired => isAr ? 'الرمز مطلوب' : 'Code requis';
  String get clientsNomRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';
  String get clientsFieldAdresse => isAr ? 'العنوان' : 'Adresse';
  String get clientsFieldCarteFellah => isAr ? 'بطاقة الفلاح' : 'Carte Fellah';
  String get clientsFieldNif => isAr ? 'الرقم الجبائي (NIF)' : 'NIF';
  String get clientsFieldNis => isAr ? 'الرقم الإحصائي (NIS)' : 'NIS';
  String get clientsFieldArticle => isAr ? 'رقم المقال (Article)' : "N° Article";
  String get clientsFieldEleveurLink => isAr ? 'مربّي مرتبط (اختياري)' : 'Éleveur lié (optionnel)';
  String get clientsEleveurLinkNone => isAr ? 'لا شيء — عميل فقط' : 'Aucun — client uniquement';
  String get clientsLinkedEleveurTooltip => isAr ? 'مرتبط بمربّي' : 'Lié à un éleveur';

  // ClientHistoryDialog
  String clientsHistoryTitle(String nom) => isAr ? 'السجل — $nom' : 'Historique — $nom';
  String get clientsNoMovements => isAr ? 'لا توجد حركة.' : 'Aucun mouvement.';
  String get clientsDebitLabel => isAr ? 'مدين' : 'Débit';
  String get clientsCreditLabel => isAr ? 'دائن' : 'Crédit';
  String get clientsCloseLabel => isAr ? 'إغلاق' : 'Fermer';

  // ClientPaymentDialog
  String clientsPaymentTitle(String nom) => isAr ? 'دفعة — $nom' : 'Paiement — $nom';
  String get clientsCurrentBalanceLabel => isAr ? 'الرصيد الحالي :' : 'Solde actuel :';
  String get clientsFieldMontantPaye => isAr ? 'المبلغ المدفوع (دج)' : 'Montant payé (DA)';
  String get clientsInvalidMontant => isAr ? 'مبلغ غير صالح' : 'Montant invalide';
  String get clientsMontantExceedsBalance =>
      isAr ? 'لا يمكن أن يتجاوز المبلغ الرصيد الحالي' : 'Le montant ne peut pas dépasser le solde actuel';
  String get clientsFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';
  String get clientsFieldLibelle => isAr ? 'البيان (اختياري)' : 'Libellé (optionnel)';
}
