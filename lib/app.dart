import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/locale_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.dart';
import 'features/auth/auth_providers.dart';
import 'features/auth/screens/login_screen.dart';

class EttahadiApp extends ConsumerWidget {
  const EttahadiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final locale = ref.watch(appLocaleProvider);
    final strings = ref.watch(appStringsProvider);

    return MaterialApp(
      title: strings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: locale,
      // Flutter derives the ambient text direction (RTL for 'ar') from this
      // list automatically — no manual Directionality override needed.
      supportedLocales: const [Locale('fr'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: currentUser == null ? const LoginScreen() : const AppShell(),
    );
  }
}
