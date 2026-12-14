/// Pure RIB validation for CPA bank transfers (Virements bancaires
/// feature). A RIB must be exactly 20 numeric digits, kept as a string so
/// leading zeros are never lost — it is never parsed as an int anywhere
/// in the app.
library;

final _digitsOnly = RegExp(r'^[0-9]+$');

/// True if [rib] is exactly 20 numeric digits. Null/blank is not a valid
/// RIB (callers distinguish "missing" from "invalid" themselves using the
/// raw nullable value, since the two are reported separately).
bool isValidRib(String rib) => rib.length == 20 && _digitsOnly.hasMatch(rib);
