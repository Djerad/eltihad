/// App shell, navigation, login and other strings shared across every
/// feature (generic confirm/cancel, "no data", generic errors...).
mixin ShellStringsMixin {
  bool get isAr;

  // Brand (kept the same in both languages: it is the cooperative's name).
  String get appName => 'ET-TAHADI';
  String get appTagline => isAr ? 'تسيير التعاونية الفلاحية' : 'Gestion de la coopérative agricole';

  // Sidebar navigation
  String get navDashboard => isAr ? 'لوحة القيادة' : 'Tableau de bord';
  String get navEleveurs => isAr ? 'المربّون' : 'Éleveurs';
  String get navClients => isAr ? 'العملاء' : 'Clients';
  String get navFournisseurs => isAr ? 'الموردون' : 'Fournisseurs';
  String get navProduits => isAr ? 'المنتجات' : 'Produits';
  String get navStock => isAr ? 'المخزون' : 'Stock';
  String get navVentes => isAr ? 'المبيعات' : 'Ventes';
  String get navAchats => isAr ? 'المشتريات' : 'Achats';
  String get navLait => isAr ? 'الحليب' : 'Lait';
  String get navCaisse => isAr ? 'الصندوق' : 'Caisse';
  String get navDepenses => isAr ? 'المصاريف' : 'Dépenses';
  String get navRapports => isAr ? 'التقارير' : 'Rapports';
  String get navVirements => isAr ? 'التحويلات البنكية' : 'Virements bancaires';
  String get navParametres => isAr ? 'الإعدادات' : 'Paramètres';
  String get navSauvegarde => isAr ? 'النسخ الاحتياطي' : 'Sauvegarde';

  // Login screen
  String get loginUsername => isAr ? 'اسم المستخدم' : 'Identifiant';
  String get loginPassword => isAr ? 'كلمة المرور' : 'Mot de passe';
  String get loginSubmit => isAr ? 'تسجيل الدخول' : 'Connexion';
  String get logout => isAr ? 'تسجيل الخروج' : 'Déconnexion';

  // Generic (used across many features)
  String get search => isAr ? 'بحث' : 'Rechercher';
  String get comingSoon =>
      isAr ? 'ستتوفر هذه الصفحة في خطوة قادمة.' : 'Cette page sera disponible dans une prochaine étape.';
  String get noData => isAr ? 'لا توجد بيانات.' : 'Aucune donnée.';
  String get confirm => isAr ? 'تأكيد' : 'Confirmer';
  String get cancel => isAr ? 'إلغاء' : 'Annuler';
  String get save => isAr ? 'تسجيل' : 'Enregistrer';
  String get add => isAr ? 'إضافة' : 'Ajouter';
  String get edit => isAr ? 'تعديل' : 'Modifier';
  String get delete => isAr ? 'حذف' : 'Supprimer';
  String get actions => isAr ? 'إجراءات' : 'Actions';
  String get deleteConfirmMessage => isAr ? 'هذا الإجراء نهائي.' : 'Cette action est définitive.';
  String get errorSaving => isAr ? 'خطأ أثناء التسجيل.' : "Erreur lors de l'enregistrement.";
  String get errorDeleting => isAr ? 'خطأ أثناء الحذف.' : 'Erreur lors de la suppression.';
  String get genericError => isAr ? 'حدث خطأ ما.' : 'Une erreur est survenue.';
  String get genericErrorRetry =>
      isAr ? 'حدث خطأ ما. يرجى إعادة المحاولة.' : 'Une erreur est survenue. Veuillez réessayer.';
  String errorLabel(Object error) => isAr ? 'خطأ: $error' : 'Erreur: $error';

  // Paramètres > language switch
  String get languageSectionTitle => isAr ? 'لغة التطبيق' : 'Langue de l\'application';
  String get languageFrench => isAr ? 'الفرنسية' : 'Français';
  String get languageArabic => isAr ? 'العربية' : 'Arabe';
  String get languageSaved => isAr ? 'تم تحديث اللغة.' : 'Langue mise à jour.';
  String get languageInvoiceNote => isAr ? 'ملاحظة: الفاتورة وسند التسليم والإشعار الدائن تُطبع بالفرنسية دائمًا.'
      : 'Note : la Facture, le Bon de livraison et l\'Avoir sont toujours imprimés en français.';
}
