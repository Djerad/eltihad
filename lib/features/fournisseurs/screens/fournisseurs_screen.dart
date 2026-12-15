import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../../core/widgets/search_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../fournisseurs_providers.dart';
import '../fournisseurs_service.dart';
import '../widgets/fournisseur_form_dialog.dart';
import '../widgets/fournisseur_history_dialog.dart';
import '../widgets/fournisseur_payment_dialog.dart';

class FournisseursScreen extends ConsumerStatefulWidget {
  const FournisseursScreen({super.key});

  @override
  ConsumerState<FournisseursScreen> createState() => _FournisseursScreenState();
}

class _FournisseursScreenState extends ConsumerState<FournisseursScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balancesAsync = ref.watch(fournisseurBalancesProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.fournisseursSearchHint,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const FournisseurFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.fournisseursNewLabel),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: balancesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (balances) {
                final filtered = _query.isEmpty
                    ? balances
                    : balances.where((b) => b.fournisseur.nom.toLowerCase().contains(_query)).toList();

                return ResponsiveTable(
                  emptyLabel: strings.fournisseursEmptyLabel,
                  columns: [
                    ResponsiveColumn(strings.fournisseursFieldNom, flex: 2),
                    ResponsiveColumn(strings.fournisseursFieldRc, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.fournisseursFieldTelephone, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.fournisseursFieldAdresse, flex: 2, hideOnCompact: true),
                    ResponsiveColumn(strings.fournisseursColSolde, flex: 1, alignment: AlignmentDirectional.centerEnd),
                    ResponsiveColumn(strings.actions, flex: 2, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final b in filtered) _row(context, strings, b, canEdit)],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, AppStrings strings, FournisseurBalance balance, bool canEdit) {
    final fournisseur = balance.fournisseur;
    final weOwe = balance.balance > 0;
    return [
      Text(
        fournisseur.nom,
        style: const TextStyle(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis,
      ),
      Text(fournisseur.rc ?? '', overflow: TextOverflow.ellipsis),
      Text(fournisseur.telephone ?? '', overflow: TextOverflow.ellipsis),
      Text(fournisseur.adresse ?? '', overflow: TextOverflow.ellipsis),
      Text(
        _amountFormat.format(balance.balance),
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: weOwe ? Theme.of(context).colorScheme.error : null,
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            tooltip: strings.fournisseursHistoryTooltip,
            onPressed: () =>
                showDialog(context: context, builder: (_) => FournisseurHistoryDialog(fournisseur: fournisseur)),
          ),
          if (canEdit) ...[
            IconButton(
              icon: const Icon(Icons.payments_outlined, size: 20, color: Colors.orange),
              tooltip: strings.fournisseursPaymentTooltip,
              onPressed: () => showDialog(
                context: context,
                builder: (_) => FournisseurPaymentDialog(fournisseur: fournisseur, balance: balance.balance),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: strings.edit,
              onPressed: () =>
                  showDialog(context: context, builder: (_) => FournisseurFormDialog(fournisseur: fournisseur)),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
              tooltip: strings.delete,
              onPressed: () => _delete(context, strings, fournisseur),
            ),
          ],
        ],
      ),
    ];
  }

  Future<void> _delete(BuildContext context, AppStrings strings, Fournisseur fournisseur) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.fournisseursDeleteTitle(fournisseur.nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(fournisseursServiceProvider).delete(actingUser: actingUser, id: fournisseur.id);
      if (context.mounted) showSuccessSnackbar(context, strings.fournisseursDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
