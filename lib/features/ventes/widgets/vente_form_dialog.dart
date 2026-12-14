import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../database/app_database.dart';
import '../../auth/auth_providers.dart';
import '../../clients/clients_providers.dart';
import '../../produits/produits_providers.dart';
import '../ventes_providers.dart';
import '../ventes_service.dart';
import 'vente_line_draft.dart';
import 'vente_line_editor.dart';

/// Create/edit a sale draft (Facture or BL), or view a validated one
/// read-only. Validation and Avoir happen from [VentesScreen] (distinct,
/// explicit actions — CLAUDE.md rule 2: validated documents are never
/// edited).
class VenteFormDialog extends ConsumerStatefulWidget {
  const VenteFormDialog({super.key, this.document, this.initialLines = const []});

  final Document? document;
  final List<DocumentLine> initialLines;

  @override
  ConsumerState<VenteFormDialog> createState() => _VenteFormDialogState();
}

class _VenteFormDialogState extends ConsumerState<VenteFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _type;
  int? _clientId;
  late String _paymentMode;
  late DateTime _date;
  late final TextEditingController _vehiculeController;
  late final TextEditingController _chauffeurController;
  late List<VenteLineDraft> _lines;
  bool _saving = false;

  bool get _isEditing => widget.document != null;

  bool get _editable => widget.document == null || widget.document!.statut == 'DRAFT';

  @override
  void initState() {
    super.initState();
    final doc = widget.document;
    _type = doc?.type ?? venteTypes.first;
    _clientId = doc?.tiersId;
    _paymentMode = doc?.paymentMode ?? paymentModes.first;
    _date = doc?.date ?? DateTime.now();
    _vehiculeController = TextEditingController(text: doc?.vehiculeMatricule ?? '');
    _chauffeurController = TextEditingController(text: doc?.chauffeur ?? '');
    _lines = widget.initialLines.isEmpty
        ? [VenteLineDraft()]
        : [for (final line in widget.initialLines) VenteLineDraft.fromLine(line)];
  }

  @override
  void dispose() {
    _vehiculeController.dispose();
    _chauffeurController.dispose();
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
    final lineInputs = <VenteLineInput>[];
    for (final draft in _lines) {
      if (draft.produitId == null) continue;
      final produit = findProduit(produits, draft.produitId);
      if (produit == null) continue;
      if (draft.quantite <= 0) {
        showErrorSnackbar(context, ref.read(appStringsProvider).ventesLineQuantityPositive);
        return;
      }
      lineInputs.add(VenteLineInput(
        produitId: draft.produitId!,
        designation: produit.designation,
        quantite: draft.quantite,
        prixUnitaire: draft.prixUnitaire,
        tvaRate: draft.tvaRate,
      ));
    }
    if (lineInputs.isEmpty) {
      showErrorSnackbar(context, ref.read(appStringsProvider).ventesAddAtLeastOneLine);
      return;
    }

    setState(() => _saving = true);
    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    try {
      final service = ref.read(ventesServiceProvider);
      if (_isEditing) {
        await service.updateDraft(
          actingUser: actingUser,
          documentId: widget.document!.id,
          clientId: _clientId!,
          date: _date,
          paymentMode: _paymentMode,
          vehiculeMatricule: _vehiculeController.text,
          chauffeur: _chauffeurController.text,
          lines: lineInputs,
        );
      } else {
        await service.createDraft(
          actingUser: actingUser,
          type: _type,
          clientId: _clientId!,
          date: _date,
          paymentMode: _paymentMode,
          vehiculeMatricule: _vehiculeController.text,
          chauffeur: _chauffeurController.text,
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
    final clientsAsync = ref.watch(clientsListProvider);
    final produits = ref.watch(produitsListProvider).valueOrNull ?? [];
    final strings = ref.watch(appStringsProvider);

    return AlertDialog(
      title: Text(_titleFor(strings)),
      content: SizedBox(
        width: 860,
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
                      child: DropdownButtonFormField<String>(
                        initialValue: _type,
                        decoration: InputDecoration(labelText: strings.ventesFieldDocType),
                        items: [
                          DropdownMenuItem(value: 'FACTURE', child: Text(strings.ventesTypeFacture)),
                          DropdownMenuItem(value: 'BL', child: Text(strings.ventesTypeBl)),
                        ],
                        onChanged: (_isEditing || !_editable)
                            ? null
                            : (value) => setState(() => _type = value!),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      flex: 2,
                      child: clientsAsync.when(
                        data: (clients) => DropdownButtonFormField<int>(
                          initialValue: _clientId,
                          decoration: InputDecoration(labelText: strings.ventesColClient),
                          items: [for (final c in clients) DropdownMenuItem(value: c.id, child: Text(c.nom))],
                          onChanged: _editable ? (value) => setState(() => _clientId = value) : null,
                          validator: (v) => v == null ? strings.ventesClientRequired : null,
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
                          decoration: InputDecoration(labelText: strings.ventesColDate),
                          child: Text(DateFormat('dd/MM/yyyy', 'fr_FR').format(_date)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceMd),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _paymentMode,
                        decoration: InputDecoration(labelText: strings.ventesFieldPaymentMode),
                        items: [
                          for (final m in paymentModes)
                            DropdownMenuItem(value: m, child: Text(strings.ventesPaymentModeLabel(m))),
                        ],
                        onChanged: _editable ? (value) => setState(() => _paymentMode = value!) : null,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _vehiculeController,
                        enabled: _editable,
                        decoration: InputDecoration(labelText: strings.ventesFieldVehicule),
                      ),
                    ),
                    const SizedBox(width: AppTheme.spaceMd),
                    Expanded(
                      child: TextFormField(
                        controller: _chauffeurController,
                        enabled: _editable,
                        decoration: InputDecoration(labelText: strings.ventesFieldChauffeur),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spaceLg),
                Text(strings.ventesLinesTitle, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppTheme.spaceSm),
                for (final draft in _lines)
                  VenteLineEditor(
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
                      onPressed: () => setState(() => _lines.add(VenteLineDraft())),
                      icon: const Icon(Icons.add),
                      label: Text(strings.ventesAddLine),
                    ),
                  ),
                const Divider(height: AppTheme.spaceXl),
                _TotalsPreview(strings: strings, lines: _lines, paymentMode: _paymentMode),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_editable ? strings.cancel : strings.ventesClose),
        ),
        if (_editable)
          FilledButton(onPressed: _saving ? null : _submit, child: Text(strings.save)),
      ],
    );
  }

  String _titleFor(AppStrings strings) {
    final typeLabel = _type == 'BL' ? strings.ventesTypeBlLower : strings.ventesTypeFactureLower;
    if (!_isEditing) return strings.ventesNewSaleTitle(typeLabel);
    final doc = widget.document!;
    if (doc.statut == 'DRAFT') return strings.ventesEditDraftTitle;
    final docTypeLabel = doc.type == 'BL' ? strings.ventesTypeBl : strings.ventesTypeFacture;
    return strings.ventesDocTitle(docTypeLabel, doc.numero, doc.annee);
  }
}

/// Live HT/TVA/TTC preview while editing. The timbre line is only an
/// estimate (1% default) since the real bracket lookup happens server-side
/// in [VentesService] at save time.
class _TotalsPreview extends StatelessWidget {
  const _TotalsPreview({required this.strings, required this.lines, required this.paymentMode});

  final AppStrings strings;
  final List<VenteLineDraft> lines;
  final String paymentMode;

  static final _amountFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'DA', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    var totalHt = 0;
    var totalTva = 0;
    for (final draft in lines) {
      if (draft.produitId == null) continue;
      final lineHt = (draft.quantite * draft.prixUnitaire).round();
      totalHt += lineHt;
      totalTva += (lineHt * draft.tvaRate).round();
    }
    final timbre = paymentMode == 'Espèces' ? ((totalHt + totalTva) * 0.01).round() : 0;
    final totalTtc = totalHt + totalTva + timbre;

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _line(strings.ventesTotalHt, totalHt),
          _line(strings.ventesTotalTva, totalTva),
          if (paymentMode == 'Espèces') _line(strings.ventesTimbreEstimated, timbre),
          const SizedBox(height: AppTheme.spaceXs),
          _line(strings.ventesTotalTtc, totalTtc, bold: true),
        ],
      ),
    );
  }

  Widget _line(String label, int centimes, {bool bold = false}) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 16 : 14);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 180, child: Text(label, style: style, textAlign: TextAlign.end)),
          const SizedBox(width: AppTheme.spaceMd),
          SizedBox(width: 160, child: Text(_amountFormat.format(centimes / 100), style: style, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
