import 'package:flutter/material.dart';

/// One entry in the left sidebar: an icon, a label and the page it opens.
class NavItem {
  const NavItem({
    required this.label,
    required this.icon,
    required this.pageBuilder,
    this.roles,
  });

  final String label;
  final IconData icon;
  final WidgetBuilder pageBuilder;

  /// Roles allowed to see this item (see CLAUDE.md roles). Null means
  /// everyone (ADMIN, GERANT, CAISSIER).
  final List<String>? roles;

  bool visibleFor(String role) => roles == null || roles!.contains(role);
}
