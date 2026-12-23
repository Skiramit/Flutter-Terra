import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'country.dart';
import 'details.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = ThemeSettings(await SharedPreferences.getInstance());
  runApp(Terra(settings));
}

class Terra extends StatelessWidget {
  const Terra(this.settings, {super.key});
  final ThemeSettings settings;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: settings,
    builder: (_, mode, child) => MaterialApp(
      title: 'Terra',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: terraTheme(Brightness.light),
      darkTheme: terraTheme(Brightness.dark),
      themeMode: mode,
      home: child,
    ),
    child: Atlas(settings),
  );
}

class Atlas extends StatefulWidget {
  const Atlas(this.settings, {super.key});
  final ThemeSettings settings;
  @override
  State<Atlas> createState() => _AtlasState();
}

class _AtlasState extends State<Atlas> {
  String region = 'Все';
  String query = '';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final results = countries
        .where(
          (c) =>
              (region == 'Все' || c.region == region) &&
              c.name.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                Icon(Icons.public, color: colors.primary, size: 34),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Terra',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 28),
                  ),
                ),
                ThemeButton(widget.settings),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Атлас стран',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (s) => setState(() => query = s.trim().toLowerCase()),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: colors.primary),
                hintText: 'Поиск страны',
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final name in [
                    'Все',
                    'Азия',
                    'Европа',
                    'Африка',
                    'Америка',
                    'Океания',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: region == name,
                        selectedColor: colors.primary,
                        backgroundColor: colors.surface,
                        shape: const StadiumBorder(),
                        showCheckmark: false,
                        label: Text(
                          name,
                          style: TextStyle(
                            color: region == name
                                ? colors.onPrimary
                                : colors.onSurface,
                          ),
                        ),
                        onSelected: (_) => setState(() => region = name),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (results.isEmpty) const Text('Страны не найдены'),
            for (final c in results)
              Card(
                color: colors.surface,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    FocusScope.of(context).unfocus();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CountryDetails(c, widget.settings),
                      ),
                    );
                  },
                  leading: Text(c.flag, style: const TextStyle(fontSize: 32)),
                  title: Text(
                    c.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(c.capital),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
