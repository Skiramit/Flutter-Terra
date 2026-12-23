import 'fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terra/main.dart';

import 'package:terra/theme.dart';

void main() {
  testWidgets('Переход из поиска и возврат для всех семи стран', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      Terra(ThemeSettings(await SharedPreferences.getInstance()), Fixture()),
    );
    await tester.pumpAndSettle();
    for (final c in countries) {
      await tester.enterText(find.byType(TextField), c.name);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      expect(find.text(c.capital), findsOneWidget);
      expect(find.text(c.population), findsOneWidget);
      await tester.scrollUntilVisible(find.text(c.timezones), 200);
      expect(find.text(c.timezones), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text ??
            tester
                .widget<EditableText>(find.byType(EditableText))
                .controller
                .text,
        c.name,
      );
      expect(find.byType(ListTile), findsOneWidget);
    }
  });
}
