import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Index of the sidebar item currently selected.
final selectedNavIndexProvider = StateProvider<int>((ref) => 0);
