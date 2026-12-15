/// Achats screen and dialog (Bon d'entrée creation and listing).
mixin AchatsStringsMixin {
  bool get isAr;

  // AchatsScreen — header & empty state (also reused as the new-entry
  // dialog title, since the French text is identical in both places).
  String get achatsNewEntryButton => isAr ? 'سند دخول جديد' : "Nouveau bon d'entrée";
  String get achatsNoEntries => isAr ? 'لا يوجد سند دخول.' : "Aucun bon d'entrée.";

  // AchatsScreen — table columns
  String get achatsColType => isAr ? 'النوع' : 'Type';
  String get achatsColNumero => isAr ? 'الرقم' : 'N°';
  String get achatsColDate => isAr ? 'التاريخ' : 'Date';
  String get achatsColFournisseur => isAr ? 'المورد' : 'Fournisseur';
  String get achatsColTotalTtc => isAr ? 'المجموع شامل الرسم' : 'Total TTC';
  String get achatsColStatut => isAr ? 'الحالة' : 'Statut';

  // Status / document type labels shown on screen (chips, cells)
  String get achatsStatusDraft => isAr ? 'مسودة' : 'Brouillon';
  String get achatsStatusValidated => isAr ? 'مصادق عليها' : 'Validé';
  String get achatsTypeBonEntree => isAr ? 'سند دخول' : "Bon d'entrée";
  String get achatsTypeRetour => isAr ? 'مرتجع للمورد' : 'Retour fournisseur';
  String achatsRetourCancelsBonEntree(String reference) =>
      isAr ? 'يلغي سند الدخول $reference' : "Annule le bon d'entrée $reference";

  // Row actions
  String get achatsView => isAr ? 'عرض' : 'Voir';
  String get achatsValidateAction => isAr ? 'تصديق' : 'Valider';
  String get achatsPrintAction => isAr ? 'طباعة' : 'Imprimer';
  String get achatsErrorPrinting => isAr ? 'خطأ أثناء الطباعة.' : "Erreur lors de l'impression.";
  String get achatsCreateRetourTooltip => isAr ? 'إنشاء مرتجع (إلغاء)' : 'Créer un retour (annuler)';
  String get achatsAlreadyCancelledByRetour =>
      isAr ? 'تم إلغاؤه بمرتجع مسبقًا' : 'Déjà annulé par un retour';

  // Create Retour confirm dialog
  String get achatsCreateRetourTitle =>
      isAr ? "إلغاء سند الدخول هذا بمرتجع؟" : "Annuler ce bon d'entrée par un retour ?";
  String get achatsCreateRetourMessage => isAr
      ? 'سيتم سحب المخزون وإلغاء دين أو دفعة المورد. هذا الإجراء نهائي.'
      : 'Le stock sera repris et la dette ou le paiement du fournisseur sera annulé. Cette action est définitive.';
  String get achatsCreateRetourConfirmLabel => isAr ? 'إنشاء مرتجع' : 'Créer un retour';
  String get achatsRetourCreated => isAr ? 'تم إنشاء المرتجع.' : 'Retour créé.';
  String get achatsErrorCreatingRetour =>
      isAr ? 'خطأ أثناء إنشاء المرتجع.' : "Erreur lors de la création du retour.";

  // Validate confirm dialog
  String get achatsValidateTitle => isAr ? 'تصديق سند الدخول هذا؟' : "Valider ce bon d'entrée ?";
  String get achatsValidateMessage => isAr
      ? 'سيتم تخصيص رقم وتحديث المخزون. هذا الإجراء نهائي.'
      : 'Un numéro sera attribué et le stock sera mis à jour. Cette action est définitive.';
  String get achatsEntryValidated => isAr ? 'تمت المصادقة على سند الدخول.' : "Bon d'entrée validé.";
  String get achatsErrorValidating => isAr ? 'خطأ أثناء المصادقة.' : 'Erreur lors de la validation.';

  // Delete draft confirm dialog
  String get achatsDeleteDraftTitle => isAr ? 'حذف هذه المسودة؟' : 'Supprimer ce brouillon ?';
  String get achatsDraftDeleted => isAr ? 'تم حذف المسودة.' : 'Brouillon supprimé.';

  // AchatFormDialog — fields
  String get achatsFieldFournisseur => isAr ? 'المورد' : 'Fournisseur';
  String get achatsFournisseurRequired => isAr ? 'المورد مطلوب' : 'Fournisseur requis';
  String get achatsLinesTitle => isAr ? 'البنود' : 'Lignes';
  String get achatsAddLine => isAr ? 'إضافة بند' : 'Ajouter une ligne';
  String get achatsClose => isAr ? 'إغلاق' : 'Fermer';
  String get achatsFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';

  // Payment mode — translate only the display text, the stored value
  // ('Espèces', 'Chèque', 'Virement', 'Crédit') never changes. Same
  // mapping as `ventesPaymentModeLabel`; duplicated rather than shared
  // since each feature's strings live in their own mixin file.
  String achatsPaymentModeLabel(String? mode) {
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

  // AchatFormDialog — validation / snackbars
  String get achatsLineQuantityPositive =>
      isAr ? 'يجب أن يحتوي كل بند على كمية موجبة.' : 'Chaque ligne doit avoir une quantité positive.';
  String get achatsAddAtLeastOneLine => isAr ? 'أضف بندًا واحدًا على الأقل.' : 'Ajoutez au moins une ligne.';

  // AchatFormDialog — title logic
  String get achatsEditTitle => isAr ? 'تعديل سند الدخول' : "Modifier le bon d'entrée";
  String achatsDocTitle(Object? numero, Object annee) =>
      isAr ? 'سند دخول رقم $numero/$annee' : "Bon d'entrée n° $numero/$annee";

  // Totals summary
  String get achatsTotalHt => isAr ? 'المجموع دون الرسم' : 'Total HT';
  String get achatsTotalTva => isAr ? 'مجموع الرسم على القيمة المضافة' : 'Total TVA';
  String get achatsTotalTtc => isAr ? 'المجموع شامل الرسم' : 'Total TTC';

  // Line editor fields
  String get achatsLineProduit => isAr ? 'المنتج' : 'Produit';
  String get achatsLineQte => isAr ? 'الكمية' : 'Qté';
  String get achatsLinePrix => isAr ? 'السعر (دج)' : 'Prix (DA)';
  String get achatsLineTva => isAr ? 'الرسم على القيمة المضافة %' : 'TVA %';
}
