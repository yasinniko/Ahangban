import 'package:app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Phase 1 foundation shell renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MuseSyncApp()));
    expect(find.text('MuseSync Phase 1 Foundation'), findsOneWidget);
  });
}
