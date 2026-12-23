import 'fixture.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:terra/main.dart';
import 'package:terra/theme.dart';

void main() {
  testWidgets('Системная тема, ручной выбор и возврат к системе', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();
    final settings = ThemeSettings(store);
    final platform = tester.binding.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.dark;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(Terra(settings, Fixture()));
    await tester.pumpAndSettle();
    expect(settings.value, ThemeMode.system);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Япон');
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(ThemeSettings(store).value, ThemeMode.light);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    expect(find.text('Япония'), findsOneWidget);
    expect(find.text('Канада'), findsNothing);
    await tester.tap(find.byTooltip('Настройки темы'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Как в системе'));
    await tester.pumpAndSettle();
    expect(ThemeSettings(store).value, ThemeMode.system);
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    platform.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
