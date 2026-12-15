import 'package:flutter/material.dart';

import '../../../database/app_database.dart';

/// Type-to-filter client picker for the sale form. Clients can number in
/// the hundreds, so a plain dropdown that renders every option up front
/// doesn't scale — this filters as the user types instead (same pattern as
/// EleveurLinkField in features/clients/widgets).
class ClientSearchField extends StatefulWidget {
  const ClientSearchField({
    super.key,
    required this.clients,
    required this.selectedClientId,
    required this.onChanged,
    required this.enabled,
    required this.labelText,
    required this.requiredMessage,
  });

  final List<Client> clients;
  final int? selectedClientId;
  final ValueChanged<int?> onChanged;
  final bool enabled;
  final String labelText;
  final String requiredMessage;

  @override
  State<ClientSearchField> createState() => _ClientSearchFieldState();
}

class _ClientSearchFieldState extends State<ClientSearchField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String _lastSelectedText = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    final selected = _findById(widget.clients, widget.selectedClientId);
    if (selected != null) {
      _lastSelectedText = _labelFor(selected);
      _controller.text = _lastSelectedText;
    }
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // A manual edit that no longer matches the selected client's label
  // clears the selection, so the stored id can never drift from what's
  // actually typed in the field.
  void _onTextChanged() {
    if (widget.selectedClientId != null && _controller.text != _lastSelectedText) {
      widget.onChanged(null);
    }
  }

  static String _labelFor(Client c) => '${c.code} — ${c.nom}';

  static Client? _findById(List<Client> clients, int? id) {
    if (id == null) return null;
    for (final c in clients) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Client>(
      textEditingController: _controller,
      focusNode: _focusNode,
      displayStringForOption: _labelFor,
      optionsBuilder: (value) {
        if (value.text.isEmpty) return widget.clients;
        final q = value.text.toLowerCase();
        return widget.clients.where(
          (c) =>
              c.nom.toLowerCase().contains(q) ||
              c.code.toLowerCase().contains(q) ||
              (c.telephone ?? '').toLowerCase().contains(q),
        );
      },
      onSelected: (c) {
        _lastSelectedText = _labelFor(c);
        widget.onChanged(c.id);
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          decoration: InputDecoration(labelText: widget.labelText),
          validator: (_) => widget.selectedClientId == null ? widget.requiredMessage : null,
        );
      },
    );
  }
}
