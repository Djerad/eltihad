/// Paramètres: tabs, cooperative info fields, tax brackets, users & roles.
mixin SettingsStringsMixin {
  bool get isAr;

  // ParametresScreen tabs
  String get settingsTabInfo => isAr ? 'معلومات التعاونية' : 'Informations coopérative';
  String get settingsTabTaux => isAr ? 'المعدلات (الرسم على القيمة المضافة / الطابع)' : 'Taux (TVA / Timbre)';
  String get settingsTabUsers => isAr ? 'المستخدمون' : 'Utilisateurs';
  String get settingsTabUnites => isAr ? 'الوحدات' : 'Unités';

  // Informations tab
  String get settingsFieldNom => isAr ? 'اسم التعاونية' : 'Nom de la coopérative';
  String get settingsFieldTelephone => isAr ? 'الهاتف' : 'Téléphone';
  String get settingsFieldAdresse => isAr ? 'العنوان' : 'Adresse';
  String get settingsFieldNif => isAr ? 'الرقم الجبائي (NIF)' : 'NIF';
  String get settingsFieldNis => isAr ? 'الرقم الإحصائي (NIS)' : 'NIS';
  String get settingsFieldArticle => isAr ? 'رقم المقال (Article)' : "N° Article";
  String get settingsFieldRibCpa => isAr ? 'الحساب البنكي (RIB CPA)' : 'RIB CPA';
  String get settingsInfoSaved => isAr ? 'تم تسجيل المعلومات.' : 'Informations enregistrées.';
  String get settingsSectionMilkPrices => isAr ? 'أسعار الحليب' : 'Tarifs du lait';
  String get settingsFieldPrixLaitBase => isAr ? 'السعر القاعدي (دج/ل)' : 'Prix de base (DA/L)';
  String get settingsFieldPrixLaitSubventionne => isAr ? 'السعر المدعّم (دج/ل)' : 'Prix subventionné (DA/L)';

  // Taux tab
  String get settingsNewRate => isAr ? 'معدل جديد' : 'Nouveau taux';
  String get settingsNoRates => isAr ? 'لا يوجد معدل مُعدّ.' : 'Aucun taux configuré.';
  String get settingsColType => isAr ? 'النوع' : 'Type';
  String get settingsColMin => isAr ? 'الحد الأدنى' : 'Minimum';
  String get settingsColMax => isAr ? 'الحد الأقصى' : 'Maximum';
  String get settingsColRate => isAr ? 'المعدل' : 'Taux';
  String get settingsUnlimited => isAr ? 'غير محدود' : 'Illimité';
  String get settingsTypeTva => 'TVA';
  String get settingsTypeTimbre => isAr ? 'رسم الطابع' : 'Droit de timbre';
  String get settingsDeleteRateTitle => isAr ? 'حذف هذا المعدل؟' : 'Supprimer ce taux ?';
  String get settingsRateDeleted => isAr ? 'تم حذف المعدل.' : 'Taux supprimé.';
  String get settingsRateDialogNew => isAr ? 'معدل جديد' : 'Nouveau taux';
  String get settingsRateDialogEdit => isAr ? 'تعديل المعدل' : 'Modifier le taux';
  String get settingsFieldRatePercent => isAr ? 'المعدل (%)' : 'Taux (%)';
  String get settingsFieldMinAmount => isAr ? 'المبلغ الأدنى (دج)' : 'Montant minimum (DA)';
  String get settingsFieldMaxAmount => isAr ? 'المبلغ الأقصى (دج)' : 'Montant maximum (DA)';
  String get settingsMaxAmountHelper => isAr ? 'اتركه فارغًا لغير محدود' : 'Laisser vide pour illimité';
  String get settingsInvalidRate => isAr ? 'معدل غير صالح' : 'Taux invalide';
  String get settingsInvalidAmount => isAr ? 'مبلغ غير صالح' : 'Montant invalide';

  // Unités tab
  String get settingsUniteNew => isAr ? 'وحدة جديدة' : 'Nouvelle unité';
  String get settingsNoUnites => isAr ? 'لا توجد وحدة مُعدّة.' : 'Aucune unité configurée.';
  String get settingsFieldUniteNom => isAr ? 'اسم الوحدة' : "Nom de l'unité";
  String get settingsUniteNomRequired => isAr ? 'اسم الوحدة مطلوب' : "Nom de l'unité requis";
  String settingsDeleteUniteTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get settingsUniteDeleted => isAr ? 'تم حذف الوحدة.' : 'Unité supprimée.';

  // Utilisateurs tab
  String get settingsNewUser => isAr ? 'مستخدم جديد' : 'Nouvel utilisateur';
  String get settingsNoUsers => isAr ? 'لا يوجد مستخدم.' : 'Aucun utilisateur.';
  String get settingsColIdentifiant => isAr ? 'اسم المستخدم' : 'Identifiant';
  String get settingsColFullName => isAr ? 'الاسم الكامل' : 'Nom complet';
  String get settingsColRole => isAr ? 'الدور' : 'Rôle';
  String get settingsColStatus => isAr ? 'الحالة' : 'Statut';
  String get settingsStatusActive => isAr ? 'نشط' : 'Actif';
  String get settingsStatusDisabled => isAr ? 'معطّل' : 'Désactivé';
  String get settingsRoleAdmin => isAr ? 'مسؤول' : 'Administrateur';
  String get settingsRoleGerant => isAr ? 'مدير' : 'Gérant';
  String get settingsRoleCaissier => isAr ? 'أمين الصندوق' : 'Caissier';
  String get settingsCannotDeleteSelf =>
      isAr ? 'لا يمكنك حذف حسابك الخاص' : 'Vous ne pouvez pas supprimer votre propre compte';
  String settingsDeleteUserTitle(String username) =>
      isAr ? 'حذف "$username"؟' : 'Supprimer "$username" ?';
  String get settingsUserDeleted => isAr ? 'تم حذف المستخدم.' : 'Utilisateur supprimé.';
  String get settingsUserDialogNew => isAr ? 'مستخدم جديد' : 'Nouvel utilisateur';
  String get settingsUserDialogEdit => isAr ? 'تعديل المستخدم' : "Modifier l'utilisateur";
  String get settingsFieldPassword => isAr ? 'كلمة المرور' : 'Mot de passe';
  String get settingsFieldNewPassword => isAr ? 'كلمة مرور جديدة' : 'Nouveau mot de passe';
  String get settingsPasswordHelperKeep =>
      isAr ? 'اتركها فارغة لعدم التغيير' : 'Laisser vide pour ne pas changer';
  String get settingsAccountActive => isAr ? 'حساب نشط' : 'Compte actif';
  String get settingsUsernameRequired => isAr ? 'اسم المستخدم مطلوب' : 'Identifiant requis';
  String get settingsFullNameRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';
  String get settingsPasswordMinLength => isAr ? '4 أحرف على الأقل' : '4 caractères minimum';
}
