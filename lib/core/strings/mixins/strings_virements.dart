/// Virements bancaires (CPA bank transfer export) feature: period
/// selection, eligibility/validation report, export generation and
/// export history.
mixin VirementsStringsMixin {
  bool get isAr;

  // Tabs
  String get virementsTabExport => isAr ? 'تصدير جديد' : 'Nouvel export';
  String get virementsTabHistory => isAr ? 'سجل التصديرات' : 'Historique des exports';

  // Period selection
  String get virementsPeriod => isAr ? 'الفترة المحاسبية' : 'Période comptable';
  String get virementsFieldPeriodeDu => isAr ? 'من' : 'Du';
  String get virementsFieldPeriodeAu => isAr ? 'إلى' : 'Au';
  String get virementsRefresh => isAr ? 'تحديث' : 'Rafraîchir';

  // Summary cards
  String get virementsCardTotalBeneficiaries => isAr ? 'إجمالي المستفيدين' : 'Total bénéficiaires';
  String get virementsCardEligible => isAr ? 'مستفيدون مؤهّلون' : 'Bénéficiaires éligibles';
  String get virementsCardMissingRib => isAr ? 'معلومات بنكية ناقصة' : 'Informations bancaires manquantes';
  String get virementsCardInvalidAccounts => isAr ? 'حسابات غير صالحة' : 'Comptes invalides';
  String get virementsCardTotalAmount => isAr ? 'إجمالي التحويلات' : 'Total des virements';

  // Eligibility table
  String get virementsColBeneficiaire => isAr ? 'المستفيد' : 'Bénéficiaire';
  String get virementsColType => isAr ? 'النوع' : 'Type';
  String get virementsTypeEleveur => isAr ? 'مربّي' : 'Éleveur';
  String get virementsColRib => 'RIB';
  String get virementsColMontantLait => isAr ? 'مبلغ الحليب' : 'Montant lait';
  String get virementsColPrimes => isAr ? 'العلاوات' : 'Primes';
  String get virementsColDeductionAliments => isAr ? 'اقتطاع الأعلاف' : 'Déduction aliments';
  String get virementsColNet => isAr ? 'الصافي المستحق' : 'Montant net à payer';
  String get virementsColStatut => isAr ? 'حالة الأهلية' : 'Éligibilité';
  String get virementsStatusEligible => isAr ? 'مؤهّل' : 'Éligible';
  String get virementsStatusExcluded => isAr ? 'غير مؤهّل' : 'Exclu';
  String get virementsNoBeneficiary =>
      isAr ? 'لا يوجد كشف مصدّق لهذه الفترة.' : 'Aucun relevé validé pour cette période.';

  String virementsReasonMissingRib(String nom) => isAr ? 'لا يوجد RIB لـ $nom' : "Aucun RIB pour $nom";
  String get reasonMissingRib => isAr ? 'RIB manquant' : 'RIB manquant';
  String get reasonInvalidRib => isAr ? 'RIB غير صالح (20 رقماً مطلوبة)' : 'RIB invalide (20 chiffres requis)';
  String get reasonDuplicateRib => isAr ? 'RIB مستخدم من طرف عدة مستفيدين' : 'RIB utilisé par plusieurs bénéficiaires';
  String get reasonZeroOrNegative => isAr ? 'المبلغ الصافي صفر أو سالب' : 'Montant net nul ou négatif';
  String get reasonAlreadyExported => isAr ? 'تم تصديره مسبقاً' : 'Déjà inclus dans un export';

  // Export
  String get virementsExportButton => isAr ? 'تصدير ملف الدفع البنكي' : 'Exporter le fichier de virement bancaire';
  String get virementsExportFormat => isAr ? 'صيغة الملف' : 'Format du fichier';
  String get virementsConfirmExportTitle => isAr ? 'تأكيد التصدير؟' : "Confirmer l'export ?";
  String virementsConfirmExportMessage(int count, String total) => isAr
      ? 'سيتم إنشاء ملف يحتوي على $count مستفيد مؤهّل بمبلغ إجمالي $total. لا يعني هذا أن البنك قام بالتحويل.'
      : 'Un fichier sera généré pour $count bénéficiaire(s) éligible(s), pour un total de $total. '
          "Cela ne signifie pas que la banque a exécuté les virements.";
  String get virementsExportSuccess => isAr ? 'تم إنشاء ملف التصدير.' : 'Fichier de virement généré.';
  String get virementsExportError => isAr ? 'خطأ أثناء التصدير.' : "Erreur lors de l'export.";
  String get virementsNoEligibleBeneficiary =>
      isAr ? 'لا يوجد مستفيد مؤهّل لهذه الفترة.' : 'Aucun bénéficiaire éligible pour cette période.';
  String get virementsDownloadButton => isAr ? 'تحميل الملف' : 'Télécharger le fichier';
  String get virementsDownloaded => isAr ? 'تم تحميل الملف.' : 'Fichier téléchargé.';
  String virementsSavedAt(String path) => isAr ? 'تم الحفظ في: $path' : 'Enregistré dans : $path';

  // History
  String get virementsColReference => isAr ? 'المرجع' : 'Référence';
  String get virementsColDate => isAr ? 'التاريخ' : 'Date';
  String get virementsColCreatedBy => isAr ? 'أنشأه' : 'Créé par';
  String get virementsColBeneficiaryCount => isAr ? 'عدد المستفيدين' : 'Bénéficiaires';
  String get virementsColTotal => isAr ? 'المبلغ الإجمالي' : 'Montant total';
  String get virementsColFormat => isAr ? 'الصيغة' : 'Format';
  String get virementsNoExport => isAr ? 'لا يوجد تصدير سابق.' : 'Aucun export pour le moment.';

  String get virementsStatusGenerated => isAr ? 'تم الإنشاء' : 'Généré';
  String get virementsStatusDownloaded => isAr ? 'تم التحميل' : 'Téléchargé';
  String get virementsStatusSubmitted => isAr ? 'أُرسل إلى البنك' : 'Soumis à la banque';
  String get virementsStatusConfirmed => isAr ? 'أكّده البنك' : 'Confirmé par la banque';
  String get virementsStatusRejected => isAr ? 'مرفوض من البنك' : 'Rejeté par la banque';

  String get virementsTooltipSubmit => isAr ? 'وضع علامة: أُرسل إلى البنك' : 'Marquer comme soumis à la banque';
  String get virementsTooltipConfirm => isAr ? 'تأكيد الدفع من البنك' : 'Confirmer le paiement par la banque';
  String get virementsTooltipReject => isAr ? 'وضع علامة: مرفوض من البنك' : 'Marquer comme rejeté par la banque';
  String get virementsTooltipDetail => isAr ? 'عرض التفاصيل' : 'Voir le détail';

  String get virementsSubmitTitle => isAr ? 'تأكيد الإرسال إلى البنك؟' : 'Confirmer la soumission à la banque ?';
  String get virementsSubmitMessage => isAr
      ? 'هذا يسجّل فقط أن الملف أُرسل إلى CPA e-Banking. لم يتم الدفع بعد.'
      : "Ceci enregistre seulement que le fichier a été envoyé à CPA e-Banking. Aucun paiement n'est encore effectué.";
  String get virementsSubmitted => isAr ? 'تم تسجيل الإرسال إلى البنك.' : 'Soumission à la banque enregistrée.';

  String get virementsConfirmPaymentTitle =>
      isAr ? 'تأكيد تنفيذ البنك للتحويلات؟' : 'Confirmer que la banque a exécuté les virements ?';
  String get virementsConfirmPaymentMessage => isAr
      ? 'سيُعلَّم كل كشف مرتبط بهذا التصدير كمدفوع، وسيُسجَّل خصمه من حساب كل مربّي. هذا الإجراء نهائي ومخصص للمدير فقط.'
      : 'Chaque relevé lié à cet export sera marqué payé et débité du compte de chaque éleveur. '
          'Action définitive, réservée à l\'administrateur.';
  String get virementsPaymentConfirmed => isAr ? 'تم تسجيل تأكيد الدفع.' : 'Confirmation de paiement enregistrée.';
  String get virementsErrorConfirming => isAr ? 'خطأ أثناء تأكيد الدفع.' : 'Erreur lors de la confirmation.';

  String get virementsRejectTitle => isAr ? 'وضع علامة كمرفوض من البنك؟' : 'Marquer ce virement rejeté par la banque ?';
  String get virementsRejectMessage => isAr
      ? 'سيصبح كل كشف من هذا التصدير قابلاً للتصدير مجدداً في تصدير لاحق.'
      : 'Chaque relevé de cet export redevient disponible pour un futur export.';
  String get virementsRejected => isAr ? 'تم تسجيل الرفض.' : 'Rejet enregistré.';

  // Validation report dialog
  String get virementsValidationReportTitle => isAr ? 'تقرير فحص المستفيدين' : 'Vérification des bénéficiaires';
  String get virementsValidationReportIntro => isAr
      ? 'راجع هذا التقرير قبل التصدير. لن يُدرَج في الملف سوى المستفيدين المؤهّلين.'
      : "Vérifiez ce rapport avant l'export. Seuls les bénéficiaires éligibles seront inclus dans le fichier.";

  String get virementsDetailTitle => isAr ? 'تفاصيل التصدير' : "Détail de l'export";
}
