import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/search_field.dart';
import '../rapports_providers.dart';

/// Global search across past operations: ventes, achats, milk statements
/// and expenses (CLAUDE.md Phase 6).
class GlobalSearchTab extends ConsumerStatefulWidget {
  const GlobalSearchTab({super.key});

  @override
  ConsumerState<GlobalSearchTab> createState() => _GlobalSearchTabState();
}

class _GlobalSearchTabState extends ConsumerState<GlobalSearchTab> {
  final _controller = TextEditingController();
  String _query = '';

  static final _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final resultsAsync = ref.watch(globalSearchProvider(_query));

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchField(
            controller: _controller,
            hintText: strings.rapportsSearchHint,
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppTheme.spaceMd),
          Expanded(
            child: Card(
              child: _query.trim().isEmpty
                  ? Center(child: Text(strings.rapportsSearchPlaceholder))
                  : resultsAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text(strings.errorLabel(error))),
                      data: (results) {
                        if (results.isEmpty) {
                          return Center(child: Text(strings.rapportsNoResults));
                        }
                        return ListView.separated(
                          itemCount: results.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final r = results[index];
                            return ListTile(
                              leading: SizedBox(width: 110, child: Text(r.type, style: const TextStyle(fontWeight: FontWeight.w600))),
                              title: Text(r.description, overflow: TextOverflow.ellipsis),
                              trailing: Text('${_dateFormat.format(r.date)}   ${r.amount}'),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
