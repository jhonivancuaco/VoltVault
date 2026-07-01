import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volt_vault/app.dart';

void main() {
  testWidgets('VoltVault starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoltVaultApp()));

    expect(find.text('VoltVault'), findsOneWidget);
  });
}
