/// Ventes screen and dialog (Facture / Bon de livraison / Avoir creation
/// and listing). The printed PDF documents themselves stay French-only
/// (see `core/pdf/invoice_pdf.dart`) — these strings are only for the
/// on-screen data-entry UI used before printing.
mixin VentesStringsMixin {
  bool get isAr;

  // VentesScreen — header & empty state
  String get ventesNewSaleButton => isAr ? 'عملية بيع جديدة' : 'Nouvelle vente';
  String ventesNewSaleTitle(String typeLabel) =>
      isAr ? 'عملية بيع جديدة ($typeLabel)' : 'Nouvelle vente ($typeLabel)';
  String get ventesNoSales => isAr ? 'لا توجد مبيعات.' : 'Aucune vente.';

  // VentesScreen — table columns
  String get ventesColType => isAr ? 'النوع' : 'Type';
  String get ventesColNumero => isAr ? 'الرقم' : 'N°';
  String get ventesColDate => isAr ? 'التاريخ' : 'Date';
  String get ventesColClient => isAr ? 'العميل' : 'Client';
  String get ventesColPaiement => isAr ? 'الدفع' : 'Paiement';
  String get ventesColTotalTtc => isAr ? 'المجموع شامل الرسم' : 'Total TTC';
  String get ventesColStatut => isAr ? 'الحالة' : 'Statut';

  // Status / document type labels shown on screen (chips, cells, pickers)
  String get ventesStatusDraft => isAr ? 'مسودة' : 'Brouillon';
  String get ventesStatusValidated => isAr ? 'مصادق عليها' : 'Validé';
  String get ventesTypeFacture => isAr ? 'فاتورة' : 'Facture';
  String get ventesTypeBl => isAr ? 'سند التسليم' : 'Bon de livraison';
  String get ventesTypeAvoir => isAr ? 'إشعار دائن' : 'Avoir';
  String get ventesTypeFactureLower => isAr ? 'فاتورة' : 'facture';
  String get ventesTypeBlLower => isAr ? 'سند التسليم' : 'bon de livraison';
  String ventesAvoirCancelsFacture(String reference) =>
      isAr ? 'يلغي الفاتورة $reference' : 'Annule facture $reference';

  // Row actions
  String get ventesView => isAr ? 'عرض' : 'Voir';
  String get ventesValidateAction => isAr ? 'تصديق' : 'Valider';
  String get ventesPrintAction => isAr ? 'طباعة' : 'Imprimer';
  String get ventesCreateAvoirTooltip => isAr ? 'إنشاء إشعار دائن (إلغاء)' : 'Créer un avoir (annuler)';
  String get ventesAlreadyCancelledByAvoir =>
      isAr ? 'تم إلغاؤها بإشعار دائن مسبقًا' : 'Déjà annulée par un avoir';

  // Validate confirm dialog
  String get ventesValidateTitle => isAr ? 'تصديق عملية البيع هذه؟' : 'Valider cette vente ?';
  String get ventesValidateMessage => isAr
      ? 'سيتم تخصيص رقم وتحديث المخزون. هذا الإجراء نهائي.'
      : 'Un numéro sera attribué et le stock sera mis à jour. Cette action est définitive.';
  String get ventesSaleValidated => isAr ? 'تمت المصادقة على عملية البيع.' : 'Vente validée.';
  String get ventesErrorValidating => isAr ? 'خطأ أثناء المصادقة.' : 'Erreur lors de la validation.';

  // Delete draft confirm dialog
  String get ventesDeleteDraftTitle => isAr ? 'حذف هذه المسودة؟' : 'Supprimer ce brouillon ?';
  String get ventesDraftDeleted => isAr ? 'تم حذف المسودة.' : 'Brouillon supprimé.';

  // Create Avoir confirm dialog
  String get ventesCreateAvoirTitle =>
      isAr ? 'إلغاء هذه الفاتورة بإشعار دائن؟' : 'Annuler cette facture par un avoir ?';
  String get ventesCreateAvoirMessage => isAr
      ? 'سيتم تحديث المخزون وإلغاء دين أو دفعة العميل. هذا الإجراء نهائي.'
      : 'Le stock sera remis à jour et la dette ou le paiement du client sera annulé. Cette action est définitive.';
  String get ventesCreateAvoirConfirmLabel => isAr ? 'إنشاء إشعار دائن' : 'Créer un avoir';
  String get ventesAvoirCreated => isAr ? 'تم إنشاء الإشعار الدائن.' : 'Avoir créé.';
  String get ventesErrorCreatingAvoir =>
      isAr ? 'خطأ أثناء إنشاء الإشعار الدائن.' : "Erreur lors de la création de l'avoir.";

  // Printing
  String get ventesErrorPrinting => isAr ? 'خطأ أثناء الطباعة.' : "Erreur lors de l'impression.";

  // Payment mode — translate only the display text, the stored value
  // ('Espèces', 'Chèque', 'Virement', 'Crédit') never changes.
  String ventesPaymentModeLabel(String? mode) {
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

  // VenteFormDialog — fields
  String get ventesFieldDocType => isAr ? 'نوع الوثيقة' : 'Type de document';
  String get ventesClientRequired => isAr ? 'العميل مطلوب' : 'Client requis';
  String get ventesFieldPaymentMode => isAr ? 'طريقة الدفع' : 'Mode de paiement';
  String get ventesFieldVehicule => isAr ? 'رقم تسجيل المركبة' : 'Matricule véhicule';
  String get ventesFieldChauffeur => isAr ? 'السائق' : 'Chauffeur';
  String get ventesLinesTitle => isAr ? 'البنود' : 'Lignes';
  String get ventesAddLine => isAr ? 'إضافة بند' : 'Ajouter une ligne';
  String get ventesClose => isAr ? 'إغلاق' : 'Fermer';

  // VenteFormDialog — validation / snackbars
  String get ventesLineQuantityPositive =>
      isAr ? 'يجب أن يحتوي كل بند على كمية موجبة.' : 'Chaque ligne doit avoir une quantité positive.';
  String get ventesAddAtLeastOneLine => isAr ? 'أضف بندًا واحدًا على الأقل.' : 'Ajoutez au moins une ligne.';

  // VenteFormDialog — title logic
  String get ventesEditDraftTitle => isAr ? 'تعديل المسودة' : 'Modifier le brouillon';
  String ventesDocTitle(String typeLabel, Object? numero, Object annee) =>
      isAr ? '$typeLabel رقم $numero/$annee' : '$typeLabel n° $numero/$annee';

  // Totals preview
  String get ventesTotalHt => isAr ? 'المجموع دون الرسم' : 'Total HT';
  String get ventesTotalTva => isAr ? 'مجموع الرسم على القيمة المضافة' : 'Total TVA';
  String get ventesTimbreEstimated => isAr ? 'رسم الطابع (تقديري)' : 'Droit de timbre (estimé)';
  String get ventesTotalTtc => isAr ? 'المجموع شامل الرسم' : 'Total TTC';

  // Line editor fields
  String get ventesLineProduit => isAr ? 'المنتج' : 'Produit';
  String get ventesLineQte => isAr ? 'الكمية' : 'Qté';
  String get ventesLinePrix => isAr ? 'السعر (دج)' : 'Prix (DA)';
  String get ventesLineTva => isAr ? 'الرسم على القيمة المضافة %' : 'TVA %';
  String ventesLineStockDisponible(String qty) => isAr ? 'المتوفر : $qty' : 'Dispo : $qty';
}
