import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = LanguageProviderInherited.of(context);
    final currentCode = langProvider.locale?.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('language.title'),
            style: const TextStyle(
                color: Color(0xFF00D4AA), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF00D4AA)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              context.tr('language.subtitle'),
              style: const TextStyle(
                  color: Color(0xFF9CA3AF), fontSize: 13),
            ),
          ),
          const SizedBox(height: 12),

          // خيار "لغة النظام"
          _buildLanguageTile(
            context: context,
            flag: '🌐',
            name: context.tr('language.system'),
            nativeName: '',
            isSelected: currentCode == null,
            onTap: () async {
              await langProvider.resetToSystem();
              if (context.mounted) Navigator.pop(context);
            },
          ),
          const Divider(color: Color(0xFF1F2937), height: 24),

          // قائمة اللغات
          ...AppLocalizations.supportedLocaleInfos.map((info) {
            return _buildLanguageTile(
              context: context,
              flag: info.flag,
              name: info.name,
              nativeName: info.nativeName,
              isSelected: currentCode == info.code,
              onTap: () async {
                await langProvider.setLocale(Locale(info.code));
                if (context.mounted) Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLanguageTile({
    required BuildContext context,
    required String flag,
    required String name,
    required String nativeName,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF00D4AA).withValues(alpha: 0.08)
            : const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? const Color(0xFF00D4AA).withValues(alpha: 0.5)
              : const Color(0xFF1F2937),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        leading: Text(flag, style: const TextStyle(fontSize: 28)),
        title: Text(
          nativeName.isNotEmpty ? nativeName : name,
          style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: nativeName.isNotEmpty
            ? Text(name,
                style: const TextStyle(
                    color: Color(0xFF6B7280), fontSize: 12))
            : null,
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Color(0xFF00D4AA))
            : const Icon(Icons.chevron_right, color: Color(0xFF374151)),
      ),
    );
  }
}
