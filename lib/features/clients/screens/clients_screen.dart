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
import '../clients_providers.dart';
import '../clients_service.dart';
import '../widgets/client_form_dialog.dart';
import '../widgets/client_history_dialog.dart';
import '../widgets/client_payment_dialog.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final balancesAsync = ref.watch(clientBalancesProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.clientsSearchHint,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const ClientFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.clientsNewLabel),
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
                    : balances
                        .where((b) =>
                            b.client.nom.toLowerCase().contains(_query) ||
                            b.client.code.toLowerCase().contains(_query))
                        .toList();

                return ResponsiveTable(
                  emptyLabel: strings.clientsEmptyLabel,
                  columns: [
                    ResponsiveColumn(strings.clientsFieldCode, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.clientsFieldNom, flex: 2),
                    ResponsiveColumn(strings.clientsFieldActivite, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.clientsFieldTelephone, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.clientsColSolde, flex: 1, alignment: AlignmentDirectional.centerEnd),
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

  List<Widget> _row(BuildContext context, AppStrings strings, ClientBalance balance, bool canEdit) {
    final client = balance.client;
    final owesCoop = balance.balance > 0;
    return [
      Text(client.code, overflow: TextOverflow.ellipsis),
      Text(
        client.nom,
        style: const TextStyle(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis,
      ),
      Text(client.activite ?? '', overflow: TextOverflow.ellipsis),
      Text(client.telephone ?? '', overflow: TextOverflow.ellipsis),
      Text(
        _amountFormat.format(balance.balance / 100),
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: owesCoop ? Theme.of(context).colorScheme.error : null,
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            tooltip: strings.clientsHistoryTooltip,
            onPressed: () => showDialog(context: context, builder: (_) => ClientHistoryDialog(client: client)),
          ),
          if (canEdit) ...[
            IconButton(
              icon: const Icon(Icons.payments_outlined, size: 20, color: Colors.orange),
              tooltip: strings.clientsPaymentTooltip,
              onPressed: () => showDialog(
                context: context,
                builder: (_) => ClientPaymentDialog(client: client, balance: balance.balance),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: strings.edit,
              onPressed: () => showDialog(context: context, builder: (_) => ClientFormDialog(client: client)),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
              tooltip: strings.delete,
              onPressed: () => _delete(context, strings, client),
            ),
          ],
        ],
      ),
    ];
  }

  Future<void> _delete(BuildContext context, AppStrings strings, Client client) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.clientsDeleteTitle(client.nom),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(clientsServiceProvider).delete(actingUser: actingUser, id: client.id);
      if (context.mounted) showSuccessSnackbar(context, strings.clientsDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
