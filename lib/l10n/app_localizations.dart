import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart';

/// مدير الترجمات — يحمّل JSON ويوفّر الترجمة عبر context.tr('key')
class AppLocalizations {
  final Locale locale;
  Map<String, dynamic> _translations = {};

  AppLocalizations(this.locale);

  /// قائمة اللغات المدعومة (قابلة للإضافة)
  static const List<LocaleInfo> supportedLocaleInfos = [
    LocaleInfo(code: 'en', name: 'English', nativeName: 'English', flag: '🇬🇧'),
    LocaleInfo(code: 'ar', name: 'Arabic', nativeName: 'العربية', flag: '🇸🇦', isRtl: true),
    LocaleInfo(code: 'hi', name: 'Hindi', nativeName: 'हिन्दी', flag: '🇮🇳'),
    LocaleInfo(code: 'zh', name: 'Chinese', nativeName: '中文', flag: '🇨🇳'),
    LocaleInfo(code: 'es', name: 'Spanish', nativeName: 'Español', flag: '🇪🇸'),
    LocaleInfo(code: 'tr', name: 'Turkish', nativeName: 'Türkçe', flag: '🇹🇷'),
    LocaleInfo(code: 'ru', name: 'Russian', nativeName: 'Русский', flag: '🇷🇺'),
    LocaleInfo(code: 'pt', name: 'Portuguese', nativeName: 'Português', flag: '🇧🇷'),
    LocaleInfo(code: 'id', name: 'Indonesian', nativeName: 'Indonesia', flag: '🇮🇩'),
    LocaleInfo(code: 'fr', name: 'French', nativeName: 'Français', flag: '🇫🇷'),
  ];

  static List<Locale> get supportedLocales =>
      supportedLocaleInfos.map((e) => Locale(e.code)).toList();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// تحميل ملف الترجمة
  Future<bool> load() async {
    final code = locale.languageCode;
    try {
      final jsonStr =
          await rootBundle.loadString('lib/l10n/translations/$code.json');
      _translations = json.decode(jsonStr);
      return true;
    } catch (e) {
      // fallback للإنجليزية
      final jsonStr =
          await rootBundle.loadString('lib/l10n/translations/en.json');
      _translations = json.decode(jsonStr);
      return true;
    }
  }

  /// الحصول على ترجمة بمفتاح بصيغة "section.key" مثل "login.title"
  String tr(String keyPath, {Map<String, String>? params}) {
    final keys = keyPath.split('.');
    dynamic value = _translations;
    for (final k in keys) {
      if (value is Map && value.containsKey(k)) {
        value = value[k];
      } else {
        return keyPath; // لو ما لقاها، يرجع المفتاح
      }
    }
    String result = value?.toString() ?? keyPath;

    // استبدال المتغيرات {var}
    if (params != null) {
      params.forEach((key, val) {
        result = result.replaceAll('{$key}', val);
      });
    }
    return result;
  }
}

/// معلومات اللغة (كود + اسم + علم + اتجاه)
class LocaleInfo {
  final String code;
  final String name;
  final String nativeName;
  final String flag;
  final bool isRtl;

  const LocaleInfo({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
    this.isRtl = false,
  });
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocaleInfos
        .any((e) => e.code == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final loc = AppLocalizations(locale);
    await loc.load();
    return loc;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

/// extension للراحة: context.tr('key')
extension LocalizationExtension on BuildContext {
  String tr(String key, {Map<String, String>? params}) {
    return AppLocalizations.of(this).tr(key, params: params);
  }
}
