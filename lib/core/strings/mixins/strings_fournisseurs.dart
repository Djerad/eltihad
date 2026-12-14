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
  String fournisseursDeleteTitle(String nom) => isAr ? 'حذف "$nom"؟' : 'Supprimer "$nom" ?';
  String get fournisseursDeleted => isAr ? 'تم حذف المورّد.' : 'Fournisseur supprimé.';

  // FournisseurFormDialog
  String get fournisseursEditTitle => isAr ? 'تعديل المورّد' : 'Modifier le fournisseur';
  String get fournisseursNomRequired => isAr ? 'الاسم مطلوب' : 'Nom requis';
  String get fournisseursFieldNif => isAr ? 'الرقم الجبائي (NIF)' : 'NIF';
  String get fournisseursFieldNis => isAr ? 'الرقم الإحصائي (NIS)' : 'NIS';
  String get fournisseursFieldArticle => isAr ? 'رقم المقال (Article)' : "N° Article";
}
