/// Éleveurs (breeders): list screen and create/edit form dialog.
mixin EleveursStringsMixin {
  bool get isAr;

  // EleveursScreen
  String get eleveursSearchHint => isAr ? 'بحث عن مربّي (الاسم، الرمز)' : 'Rechercher un éleveur (nom, code)';
  String get eleveursNewLabel => isAr ? 'مربّي جديد' : 'Nouvel éleveur';
  String get eleveursEmptyLabel => isAr ? 'لا يوجد مربّي.' : 'Aucun éleveur.';
  String get eleveursColStatut => isAr ? 'الحالة' : 'Statut';
  String get eleveursStatusActive => isAr ? 'نشط' : 'Actif';
  String get eleveursStatusInactive => isAr ? 'غير نشط' : 'Inactif';
  String eleveursDeleteTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get eleveursDeleted => isAr ? 'تم حذف المربّي.' : 'Éleveur supprimé.';
  String eleveursLinkedClientTooltip(String clientNom) =>
      isAr ? 'مرتبط بالعميل : $clientNom' : 'Lié au client : $clientNom';

  // EleveurFormDialog
  String get eleveursEditTitle => isAr ? 'تعديل المربّي' : "Modifier l'éleveur";
  String get eleveursFieldCode => isAr ? 'الرمز' : 'Code';
  String get eleveursCodeRequired => isAr ? 'الرمز مطلوب' : 'Code requis';
  String get eleveursFieldTelephone => isAr ? 'الهاتف' : 'Téléphone';
  String get eleveursFieldNom => isAr ? 'اللقب' : 'Nom';
  String get eleveursNomRequired => isAr ? 'اللقب مطلوب' : 'Nom requis';
  String get eleveursFieldPrenom => isAr ? 'الاسم' : 'Prénom';
  String get eleveursFieldAdresse => isAr ? 'العنوان' : 'Adresse';
  String get eleveursFieldCarteFellah => isAr ? 'بطاقة الفلاح' : 'Carte Fellah';
  String get eleveursFieldNif => isAr ? 'الرقم الجبائي (NIF)' : 'NIF';
  String get eleveursFieldArticle => isAr ? 'رقم المقال (Article)' : "N° Article";

  // Bank info (Virements bancaires)
  String get eleveursSectionBank => isAr ? 'معلومات الحساب البنكي' : 'Informations bancaires';
  String get eleveursFieldRib => isAr ? 'RIB (20 رقم)' : 'RIB (20 chiffres)';
  String get eleveursRibInvalid => isAr ? 'يجب أن يحتوي RIB على 20 رقماً بالضبط' : 'Le RIB doit contenir exactement 20 chiffres';
  String get eleveursFieldCompteType => isAr ? 'نوع الحساب' : 'Type de compte';
  String get eleveursCompteTypeCcp => 'CCP';
  String get eleveursCompteTypeCpa => 'CPA';
  String get eleveursCompteTypeNonSpecifie => isAr ? 'غير محدد' : 'Non précisé';
  String get eleveursColRib => isAr ? 'الحساب البنكي' : 'Compte bancaire';
  String get eleveursRibMissingTooltip =>
      isAr ? 'لا يوجد RIB — لا يمكن الدفع بالتحويل البنكي' : 'Aucun RIB — paiement par virement impossible';
}
