import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSettings extends ValueNotifier<ThemeMode> {
  ThemeSettings(this.store)
    : super(switch (store.getString(key)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      });

  static const key = 'terra.theme';
  final SharedPreferences store;

  Future<void> select(ThemeMode mode) async {
    value = mode;
    if (!await store.setString(key, mode.name)) {
      throw StateError('Не удалось сохранить тему');
    }
  }
}

ThemeData terraTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final accent = dark ? const Color(0xff16efea) : const Color(0xff007849);
  final card = dark ? const Color(0xff15264d) : Colors.white;
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness)
      .copyWith(
        primary: accent,
        onPrimary: dark ? const Color(0xff03102a) : Colors.white,
        surface: card,
        onSurface: dark ? Colors.white : const Color(0xff112820),
        onSurfaceVariant: dark
            ? const Color(0xffc1cde3)
            : const Color(0xff50655e),
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xff05112d)
        : const Color(0xffeff6f3),
    useMaterial3: true,
  );
}

class ThemeButton extends StatelessWidget {
  const ThemeButton(this.settings, {super.key});
  final ThemeSettings settings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: dark ? 'Включить светлую тему' : 'Включить тёмную тему',
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            color: colors.primary,
          ),
          onPressed: () =>
              applyTheme(context, dark ? ThemeMode.light : ThemeMode.dark),
        ),
        PopupMenuButton<ThemeMode>(
          tooltip: 'Настройки темы',
          initialValue: settings.value,
          onSelected: (mode) => applyTheme(context, mode),
          itemBuilder: (_) => const [
            PopupMenuItem(
              value: ThemeMode.system,
              child: Text('Как в системе'),
            ),
            PopupMenuItem(value: ThemeMode.light, child: Text('Светлая')),
            PopupMenuItem(value: ThemeMode.dark, child: Text('Тёмная')),
          ],
        ),
      ],
    );
  }

  Future<void> applyTheme(BuildContext context, ThemeMode mode) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await settings.select(mode);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Тема изменена, но сохранить выбор не удалось'),
          ),
        );
      }
    }
  }
}
