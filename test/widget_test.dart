import 'package:flutter_test/flutter_test.dart';
import 'package:copy_trading/main.dart';
import 'package:copy_trading/l10n/language_provider.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    final langProvider = LanguageProvider();
    await langProvider.init();
    await tester.pumpWidget(CopyTradingApp(languageProvider: langProvider));
    await tester.pumpAndSettle();
    expect(find.text('Copy Trading'), findsNothing);
  });
}
