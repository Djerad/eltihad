/// Backup & Restore module (CLAUDE.md "Backup & Restore"): manual/
/// automatic backup, history, restore, audit log viewer, and the all-data
/// Excel export.
mixin BackupStringsMixin {
  bool get isAr;

  // BackupScreen tabs
  String get backupTabSauvegarde => isAr ? 'النسخ الاحتياطي' : 'Sauvegarde';
  String get backupTabHistorique => isAr ? 'السجل' : 'Historique';
  String get backupTabRestauration => isAr ? 'الاستعادة' : 'Restauration';
  String get backupTabAuditLog => isAr ? 'سجل التدقيق' : "Journal d'audit";
  String get backupTabExport => isAr ? 'التصدير' : 'Export';

  // Shared columns
  String get backupColDate => isAr ? 'التاريخ' : 'Date';

  // AuditLogTab
  String get backupAuditLogEmpty =>
      isAr ? 'لا توجد أي عملية في سجل التدقيق.' : "Aucune entrée dans le journal d'audit.";
  String get backupColUser => isAr ? 'المستخدم' : 'Utilisateur';
  String get backupColAction => isAr ? 'الإجراء' : 'Action';
  String get backupColEntity => isAr ? 'الكيان' : 'Entité';
  String get backupColDetails => isAr ? 'التفاصيل' : 'Détails';
  String get backupSystemUser => isAr ? 'النظام' : 'Système';

  // BackupHistoryTab
  String get backupNoFolderConfigured =>
      isAr ? 'لم يتم تهيئة أي مجلد للنسخ الاحتياطي.' : 'Aucun dossier de sauvegarde configuré.';
  String get backupNoneFound =>
      isAr ? 'لا توجد أي نسخة احتياطية في هذا المجلد.' : 'Aucune sauvegarde trouvée dans ce dossier.';
  String get backupColSize => isAr ? 'الحجم' : 'Taille';
  String get backupColType => isAr ? 'النوع' : 'Type';
  String get backupColStatus => isAr ? 'الحالة' : 'Statut';
  String get backupColFile => isAr ? 'الملف' : 'Fichier';
  String get backupStatusOk => isAr ? 'سليمة' : 'OK';
  String get backupStatusCorrupted => isAr ? 'تالفة' : 'Corrompu';
  String get backupTypeAuto => isAr ? 'آلي' : 'Automatique';
  String get backupTypeManual => isAr ? 'يدوي' : 'Manuel';
  String get backupTypeSecurity => isAr ? 'أمان (قبل الاستعادة)' : 'Sécurité (avant restauration)';
  String get backupUnitOctet => isAr ? 'بايت' : 'o';
  String get backupUnitKo => isAr ? 'كيلوبايت' : 'Ko';
  String get backupUnitMo => isAr ? 'ميغابايت' : 'Mo';

  /// Maps a raw backup type code ('AUTO' / 'MANUEL' / 'SECURITE') to its
  /// display label, falling back to the raw code for unknown values.
  String backupTypeLabel(String type) {
    switch (type) {
      case 'AUTO':
        return backupTypeAuto;
      case 'MANUEL':
        return backupTypeManual;
      case 'SECURITE':
        return backupTypeSecurity;
      default:
        return type;
    }
  }

  // BackupSettingsDialog
  String get backupPickFolderDialogTitle =>
      isAr ? 'اختر مجلد النسخ الاحتياطي الآلي' : 'Choisir le dossier de sauvegarde automatique';
  String get backupSettingsTitle =>
      isAr ? 'إعدادات النسخ الاحتياطي الآلي' : 'Paramètres de sauvegarde automatique';
  String get backupAutoEnabledSwitch => isAr ? 'النسخ الاحتياطي الآلي مفعل' : 'Sauvegarde automatique activée';
  String get backupFieldLocalFolder => isAr ? 'المجلد المحلي' : 'Dossier local';
  String get backupChooseButton => isAr ? 'اختيار…' : 'Choisir…';
  String get backupFieldIndicativeTime => isAr ? 'الوقت التقريبي (HH:mm)' : 'Heure indicative (HH:mm)';
  String get backupFieldKeepCount => isAr ? 'الاحتفاظ بآخر N نسخ' : 'Conserver les N dernières';
  String get backupAutoExplanation => isAr
      ? 'يتم تشغيل النسخ الاحتياطي الآلي عند بدء أو إغلاق التطبيق، مرة واحدة على الأكثر في اليوم، وينسخ أيضًا إلى محرك خارجي إذا تم اكتشافه.'
      : 'La sauvegarde automatique s\'exécute au démarrage ou à la '
          'fermeture de l\'application, au plus une fois par jour, et '
          'copie aussi vers un lecteur externe détecté le cas échéant.';

  // BackupTab
  String get backupDescription => isAr
      ? 'كل نسخة احتياطية هي ملف .etb (قاعدة بيانات + ملفات + بيان) يحتوي على جميع بيانات التعاونية.'
      : 'Chaque sauvegarde est un fichier .etb (base de données + fichiers + '
          'manifeste) contenant toutes les données de la coopérative.';
  String get backupNowButton => isAr ? 'نسخ احتياطي الآن' : 'Sauvegarder maintenant';
  String backupCreatedMessage(String path) =>
      isAr ? 'تم إنشاء النسخة الاحتياطية: $path' : 'Sauvegarde créée : $path';
  String get backupErrorGeneric => isAr ? 'خطأ أثناء النسخ الاحتياطي.' : 'Erreur lors de la sauvegarde.';
  String get backupNotConfigured => isAr ? '(غير مهيأ)' : '(non configuré)';
  String backupAutoStatusEnabled(String folder) =>
      isAr ? 'النسخ الاحتياطي الآلي مفعل — المجلد: $folder' : 'Sauvegarde automatique activée — dossier : $folder';
  String get backupAutoStatusDisabled => isAr ? 'النسخ الاحتياطي الآلي معطّل' : 'Sauvegarde automatique désactivée';

  // ExportTab
  String get backupExportTitle => isAr ? 'التصدير الكامل' : 'Export complet';
  String get backupExportDescription => isAr
      ? 'يصدّر جميع الجداول إلى ملف إكسل (ورقة واحدة لكل جدول)، لأرشيف التعاونية. لا يتم تصدير كلمات المرور أبدًا.'
      : 'Exporte toutes les tables vers un classeur Excel (une feuille par '
          'table), pour les archives de la coopérative. Les mots de passe ne '
          'sont jamais exportés.';
  String get backupExportButton => isAr ? 'تصدير جميع البيانات' : 'Exporter toutes les données';
  String backupExportCreatedMessage(String path) => isAr ? 'تم إنشاء التصدير: $path' : 'Export créé : $path';
  String get backupExportError => isAr ? 'خطأ أثناء التصدير.' : "Erreur lors de l'export.";

  // RestoreConfirmDialog
  String get backupRestoreConfirmTitle => isAr ? 'استعادة هذه النسخة الاحتياطية؟' : 'Restaurer cette sauvegarde ?';
  String backupManifestDate(String date) => isAr ? 'التاريخ: $date' : 'Date : $date';
  String backupManifestCreatedBy(String user, String type) =>
      isAr ? 'أنشأها: $user ($type)' : 'Créée par : $user ($type)';
  String backupManifestAppVersion(String version) =>
      isAr ? 'إصدار التطبيق: $version' : 'Version de l\'application : $version';
  String backupManifestTotalRecords(int count) =>
      isAr ? 'العدد الإجمالي للتسجيلات: $count' : 'Nombre total d\'enregistrements : $count';
  String get backupRestoreWarning => isAr
      ? 'سيتم إنشاء نسخة احتياطية أمان للبيانات الحالية تلقائيًا قبل الاستبدال. سيُعاد تشغيل التطبيق بعد ذلك. هذا الإجراء نهائي.'
      : 'Une sauvegarde de sécurité des données actuelles sera créée '
          'automatiquement avant le remplacement. L\'application redémarrera '
          'ensuite. Cette action est définitive.';
  String get backupAdminPasswordLabel => isAr ? 'كلمة مرور المسؤول' : 'Mot de passe administrateur';
  String get backupRestoreButton => isAr ? 'استعادة' : 'Restaurer';
  String get backupRestoreError => isAr ? 'خطأ أثناء الاستعادة.' : 'Erreur lors de la restauration.';

  // RestoreTab
  String get backupAdminOnlyMessage =>
      isAr ? 'المسؤول فقط يمكنه استعادة نسخة احتياطية.' : "Seul l'administrateur peut restaurer une sauvegarde.";
  String get backupRestoreDescription => isAr
      ? 'يستبدل جميع البيانات الحالية ببيانات ملف .etb. يتم إنشاء نسخة احتياطية أمان تلقائيًا قبل ذلك.'
      : 'Remplace toutes les données actuelles par celles d\'un fichier .etb. '
          'Une sauvegarde de sécurité est créée automatiquement avant.';
  String get backupRestoreButtonPick => isAr ? 'استعادة نسخة احتياطية…' : 'Restaurer une sauvegarde…';
  String get backupPickFileDialogTitle =>
      isAr ? 'اختر ملف نسخة احتياطية (.etb)' : 'Choisir un fichier de sauvegarde (.etb)';
  String get backupInvalidFileError => isAr ? 'ملف النسخة الاحتياطية غير صالح.' : 'Fichier de sauvegarde invalide.';
}
