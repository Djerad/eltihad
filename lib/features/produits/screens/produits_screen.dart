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
import '../produits_providers.dart';
import '../widgets/produit_form_dialog.dart';

class ProduitsScreen extends ConsumerStatefulWidget {
  const ProduitsScreen({super.key});

  @override
  ConsumerState<ProduitsScreen> createState() => _ProduitsScreenState();
}

class _ProduitsScreenState extends ConsumerState<ProduitsScreen> {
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
    final produitsAsync = ref.watch(produitsListProvider);
    final canEdit = ref.watch(currentUserProvider)?.role != 'CAISSIER';
    final strings = ref.watch(appStringsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            SearchField(
              controller: _searchController,
              hintText: strings.produitsSearchHint,
              onChanged: (value) => setState(() => _query = value.toLowerCase()),
            ),
            const Spacer(),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const ProduitFormDialog()),
                icon: const Icon(Icons.add),
                label: Text(strings.produitsNewProduct),
              ),
          ],
        ),
        const SizedBox(height: AppTheme.spaceMd),
        Expanded(
          child: Card(
            child: produitsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(strings.errorLabel(error))),
              data: (produits) {
                final filtered = _query.isEmpty
                    ? produits
                    : produits
                        .where((p) =>
                            p.designation.toLowerCase().contains(_query) ||
                            p.code.toLowerCase().contains(_query))
                        .toList();

                return ResponsiveTable(
                  emptyLabel: strings.produitsEmpty,
                  columns: [
                    ResponsiveColumn(strings.produitsColCode, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.produitsColDesignation, flex: 2),
                    ResponsiveColumn(strings.produitsColUnite, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(
                      strings.produitsColPrixAchat,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(
                      strings.produitsColPrixVente,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                    ResponsiveColumn(
                      strings.produitsColTva,
                      flex: 1,
                      alignment: AlignmentDirectional.centerEnd,
                      hideOnCompact: true,
                    ),
                    ResponsiveColumn(strings.produitsColStatut, flex: 1, hideOnCompact: true),
                    ResponsiveColumn(strings.actions, flex: 1, alignment: AlignmentDirectional.centerEnd),
                  ],
                  rows: [for (final p in filtered) _row(context, strings, p, canEdit)],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, AppStrings strings, Produit produit, bool canEdit) {
    return [
      Text(produit.code, overflow: TextOverflow.ellipsis),
      Text(
        produit.designation,
        style: const TextStyle(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis,
      ),
      Text(strings.produitsUniteLabel(produit.unite), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(produit.prixAchat / 100), overflow: TextOverflow.ellipsis),
      Text(_amountFormat.format(produit.prixVente / 100), overflow: TextOverflow.ellipsis),
      Text('${(produit.tvaRate * 100).toStringAsFixed(0)} %'),
      Text(
        produit.active ? strings.produitsStatusActive : strings.produitsStatusInactive,
        style: TextStyle(color: produit.active ? AppTheme.primaryGreen : Colors.grey),
      ),
      canEdit
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  tooltip: strings.edit,
                  onPressed: () => showDialog(context: context, builder: (_) => ProduitFormDialog(produit: produit)),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                  tooltip: strings.delete,
                  onPressed: () => _delete(context, strings, produit),
                ),
              ],
            )
          : const SizedBox.shrink(),
    ];
  }

  Future<void> _delete(BuildContext context, AppStrings strings, Produit produit) async {
    final confirmed = await confirmDialog(
      context,
      title: strings.produitsDeleteTitle(produit.designation),
      message: strings.deleteConfirmMessage,
      confirmLabel: strings.delete,
      danger: true,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;
    try {
      await ref.read(produitsServiceProvider).delete(actingUser: actingUser, id: produit.id);
      if (context.mounted) showSuccessSnackbar(context, strings.produitsDeleted);
    } catch (e) {
      final message = e is StateError ? e.message : strings.errorDeleting;
      if (context.mounted) showErrorSnackbar(context, message);
    }
  }
}
