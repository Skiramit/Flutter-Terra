import 'package:flutter_test/flutter_test.dart';
import 'package:terra/main.dart' as app;

void main() {
  testWidgets('На первом экране отображается приветствие', (tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('Привет, Terra!'), findsOneWidget);
  });
}
