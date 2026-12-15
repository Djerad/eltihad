/// Keys used in the generic `settings` key/value table for cooperative
/// info. Shared between `seed_data.dart` and the settings feature so they
/// never drift apart.
class SettingsKeys {
  SettingsKeys._();

  static const nom = 'coop_nom';
  static const adresse = 'coop_adresse';
  static const nif = 'coop_nif';
  static const nis = 'coop_nis';
  static const article = 'coop_article';
  static const ribCpa = 'coop_rib_cpa';
  static const telephone = 'coop_telephone';
  static const logoPath = 'coop_logo_path';

  /// DA/liter milk purchase prices (whole dinars), Phase 4: base and
  /// state-subsidized rate. Never hard-coded in the milk entry screen.
  static const prixLaitBase = 'lait_prix_base';
  static const prixLaitSubventionne = 'lait_prix_subventionne';

  /// Automatic backup config, Phase 7. `backupAutoTime` is a display hint
  /// only ("run around HH:mm") — the actual trigger is "once per day, at
  /// the next app start or close", not a precise background scheduler.
  static const backupFolder = 'backup_folder';
  static const backupAutoEnabled = 'backup_auto_enabled';
  static const backupAutoTime = 'backup_auto_time';
  static const backupKeepCount = 'backup_keep_count';
  static const backupLastAutoDate = 'backup_last_auto_date';

  /// UI language ('fr' or 'ar'), Paramètres > language switch. Applies to
  /// the whole desktop installation (shared settings table, no per-user
  /// preference) — see CLAUDE.md note: the Facture/BL/Avoir documents stay
  /// French regardless of this setting.
  static const language = 'app_language';

  static const all = [
    nom,
    adresse,
    nif,
    nis,
    article,
    ribCpa,
    telephone,
    logoPath,
    prixLaitBase,
    prixLaitSubventionne,
  ];
}
