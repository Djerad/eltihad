/// One beneficiary row ready to be written to a bank transfer file.
/// Deliberately decoupled from Drift/the database: the exporters in this
/// module only ever see this plain model, built by
/// `BankTransferService` from the authoritative milk-statement amounts.
class BankTransferLine {
  const BankTransferLine({required this.beneficiaryName, required this.rib, required this.amountCentimes});

  final String beneficiaryName;

  /// Exactly 20 digits (validated before a line ever reaches here).
  final String rib;

  /// Centimes (rule 7) — always > 0 (validated before export).
  final int amountCentimes;
}
