import 'package:flutter/material.dart';

/// Generic type-to-filter replacement for [DropdownButtonFormField]. Even
/// a short list reads faster as "type a couple letters" than "open menu,
/// scroll, read every option" — and it means every dropdown in the app
/// behaves the same way, whether the list has 3 entries or 3 000 (same
/// pattern as `ClientSearchField`/`EleveurLinkField`, generalized).
///
/// The call-site shape intentionally mirrors [DropdownButtonFormField]:
/// [items] + [itemLabel] instead of a list of [DropdownMenuItem]s, the
/// same [value]/[onChanged]/[validator]/[decoration] contract — so
/// converting an existing dropdown is a mechanical swap.
class SearchableDropdownField<T extends Object> extends StatefulWidget {
  const SearchableDropdownField({
    super.key,
    required this.items,
    required this.itemLabel,
    required this.value,
    required this.onChanged,
    required this.decoration,
    this.validator,
    this.enabled = true,
    this.matcher,
  });

  final List<T> items;
  final String Function(T item) itemLabel;
  final T? value;
  final ValueChanged<T?> onChanged;
  final InputDecoration decoration;
  final FormFieldValidator<T>? validator;
  final bool enabled;

  /// Extra match predicate for filtering (e.g. match on a code or phone
  /// number too, not just the display label). Defaults to a
  /// case-insensitive substring match on [itemLabel].
  final bool Function(T item, String query)? matcher;

  @override
  State<SearchableDropdownField<T>> createState() => _SearchableDropdownFieldState<T>();
}

class _SearchableDropdownFieldState<T extends Object> extends State<SearchableDropdownField<T>> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  String _lastSelectedText = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _syncText(widget.value);
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(covariant SearchableDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _syncText(widget.value);
    }
  }

  void _syncText(T? value) {
    _lastSelectedText = value == null ? '' : widget.itemLabel(value);
    if (_controller.text != _lastSelectedText) {
      _controller.text = _lastSelectedText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // A manual edit that no longer matches the selected item's label clears
  // the selection, so the stored value can never drift from what's typed.
  void _onTextChanged() {
    if (widget.value != null && _controller.text != _lastSelectedText) {
      widget.onChanged(null);
    }
  }

  bool _matches(T item, String query) {
    final matcher = widget.matcher;
    if (matcher != null) return matcher(item, query);
    return widget.itemLabel(item).toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    return Autocomplete<T>(
      textEditingController: _controller,
      focusNode: _focusNode,
      displayStringForOption: widget.itemLabel,
      optionsBuilder: (textValue) {
        if (textValue.text.isEmpty) return widget.items;
        final q = textValue.text.toLowerCase();
        return widget.items.where((item) => _matches(item, q));
      },
      onSelected: (item) {
        _lastSelectedText = widget.itemLabel(item);
        widget.onChanged(item);
      },
      fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: widget.enabled,
          decoration: widget.decoration,
          validator: widget.validator == null ? null : (_) => widget.validator!(widget.value),
        );
      },
    );
  }
}
