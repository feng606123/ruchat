import 'package:flutter_test/flutter_test.dart';
import 'package:ruchat/main.dart';

void main() {
  testWidgets('App launches smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RuChatApp());
    expect(find.text('РуЧат'), findsOneWidget);
  });
}
