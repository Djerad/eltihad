import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/locale_providers.dart';
import '../../../database/app_database.dart';
import '../../eleveurs/eleveurs_providers.dart';
import '../clients_providers.dart';

/// Searchable picker for `clients.is_eleveur_id` (optional link to an
/// existing breeder, for the rare case a client wasn't created through
/// `EleveursService.create` — which already links the two automatically).
///
/// A plain dropdown doesn't scale once there are hundreds of breeders: it
/// renders every option up front. This filters as the user types instead,
/// same as typing a name into a search box. An éleveur already linked to
/// a *different* client is excluded so the same breeder can't end up
/// linked twice.
class EleveurLinkField extends ConsumerWidget {
  const EleveurLinkField({
    super.key,
    required this.currentClientId,
    required this.selectedEleveurId,
    required this.onChanged,
  });

  final int? currentClientId;
  final int? selectedEleveurId;
  final ValueChanged<int?> onChanged;

  static String _labelFor(Eleveur e) => '${e.code} — ${e.nom}${e.prenom == null ? '' : ' ${e.prenom}'}';

  Eleveur? _findById(List<Eleveur> eleveurs, int? id) {
    if (id == null) return null;
    for (final e in eleveurs) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final eleveursAsync = ref.watch(eleveursListProvider);
    final allClients = ref.watch(clientsListProvider).valueOrNull ?? const <Client>[];

    return eleveursAsync.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => const SizedBox.shrink(),
      data: (eleveurs) {
        final linkedToOtherClient = <int>{
          for (final c in allClients)
            if (c.isEleveurId != null && c.id != currentClientId) c.isEleveurId!,
        };
        final available = eleveurs.where((e) => e.active && !linkedToOtherClient.contains(e.id)).toList();
        final selected = _findById(eleveurs, selectedEleveurId);

        return Autocomplete<Eleveur>(
          displayStringForOption: _labelFor,
          initialValue: TextEditingValue(text: selected == null ? '' : _labelFor(selected)),
          optionsBuilder: (value) {
            if (value.text.isEmpty) return available;
            final q = value.text.toLowerCase();
            return available.where(
              (e) =>
                  e.code.toLowerCase().contains(q) ||
                  e.nom.toLowerCase().contains(q) ||
                  (e.prenom ?? '').toLowerCase().contains(q),
            );
          },
          onSelected: (e) => onChanged(e.id),
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                labelText: strings.clientsFieldEleveurLink,
                hintText: strings.clientsEleveurLinkNone,
                suffixIcon: selectedEleveurId == null
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: strings.clientsEleveurLinkNone,
                        onPressed: () {
                          controller.clear();
                          onChanged(null);
                        },
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
