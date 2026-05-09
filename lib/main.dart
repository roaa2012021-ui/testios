import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'l10n/language_provider.dart';
import 'screens/login_screen.dart';

// Provider بسيط بدون الاعتماد على package إضافي (لو ما عندك provider)
class LanguageProviderInherited extends InheritedNotifier<LanguageProvider> {
  const LanguageProviderInherited({
    super.key,
    required LanguageProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static LanguageProvider of(BuildContext context) {
    final widget = context
        .dependOnInheritedWidgetOfExactType<LanguageProviderInherited>();
    return widget!.notifier!;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final langProvider = LanguageProvider();
  await langProvider.init();

  runApp(CopyTradingApp(languageProvider: langProvider));
}

class CopyTradingApp extends StatelessWidget {
  final LanguageProvider languageProvider;
  const CopyTradingApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return LanguageProviderInherited(
      notifier: languageProvider,
      child: AnimatedBuilder(
        animation: languageProvider,
        builder: (context, _) {
          return MaterialApp(
            title: 'Copy Trading',
            debugShowCheckedModeBanner: false,
            // ─── الترجمات ──────────────────────────────────
            locale: languageProvider.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (deviceLocale, supportedLocales) {
              // إذا المستخدم اختار لغة → نستخدمها
              if (languageProvider.locale != null) {
                return languageProvider.locale;
              }
              // وإلا نستخدم لغة الجهاز إذا متاحة
              return LanguageProvider.localeResolutionCallback(
                  deviceLocale, supportedLocales);
            },
            // ─── الثيم ─────────────────────────────────────
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0A0E1A),
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF00D4AA),
                secondary: Color(0xFFF59E0B),
              ),
              fontFamily: 'Cairo',
            ),
            home: const LoginScreen(),
            // ─── دعم RTL تلقائي حسب اللغة ─────────────────
            builder: (context, child) {
              return Directionality(
                textDirection: languageProvider.isRtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child ?? const SizedBox(),
              );
            },
          );
        },
      ),
    );
  }
}
