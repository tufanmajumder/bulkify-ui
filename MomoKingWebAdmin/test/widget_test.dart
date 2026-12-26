import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:momoking_admin_app/main.dart';

void main() {
  testWidgets('MomoKing App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MomoKingApp()));
    expect(find.text('Vegetables'), findsOneWidget);
  });
}
