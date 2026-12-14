import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/calculations/bank_transfer_eligibility.dart';
import '../../../core/exporters/bank_transfer_file_saver.dart';
import '../../../core/providers/locale_providers.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/responsive_table.dart';
import '../../auth/auth_providers.dart';
import '../bank_transfer_providers.dart';

final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');
final _amountFormat = NumberFormat.currency(
  locale: 'fr_FR',
  symbol: 'DA',
  decimalDigits: 2,
);

/// Period selection, summary cards, the eligibility/validation table, and
/// the "Exporter le fichier CPA" action (CLAUDE.md feature sections 3-6).
class VirementExportTab extends ConsumerStatefulWidget {
  const VirementExportTab({super.key});

  @override
  ConsumerState<VirementExportTab> createState() => _VirementExportTabState();
}

class _VirementExportTabState extends ConsumerState<VirementExportTab> {
  late DateTime _start;
  late DateTime _end;
  String _format = 'CSV';
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, 1);
    _end = DateTime(now.year, now.month + 1, 0);
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : _end,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() => isStart ? _start = picked : _end = picked);
  }

  ({DateTime start, DateTime end}) get _period => (start: _start, end: _end);

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final eligibilityAsync = ref.watch(
      bankTransferEligibilityProvider(_period),
    );

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterRow(strings),
          const SizedBox(height: AppTheme.spaceMd),
          eligibilityAsync.when(
            loading: () => const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) =>
                Expanded(child: Center(child: Text(strings.errorLabel(error)))),
            data: (eligibility) =>
                Expanded(child: _buildContent(context, strings, eligibility)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(AppStrings strings) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _pickDate(isStart: true),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: strings.virementsFieldPeriodeDu,
                isDense: true,
              ),
              child: Text(_dateFormat.format(_start)),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        Expanded(
          child: InkWell(
            onTap: () => _pickDate(isStart: false),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: strings.virementsFieldPeriodeAu,
                isDense: true,
              ),
              child: Text(_dateFormat.format(_end)),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        SizedBox(
          width: 140,
          child: DropdownButtonFormField<String>(
            initialValue: _format,
            decoration: InputDecoration(
              labelText: strings.virementsExportFormat,
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: 'CSV', child: Text('CSV')),
              DropdownMenuItem(value: 'TXT', child: Text('TXT')),
            ],
            onChanged: (value) => setState(() => _format = value!),
          ),
        ),
        const SizedBox(width: AppTheme.spaceMd),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: strings.virementsRefresh,
          onPressed: () =>
              ref.invalidate(bankTransferEligibilityProvider(_period)),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppStrings strings,
    List<BeneficiaryEligibility> eligibility,
  ) {
    final eligible = eligibility.where((e) => e.isEligible).toList();
    final missingRib = eligibility
        .where((e) => e.reasons.contains(BeneficiaryExclusionReason.missingRib))
        .length;
    final invalidAccounts = eligibility
        .where(
          (e) =>
              e.reasons.contains(BeneficiaryExclusionReason.invalidRib) ||
              e.reasons.contains(BeneficiaryExclusionReason.duplicateRib),
        )
        .length;
    final totalAmount = eligible.fold<int>(
      0,
      (sum, e) => sum + e.candidate.montant,
    );

    final columns = Responsive.dashboardCardsPerRow(Responsive.of(context));

    // A CustomScrollView rather than a plain Column: the header (cards +
    // banner + export button) has no fixed height budget on a short
    // window, so it must be free to push the table down and let the
    // whole page scroll instead of forcing the table's RenderFlex to
    // overflow (see CLAUDE.md "test every screen at 1024x640").
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _buildHeader(
            context,
            strings,
            columns,
            eligibility,
            eligible,
            missingRib,
            invalidAccounts,
            totalAmount,
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: true,
          child: Card(
            child: ResponsiveTable(
              emptyLabel: strings.virementsNoBeneficiary,
              columns: [
                ResponsiveColumn(strings.virementsColBeneficiaire, flex: 2),
                ResponsiveColumn(
                  strings.virementsColType,
                  flex: 1,
                  hideOnCompact: true,
                ),
                ResponsiveColumn(strings.virementsColRib, flex: 2),
                ResponsiveColumn(
                  strings.virementsColMontantLait,
                  flex: 1,
                  alignment: AlignmentDirectional.centerEnd,
                  hideOnCompact: true,
                ),
                ResponsiveColumn(
                  strings.virementsColPrimes,
                  flex: 1,
                  alignment: AlignmentDirectional.centerEnd,
                  hideOnCompact: true,
                ),
                ResponsiveColumn(
                  strings.virementsColDeductionAliments,
                  flex: 1,
                  alignment: AlignmentDirectional.centerEnd,
                  hideOnCompact: true,
                ),
                ResponsiveColumn(
                  strings.virementsColNet,
                  flex: 1,
                  alignment: AlignmentDirectional.centerEnd,
                ),
                ResponsiveColumn(strings.virementsColStatut, flex: 2),
              ],
              rows: [for (final e in eligibility) _row(context, strings, e)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppStrings strings,
    int columns,
    List<BeneficiaryEligibility> eligibility,
    List<BeneficiaryEligibility> eligible,
    int missingRib,
    int invalidAccounts,
    int totalAmount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = AppTheme.spaceMd;
            final cardWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: _CountCard(
                    label: strings.virementsCardTotalBeneficiaries,
                    count: eligibility.length,
                    icon: Icons.groups_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _CountCard(
                    label: strings.virementsCardEligible,
                    count: eligible.length,
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF1565C0),
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _CountCard(
                    label: strings.virementsCardMissingRib,
                    count: missingRib,
                    icon: Icons.warning_amber_rounded,
                    color: Colors.orange,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: _CountCard(
                    label: strings.virementsCardInvalidAccounts,
                    count: invalidAccounts,
                    icon: Icons.error_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppTheme.spaceMd),
        _TotalAmountBanner(amount: totalAmount, strings: strings),
        const SizedBox(height: AppTheme.spaceMd),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            onPressed: (_exporting || eligible.isEmpty)
                ? null
                : () => _export(context, strings, eligible),
            icon: _exporting
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.file_download_outlined),
            label: Text(strings.virementsExportButton),
          ),
        ),
      ],
    );
  }

  List<Widget> _row(
    BuildContext context,
    AppStrings strings,
    BeneficiaryEligibility e,
  ) {
    final c = e.candidate;
    final rib = c.rib;
    return [
      Text(
        c.nom,
        style: const TextStyle(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis,
      ),
      Text(strings.virementsTypeEleveur, overflow: TextOverflow.ellipsis),
      Text(
        rib == null || rib.isEmpty
            ? '—'
            : '•••• ${rib.length >= 4 ? rib.substring(rib.length - 4) : rib}',
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        _amountFormat.format(c.montantLait / 100),
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        _amountFormat.format(c.primes / 100),
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        _amountFormat.format(c.deductionAliments / 100),
        overflow: TextOverflow.ellipsis,
      ),
      Text(
        _amountFormat.format(c.montant / 100),
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: c.montant <= 0 ? Theme.of(context).colorScheme.error : null,
        ),
      ),
      _EligibilityChip(eligibility: e, strings: strings),
    ];
  }

  Future<void> _export(
    BuildContext context,
    AppStrings strings,
    List<BeneficiaryEligibility> eligible,
  ) async {
    final total = eligible.fold<int>(0, (sum, e) => sum + e.candidate.montant);
    final confirmed = await confirmDialog(
      context,
      title: strings.virementsConfirmExportTitle,
      message: strings.virementsConfirmExportMessage(
        eligible.length,
        _amountFormat.format(total / 100),
      ),
      confirmLabel: strings.virementsExportButton,
    );
    if (!confirmed) return;

    final actingUser = ref.read(currentUserProvider);
    if (actingUser == null) return;

    setState(() => _exporting = true);
    try {
      final service = ref.read(bankTransferServiceProvider);
      final exportId = await service.generateExport(
        actingUser: actingUser,
        periodStart: _start,
        periodEnd: _end,
        format: _format,
      );
      final bytes = await service.buildExportFile(exportId);
      final reference = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
      final path = await saveBankTransferFile(
        fileName: 'ettahadi_virements_$reference',
        extension: service.exporterFileExtension(_format),
        bytes: bytes,
      );
      if (path != null) {
        await service.markDownloaded(exportId);
      }

      ref.invalidate(bankTransferEligibilityProvider(_period));
      ref.invalidate(bankTransferExportsListProvider);

      if (!context.mounted) return;
      showSuccessSnackbar(
        context,
        path == null
            ? strings.virementsExportSuccess
            : strings.virementsSavedAt(path),
      );
    } catch (e) {
      final message = e is StateError
          ? e.message
          : strings.virementsExportError;
      if (context.mounted) showErrorSnackbar(context, message);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: AppTheme.spaceSm),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spaceMd),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalAmountBanner extends StatelessWidget {
  const _TotalAmountBanner({required this.amount, required this.strings});

  final int amount;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spaceLg,
        vertical: AppTheme.spaceMd,
      ),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryGreen.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.account_balance, color: AppTheme.primaryGreen),
          const SizedBox(width: AppTheme.spaceSm),
          Text(
            strings.virementsCardTotalAmount,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Text(
            _amountFormat.format(amount / 100),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppTheme.primaryGreen,
            ),
          ),
        ],
      ),
    );
  }
}

class _EligibilityChip extends StatelessWidget {
  const _EligibilityChip({required this.eligibility, required this.strings});

  final BeneficiaryEligibility eligibility;
  final AppStrings strings;

  String _reasonLabel(BeneficiaryExclusionReason reason) => switch (reason) {
    BeneficiaryExclusionReason.missingRib => strings.reasonMissingRib,
    BeneficiaryExclusionReason.invalidRib => strings.reasonInvalidRib,
    BeneficiaryExclusionReason.duplicateRib => strings.reasonDuplicateRib,
    BeneficiaryExclusionReason.zeroOrNegativeAmount =>
      strings.reasonZeroOrNegative,
    BeneficiaryExclusionReason.alreadyExported => strings.reasonAlreadyExported,
  };

  @override
  Widget build(BuildContext context) {
    if (eligibility.isEligible) {
      return Chip(
        label: Text(strings.virementsStatusEligible),
        backgroundColor: AppTheme.primaryGreen.withValues(alpha: 0.12),
        labelStyle: const TextStyle(color: AppTheme.primaryGreen),
        visualDensity: VisualDensity.compact,
      );
    }
    final reasons = eligibility.reasons.map(_reasonLabel).join(' • ');
    return Tooltip(
      message: reasons,
      child: Chip(
        label: Text(
          strings.virementsStatusExcluded,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Theme.of(
          context,
        ).colorScheme.error.withValues(alpha: 0.12),
        labelStyle: TextStyle(color: Theme.of(context).colorScheme.error),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
