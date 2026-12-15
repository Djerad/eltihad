/// Lait feature: daily milk entry, laiteries (dairies), deliveries and
/// breeder statements (CLAUDE.md Phase 4).
mixin LaitStringsMixin {
  bool get isAr;

  // LaitScreen tabs
  String get laitTabEntry => isAr ? 'التسجيل اليومي' : 'Saisie quotidienne';
  String get laitTabLaiteries => isAr ? 'المحالب' : 'Laiteries';
  String get laitTabDeliveries => isAr ? 'التسليمات' : 'Livraisons';
  String get laitTabStatements => isAr ? 'كشوفات الحساب' : 'Relevés';

  // LaiteriesScreen
  String get laitSearchLaiterie => isAr ? 'البحث عن محلب' : 'Rechercher une laiterie';
  String get laitNewLaiterie => isAr ? 'محلب جديد' : 'Nouvelle laiterie';
  String get laitNoLaiterie => isAr ? 'لا يوجد محلب.' : 'Aucune laiterie.';
  String get laitColNom => isAr ? 'الاسم' : 'Nom';
  String get laitColTelephone => isAr ? 'الهاتف' : 'Téléphone';
  String get laitColAdresse => isAr ? 'العنوان' : 'Adresse';
  String laitDeleteLaiterieTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get laitLaiterieDeleted => isAr ? 'تم حذف المحلب.' : 'Laiterie supprimée.';

  // LaiterieFormDialog
  String get laitLaiterieDialogNew => isAr ? 'محلب جديد' : 'Nouvelle laiterie';
  String get laitLaiterieDialogEdit => isAr ? 'تعديل المحلب' : 'Modifier la laiterie';
  String get laitFieldNomRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';

  // MilkDeliveriesScreen
  String get laitRefresh => isAr ? 'تحديث' : 'Rafraîchir';
  String get laitNewDelivery => isAr ? 'تسليم جديد' : 'Nouvelle livraison';
  String get laitNoDelivery => isAr ? 'لا يوجد تسليم.' : 'Aucune livraison.';
  String get laitColDate => isAr ? 'التاريخ' : 'Date';
  String get laitColLaiterie => isAr ? 'المحلب' : 'Laiterie';
  String get laitColLitres => isAr ? 'اللترات' : 'Litres';
  String get laitColPrixUnitaire => isAr ? 'السعر الوحدوي' : 'Prix unitaire';
  String get laitColNote => isAr ? 'ملاحظة' : 'Note';
  String laitGapLabel(String monthLabel) =>
      isAr ? 'الفرق بين المجمّع والمُسلَّم ($monthLabel)' : 'Écart collecté/livré ($monthLabel)';
  String get laitDeleteDeliveryTitle => isAr ? 'حذف هذا التسليم؟' : 'Supprimer cette livraison ?';
  String get laitDeliveryDeleted => isAr ? 'تم حذف التسليم.' : 'Livraison supprimée.';
  String get laitTooltipPrintDeliveryInvoice => isAr ? 'طباعة الفاتورة' : 'Imprimer la facture';

  // MilkDeliveryFormDialog
  String get laitDeliveryDialogNew => isAr ? 'تسليم جديد' : 'Nouvelle livraison';
  String get laitDeliveryDialogEdit => isAr ? 'تعديل التسليم' : 'Modifier la livraison';
  String get laitFieldLaiterieRequired => isAr ? 'المحلب مطلوب' : 'Laiterie requise';
  String get laitFieldPrixUnitaireDa => isAr ? 'السعر الوحدوي (دج)' : 'Prix unitaire (DA)';
  String get laitInvalidValue => isAr ? 'قيمة غير صالحة' : 'Valeur invalide';
  String get laitAvailableMilk => isAr ? 'الحليب المتوفر' : 'Lait disponible';

  // MilkEntryScreen (fast keyboard entry)
  String get laitPriceBase => isAr ? 'القاعدي' : 'Base';
  String get laitPriceSubventionne => isAr ? 'المدعّم' : 'Subventionné';
  String get laitTotalDuJour => isAr ? 'إجمالي اليوم' : 'Total du jour';
  String laitActiveEleveursCount(int count) {
    if (isAr) return '$count مربّي نشط';
    return '$count éleveur${count > 1 ? 's' : ''} actif${count > 1 ? 's' : ''}';
  }

  String get laitNoActiveEleveur => isAr ? 'لا يوجد مربّي نشط.' : 'Aucun éleveur actif.';
  String get laitEntrySaved => isAr ? 'تم تسجيل الإدخال اليومي.' : 'Saisie du jour enregistrée.';
  String get laitFieldMatin => isAr ? 'الصباح (ل)' : 'Matin (L)';
  String get laitFieldSoir => isAr ? 'المساء (ل)' : 'Soir (L)';
  String get laitFieldDensite => isAr ? 'الكثافة' : 'Densité';
  String get laitFieldSubv => isAr ? 'مدعّم' : 'Subv.';

  // MilkStatementsScreen
  String get laitNewStatement => isAr ? 'كشف حساب جديد' : 'Nouveau relevé';
  String get laitNoStatement => isAr ? 'لا يوجد كشف حساب.' : 'Aucun relevé.';
  String get laitColEleveur => isAr ? 'المربّي' : 'Éleveur';
  String get laitColPeriode => isAr ? 'الفترة' : 'Période';
  String get laitColMontantLait => isAr ? 'مبلغ الحليب' : 'Montant lait';
  String get laitColPrimes => isAr ? 'العلاوات' : 'Primes';
  String get laitColDeduction => isAr ? 'الاقتطاع' : 'Déduction';
  String get laitColNet => isAr ? 'الصافي' : 'Net';
  String get laitColStatut => isAr ? 'الحالة' : 'Statut';
  String get laitTooltipEditPrimes => isAr ? 'تعديل العلاوات' : 'Modifier les primes';
  String get laitTooltipValidate => isAr ? 'تصديق' : 'Valider';
  String get laitTooltipRecordPayment => isAr ? 'تسجيل الدفع' : 'Enregistrer le paiement';
  String get laitTooltipPrintTicket => isAr ? 'طباعة الوصل' : 'Imprimer le ticket';
  String get laitStatusPaid => isAr ? 'مدفوع' : 'Payé';
  String get laitStatusValidated => isAr ? 'مصدّق' : 'Validé';
  String get laitStatusDraft => isAr ? 'مسودة' : 'Brouillon';
  String get laitValidateStatementTitle => isAr ? 'تصديق هذا الكشف؟' : 'Valider ce relevé ?';
  String get laitValidateStatementMessage => isAr
      ? 'سيُضاف مبلغ الحليب كدائن في حساب المربّي. هذا الإجراء نهائي.'
      : "Le montant du lait sera crédité au compte de l'éleveur. Cette action est définitive.";
  String get laitStatementValidated => isAr ? 'تم تصديق الكشف.' : 'Relevé validé.';
  String get laitErrorValidating => isAr ? 'خطأ أثناء التصديق.' : 'Erreur lors de la validation.';
  String get laitDeleteDraftTitle => isAr ? 'حذف هذه المسودة؟' : 'Supprimer ce brouillon ?';
  String get laitDraftDeleted => isAr ? 'تم حذف المسودة.' : 'Brouillon supprimé.';
  String get laitDeleteStatementTitle =>
      isAr ? 'حذف هذا الكشف؟' : 'Supprimer ce relevé ?';
  String get laitDeleteStatementMessage => isAr
      ? 'سيُلغى أي دفع وأي قيد في الحساب (المقاصة) المرتبط بهذا الكشف. هذا الإجراء نهائي.'
      : "Tout paiement et toute compensation liés à ce relevé seront annulés. Cette action est définitive.";
  String get laitStatementDeleted => isAr ? 'تم حذف الكشف.' : 'Relevé supprimé.';
  String get laitRecordPaymentTitle => isAr ? 'تسجيل الدفع؟' : 'Enregistrer le paiement ?';
  String laitRecordPaymentMessagePositive(String amount) =>
      isAr ? 'سيُسجَّل دفع بمبلغ $amount في الصندوق.' : 'Un paiement de $amount sera enregistré en caisse.';
  String get laitRecordPaymentMessageZero => isAr
      ? 'لا يوجد مبلغ للدفع (الرصيد صفر أو سالب)؛ سيُعلَّم الكشف كمدفوع فقط.'
      : "Aucun montant n'est à payer (solde nul ou négatif) ; le relevé sera simplement marqué payé.";
  String get laitPaymentRecorded => isAr ? 'تم تسجيل الدفع.' : 'Paiement enregistré.';
  String get laitErrorRecordingPayment =>
      isAr ? 'خطأ أثناء تسجيل الدفع.' : "Erreur lors de l'enregistrement du paiement.";
  String get laitFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';

  // Payment mode — translate only the display text, the stored value
  // ('Espèces', 'Chèque', 'Virement', 'Crédit') never changes. Same
  // mapping as `achatsPaymentModeLabel`/`ventesPaymentModeLabel`,
  // duplicated since each feature's strings live in their own mixin.
  String laitPaymentModeLabel(String? mode) {
    if (mode == null) return '-';
    if (!isAr) return mode;
    switch (mode) {
      case 'Espèces':
        return 'نقدا';
      case 'Chèque':
        return 'شيك';
      case 'Virement':
        return 'تحويل بنكي';
      case 'Crédit':
        return 'دين (أجل)';
      default:
        return mode;
    }
  }
  String get laitErrorPrinting => isAr ? 'خطأ أثناء الطباعة.' : "Erreur lors de l'impression.";

  // MilkStatementFormDialog
  String get laitStatementDialogEdit => isAr ? 'تعديل الكشف (مسودة)' : 'Modifier le relevé (brouillon)';
  String get laitStatementDialogNew => isAr ? 'كشف حساب جديد' : 'Nouveau relevé';
  String get laitStatementEditLocked => isAr
      ? 'لا يمكن تعديل المربّي والفترة بالنسبة لهذه المسودة.'
      : 'Éleveur et période ne peuvent plus être modifiés pour ce brouillon.';
  String get laitFieldEleveurRequired => isAr ? 'المربّي مطلوب' : 'Éleveur requis';
  String get laitFieldPeriodeDu => isAr ? 'من' : 'Du';
  String get laitFieldPeriodeAu => isAr ? 'إلى' : 'Au';
  String get laitFieldPrimesDa => isAr ? 'العلاوات (دج)' : 'Primes (DA)';
  String get laitGenerate => isAr ? 'توليد' : 'Générer';
}
