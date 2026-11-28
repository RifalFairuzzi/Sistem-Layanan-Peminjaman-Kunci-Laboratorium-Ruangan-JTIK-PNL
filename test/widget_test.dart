import 'package:flutter_test/flutter_test.dart';
import 'package:rivalskripsi/main.dart';

void main() {
  testWidgets('PnlKeySystemApp smoke test loads WelcomeScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const PnlKeySystemApp());
    await tester.pumpAndSettle();

    expect(find.text('✨ SELAMAT DATANG'), findsOneWidget);
  });
}
