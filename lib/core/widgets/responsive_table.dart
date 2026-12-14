import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/locale_providers.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// One column of a [ResponsiveTable]: a proportional width (`flex`, like
/// `Expanded`) instead of a fixed pixel width, so the table always fits the
/// available space with no horizontal scrollbar. Lower-priority columns can
/// be hidden on Compact screens (see CLAUDE.md "less important columns
/// hidden on Compact").
///
/// [alignment] defaults to the directional (RTL-aware) start edge, so
/// column content lines up correctly in both French (LTR) and Arabic (RTL).
class ResponsiveColumn {
  const ResponsiveColumn(
    this.label, {
    this.flex = 1,
    this.alignment = AlignmentDirectional.centerStart,
    this.hideOnCompact = false,
  });

  final String label;
  final int flex;
  final AlignmentGeometry alignment;
  final bool hideOnCompact;
}

/// A data table laid out with flexible (proportional) column widths instead
/// of Material's [DataTable], which only auto-sizes to content and forces a
/// horizontal scrollbar once columns no longer fit. Only the row list
/// scrolls vertically; the table itself always fits the given width.
class ResponsiveTable extends ConsumerWidget {
  const ResponsiveTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyLabel,
  });

  final List<ResponsiveColumn> columns;
  final List<List<Widget>> rows;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (rows.isEmpty) {
      return Center(child: Text(emptyLabel ?? ref.watch(appStringsProvider).noData));
    }

    final compact = Responsive.isCompact(context);
    final visible = [for (var i = 0; i < columns.length; i++) if (!(compact && columns[i].hideOnCompact)) i];

    return Column(
      children: [
        Container(
          color: AppTheme.backgroundColor,
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
          child: _CellsRow(
            columns: columns,
            visible: visible,
            cells: [
              for (final i in visible)
                Text(
                  columns[i].label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTheme.spaceMd, vertical: AppTheme.spaceSm),
              child: _CellsRow(columns: columns, visible: visible, cells: rows[index]),
            ),
          ),
        ),
      ],
    );
  }
}

class _CellsRow extends StatelessWidget {
  const _CellsRow({required this.columns, required this.visible, required this.cells});

  final List<ResponsiveColumn> columns;
  final List<int> visible;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (final i in visible) ...[
          if (i != visible.first) const SizedBox(width: AppTheme.spaceSm),
          Expanded(
            flex: columns[i].flex,
            child: Align(alignment: columns[i].alignment, child: cells[i]),
          ),
        ],
      ],
    );
  }
}
