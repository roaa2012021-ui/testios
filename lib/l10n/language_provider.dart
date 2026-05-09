import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_localizations.dart';

/// مزوّد اللغة — يدير تغيير اللغة وحفظها
class LanguageProvider extends ChangeNotifier {
  Locale? _locale;
  bool _isInitialized = false;

  Locale? get locale => _locale;
  bool get isInitialized => _isInitialized;

  /// هل اللغة الحالية RTL؟
  bool get isRtl {
    if (_locale == null) return false;
    final info = AppLocalizations.supportedLocaleInfos
        .firstWhere((e) => e.code == _locale!.languageCode,
            orElse: () => AppLocalizations.supportedLocaleInfos.first);
    return info.isRtl;
  }

  /// تهيئة — تحميل اللغة المحفوظة أو لغة الجهاز
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString('language_code');

    if (savedCode != null) {
      _locale = Locale(savedCode);
    }
    // لو ما عنده لغة محفوظة، Flutter سيستخدم لغة الجهاز تلقائياً عبر localeResolutionCallback

    _isInitialized = true;
    notifyListeners();
  }

  /// تغيير اللغة وحفظها
  Future<void> setLocale(Locale locale) async {
    if (_locale?.languageCode == locale.languageCode) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
    notifyListeners();
  }

  /// إعادة لـ "لغة الجهاز"
  Future<void> resetToSystem() async {
    _locale = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('language_code');
    notifyListeners();
  }

  /// resolver — يختار أفضل لغة من المتاحة
  static Locale localeResolutionCallback(
      Locale? deviceLocale, Iterable<Locale> supportedLocales) {
    if (deviceLocale != null) {
      for (final supported in supportedLocales) {
        if (supported.languageCode == deviceLocale.languageCode) {
          return supported;
        }
      }
    }
    return const Locale('en'); // fallback
  }
}
