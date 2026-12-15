import 'package:flutter_test/flutter_test.dart';
import 'package:resepku_uas/main.dart';

void main() {
  testWidgets('ResepKu app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ResepKuApp());

    expect(find.byType(ResepKuApp), findsOneWidget);
  });
}
