import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/calculations/document_totals.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/searchable_dropdown_field.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../fournisseurs/fournisseurs_providers.dart';
import '../../produits/produits_providers.dart';
import '../achats_providers.dart';
import '../achats_service.dart';
import 'achat_line_draft.dart';
import 'achat_line_editor.dart';

/// Create/edit a Bon d'entrée draft, or view a validated one read-only.
/// Validation itself happens from [AchatsScreen] (a distinct, explicit
/// action — CLAUDE.md rule 2: validated documents are never edited).
class AchatFormDialog extends ConsumerStatefulWidget {
  const AchatFormDialog({super.key, this.document, this.initialLines = const []});

  final Document? document;
  final List<DocumentLine> initialLines;

  @override
  ConsumerState<AchatFormDialog> createState() => _AchatFormDialogState();
}

class _AchatFormDialogState extends ConsumerState<AchatFormDialog> {
  final _formKey = GlobalKey<FormState>();
  int? _fournisseurId;
  late DateTime _date;
  late String _paymentMode;
  late List<AchatLineDraft> _lines;
  bool _saving = false;

  bool get _isEditing => widget.document != null;

  bool get _editable => widget.document == null || widget.document!.statut == 'DRAFT';

  @override
  void initState() {
    super.initState();
    _fournisseurId = widget.document?.tiersId;
    _date = widget.document?.date ?? DateTime.now();
    _paymentMode = widget.document?.paymentMode ?? achatPaymentModes.first;
    _lines = widget.initialLines.isEmpty
        ? [AchatLineDraft()]
        : [for (final line in widget.initialLines) AchatLineDraft.fromLine(line)];
  }

  @override
  void dispose() {
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final produits = ref.read(produitsListProvider).valueOrNull ?? [];
    final lineInputs = <AchatLineInput>[];
    for (final draft in _lines) {
      if (draft.produitId == null) continue;
      final produit = findProduit(produits, draft.produitId);
      if (produit == null) continue;
      if (draft.quantite <= 0) {
        showErrorSnackbar(context, ref.read(appStringsProvider).achatsLineQuantityPositive);
        return;
      }
      lineInputs.add(AchatLineInput(
        produitId: draft.produitId!,
        designation: produit.designation,
        quantite: draft.quantite,
        prixUnitaire: draft.prixUnitaire,
        tvaRate: draft.tvaRate,
      ));
    }
    if (lineInputs.isEmpty) {
      showErrorSnackbar(context, ref.read(appStringsProvider).achatsAddAtLeastOneLine);
      return;
    }

    setState(() => _saving = true);
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(achatsServiceProvider);
      if (_isEditing) {
        await service.updateDraft(
          actingUser: actingUser,
          documentId: widget.document!.id,
          fournisseurId: _fournisseurId!,
          date: _date,
          paymentMode: _paymentMode,
          lines: lineInputs,
        );
      } else {
        await service.createDraft(
          actingUser: actingUser,
          fournisseurId: _fournisseurId!,
          date: _date,
          paymentMode: _paymentMode,
          lines: lineInputs,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      final message = e is StateError ? e.message : ref.read(appStringsProvider).genericError;
      if (mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fournisseursAsync = ref.watch(fournisseursListProvider);
    final produits = ref.watch(produitsListProvider).valueOrNull ?? [];
    final totals = computeDocumentTotals([
      for (final d in _lines)
        if (d.produitId != null) DocumentLineAmount(quantite: d.quantite, prixUnitaire: d.prixUnitaire, tvaRate: d.tvaRate),
    ]);
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_titleFor(strings)),
      content: SizedBox(
        width: 820,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: fournisseursAsync.when(
                        data: (fournisseurs) => SearchableDropdownField<Fournisseur>(
                          items: fournisseurs,
                          itemLabel: (f) => f.nom,
                          value: fournisseurs.where((f) => f.id == _fournisseurId).firstOrNull,
                          enabled: _editable,
                          decoration: InputDecoration(labelText: strings.achatsFieldFournisseur),
                          onChanged: (f) => setState(() => _fournisseurId = f?.id),
                          validator: (v) => v == null ? strings.achatsFournisseurRequired : null,
                        ),
                        loading: () => const LinearProgressIndicator(),
                        error: (error, _) => Text(strings.errorLabel(error)),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: InkWell(
                        onTap: _editable ? _pickDate : null,
                        child: InputDecorator(
                          decoration: InputDecoration(labelText: strings.achatsColDate),
                          child: Text(DateFormat('dd/MM/yyyy', 'fr_FR').format(_date)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                SearchableDropdownField<String>(
                  items: achatPaymentModes,
                  itemLabel: strings.achatsPaymentModeLabel,
                  value: _paymentMode,
                  enabled: _editable,
                  decoration: InputDecoration(labelText: strings.achatsFieldPaymentMode),
                  onChanged: (value) => setState(() => _paymentMode = value ?? _paymentMode),
                ),
                const SizedBox(height: AppTheme.spaceLg),
                Text(strings.achatsLinesTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppTheme.spaceSm),
                for (final draft in _lines)
                  AchatLineEditor(
                    key: ObjectKey(draft),
                    draft: draft,
                    produits: produits,
                    editable: _editable,
                    onChanged: () => setState(() {}),
                    onRemove: () => setState(() {
                      _lines.remove(draft);
                      draft.dispose();
                    }),
                  ),
                if (_editable)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _lines.add(AchatLineDraft())),
                      icon: const Icon(Icons.add),
                      label: Text(strings.achatsAddLine),
                    ),
                  ),
                const Divider(height: AppTheme.spaceXl),
                _TotalsSummary(strings: strings, totals: totals),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_editable ? strings.cancel : strings.achatsClose),
        ),
        if (_editable)
          FilledButton(onPressed: _saving ? null : _submit, child: Text(strings.save)),
      ],
    );
  }

  String _titleFor(AppStrings strings) {
    if (!_isEditing) return strings.achatsNewEntryButton;
    final doc = widget.document!;
    if (doc.statut == 'DRAFT') return strings.achatsEditTitle;
    return strings.achatsDocTitle(doc.numero, doc.annee);
  }
}

class _TotalsSummary extends StatelessWidget {
  const _TotalsSummary({required this.strings, required this.totals});

  final AppStrings strings;
  final DocumentTotals totals;

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _line(strings.achatsTotalHt, totals.totalHt),
          _line(strings.achatsTotalTva, totals.totalTva),
          const SizedBox(height: AppTheme.spaceXs),
          _line(strings.achatsTotalTtc, totals.totalTtc, bold: true),
        ],
      ),
    );
  }

  Widget _line(String label, int montant, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 16 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 120, child: Text(label, style: style, textAlign: TextAlign.end)),
          const SizedBox(width: AppTheme.spaceMd),
          SizedBox(width: 160, child: Text(_amountFormat.format(montant), style: style, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
