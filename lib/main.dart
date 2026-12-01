import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/localization/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_notifier.dart';
import 'features/notifications/data/push_notification_service.dart';
import 'features/notifications/presentation/widgets/push_notifications_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Filet de sécurité : une erreur d'affichage ne doit jamais montrer l'écran
  // rouge/jaune du framework sur le téléphone.
  ErrorWidget.builder = (details) => const _UnexpectedErrorView();
  await PushNotificationService.initializeFirebase();
  runApp(
    const ProviderScope(child: PushNotificationsGate(child: HekiCleanApp())),
  );
}

class HekiCleanApp extends ConsumerWidget {
  const HekiCleanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'Heki Clean',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
      locale: locale,
      supportedLocales: const [Locale('fr', 'FR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}

class _UnexpectedErrorView extends StatelessWidget {
  const _UnexpectedErrorView();

  @override
  Widget build(BuildContext context) => const Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: Color(0xFFE9EFF9),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: DefaultTextStyle(
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF141A2B),
            ),
            child: Text(
              'Un affichage inattendu s’est produit.\n'
              'Revenez en arrière puis rouvrez cet écran.',
            ),
          ),
        ),
      ),
    ),
  );
}
