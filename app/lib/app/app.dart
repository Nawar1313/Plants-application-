import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/storage/local_storage.dart';
import '../l10n/generated/app_localizations.dart';
import 'router.dart';
import 'theme.dart';

part 'app.g.dart';

@riverpod
Locale appLocale(Ref ref) {
  final saved = LocalStorage.getString('locale') ?? 'ar';
  return Locale(saved);
}

class GhosnApp extends ConsumerWidget {
  const GhosnApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Ghosn',
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: GhosnTheme.light(),
      darkTheme: GhosnTheme.dark(),
      routerConfig: router,
    );
  }
}
