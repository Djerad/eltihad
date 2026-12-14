import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Lays out form fields in 1/2/3 columns depending on the screen size
/// (see CLAUDE.md "Responsive rules"). Each child takes one "cell"; wrap a
/// child in [fullWidth] to make it span the whole row (e.g. a notes field).
class ResponsiveFormGrid extends StatelessWidget {
  const ResponsiveFormGrid({super.key, required this.children});

  final List<Widget> children;

  static Widget fullWidth(Widget child) => _FullWidthFormField(child: child);

  @override
  Widget build(BuildContext context) {
    final columns = Responsive.formColumns(Responsive.of(context));

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = AppTheme.spaceMd;
        final cellWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(
                width: child is _FullWidthFormField ? constraints.maxWidth : cellWidth,
                child: child is _FullWidthFormField ? child.child : child,
              ),
          ],
        );
      },
    );
  }
}

class _FullWidthFormField extends StatelessWidget {
  const _FullWidthFormField({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
