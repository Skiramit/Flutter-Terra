import 'details_bloc.dart';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'countries_bloc.dart';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'details.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = ThemeSettings(await SharedPreferences.getInstance());
  const url = 'https://countries.dev';
  final dio = Dio(
    BaseOptions(
      baseUrl: url,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  runApp(Terra(settings, ApiRepository(dio)));
}

class Terra extends StatelessWidget {
  const Terra(this.settings, this.repository, {super.key});
  final CountriesRepository repository;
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
    child: BlocProvider(
      create: (_) =>
          CountriesBloc(repository, fallback: bundledCountries)
            ..add(LoadCountries()),
      child: Atlas(settings, repository),
    ),
  );
}

class Atlas extends StatefulWidget {
  const Atlas(this.settings, this.repository, {super.key});
  final CountriesRepository repository;
  final ThemeSettings settings;
  @override
  State<Atlas> createState() => _AtlasState();
}

class _AtlasState extends State<Atlas> {
  String region = 'Все';
  String query = '';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final state = context.watch<CountriesBloc>().state;
    if (state is! Loaded) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state is Failed) ...[
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 56,
                    color: colors.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () =>
                        context.read<CountriesBloc>().add(LoadCountries()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Повторить'),
                  ),
                ] else ...[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Загружаем страны…'),
                ],
              ],
            ),
          ),
        ),
      );
    }
    final countries = state.items;
    final results = countries
        .where(
          (c) =>
              (region == 'Все' || c.region == region) &&
              (c.name
                      .toLowerCase()
                      .replaceAll("ё", "е")
                      .contains(query.replaceAll("ё", "е")) ||
                  c.code.toLowerCase() == query),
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Атлас стран',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'Обновить список',
                  icon: const Icon(Icons.refresh),
                  onPressed: () =>
                      context.read<CountriesBloc>().add(LoadCountries()),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: search,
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
                    'Антарктика',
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
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${state.offline ? "Резервная копия" : "countries.dev"}  ·  ${results.length} из ${countries.length}',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
            if (countries.isEmpty)
              const Text('Список стран пуст')
            else if (results.isEmpty)
              const Text('Страны не найдены'),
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
                        builder: (_) => BlocProvider(
                          create: (_) =>
                              DetailsBloc(widget.repository, c.code)
                                ..add(LoadDetails()),
                          child: CountryDetails(c, widget.settings),
                        ),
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
