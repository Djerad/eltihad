import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../caisse_providers.dart';
import '../widgets/cash_movement_form_dialog.dart';

/// Cash register: balance (computed, never stored) + history, with a
/// manual-entry action for ADMIN/GERANT (see CaisseService).
class CaisseScreen extends ConsumerWidget {
  const CaisseScreen({super.key});

  static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balanceAsync = ref.watch(cashBalanceProvider);
    final movementsAsync = ref.watch(cashMovementsListProvider);
    final canManage = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg, vertical: AppTheme.spaceMd),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet, color: AppTheme.primaryGreen),
                    const SizedBox(width: AppTheme.spaceSm),
                    Text(strings.caisseBalanceLabel, style: Theme.of(context).textTheme.titleMedium),
                    Text(
                      balanceAsync.when(
                        data: (balance) => _amountFormat.format(balance),
                        loading: () => '…',
                        error: (error, _) => strings.caisseBalanceLoadError,
                      ),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (canManage)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const CashMovementFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.caisseManualMovementButton),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: movementsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (movements) {
                if (movements.isEmpty) {
                  return Center(child: Text(strings.caisseNoMovements));
                }
                return SingleChildScrollView(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(strings.caisseColDate)),
                          DataColumn(label: Text(strings.caisseColType)),
                          DataColumn(label: Text(strings.caisseColAmount), numeric: true),
                          DataColumn(label: Text(strings.caisseColSource)),
                          DataColumn(label: Text(strings.caisseColLabel)),
                        ],
                        rows: [for (final m in movements) _row(context, strings, m)],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  DataRow _row(BuildContext context, AppStrings strings, CashMovement movement) {
    final isIn = movement.type == 'IN';
    final color = isIn ? AppTheme.primaryGreen : Theme.of(context).colorScheme.error;
    return DataRow(
      cells: [
        DataCell(Text(_dateTimeFormat.format(movement.date))),
        DataCell(Text(isIn ? strings.caisseTypeIn : strings.caisseTypeOut, style: TextStyle(color: color))),
        DataCell(Text(
          '${isIn ? '+' : '-'}${_amountFormat.format(movement.montant)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        )),
        DataCell(Text(_sourceLabel(strings, movement.sourceType))),
        DataCell(Text(movement.libelle ?? '', overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  String _sourceLabel(AppStrings strings, String? sourceType) {
    switch (sourceType) {
      case 'VENTE':
        return strings.caisseSourceVente;
      case 'EXPENSE':
        return strings.caisseSourceDepense;
      case 'MILK_PAYMENT':
        return strings.caisseSourceMilkPayment;
      case 'PAIEMENT_CLIENT':
        return strings.caisseSourceClientPayment;
      case 'AVOIR':
        return strings.caisseSourceAvoir;
      case 'MANUEL':
        return strings.caisseSourceManuel;
      case 'ACHAT':
        return strings.caisseSourceAchat;
      case 'PAIEMENT_FOURNISSEUR':
        return strings.caisseSourceFournisseurPayment;
      case 'RETOUR_ACHAT':
        return strings.caisseSourceRetourAchat;
      default:
        return sourceType ?? '-';
    }
  }
}
