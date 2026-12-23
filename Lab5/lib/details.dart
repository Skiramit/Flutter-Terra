import 'package:flutter_bloc/flutter_bloc.dart';

import 'details_bloc.dart';

import 'package:material_ui/material_ui.dart';

import 'country.dart';
import 'theme.dart';

class CountryDetails extends StatelessWidget {
  const CountryDetails(this.preview, this.settings, {super.key});
  final Country preview;
  final ThemeSettings settings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final state = context.watch<DetailsBloc>().state;
    final country = state is DetailsReady ? state.country : preview;
    void reload() => context.read<DetailsBloc>().add(LoadDetails());
    final facts = [
      (Icons.account_balance_outlined, 'Столица', country.capital),
      (Icons.groups_outlined, 'Население', country.population),
      (Icons.crop_free, 'Площадь', country.area),
      (Icons.translate, 'Языки', country.language),
      (Icons.payments_outlined, 'Валюта', country.currency),
      (Icons.schedule, 'Часовые пояса', country.timezones),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        title: const Text('Страна'),
        actions: [
          IconButton(
            tooltip: "Обновить данные",
            onPressed: state is DetailsLoading ? null : reload,
            icon: const Icon(Icons.refresh),
          ),
          ThemeButton(settings),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            if (state is DetailsLoading) const LinearProgressIndicator(),
            if (state is DetailsFailed)
              Card(
                child: ListTile(
                  title: Text(state.message),
                  subtitle: const Text("Показаны данные из списка"),
                  trailing: TextButton(
                    onPressed: reload,
                    child: const Text("Повторить"),
                  ),
                ),
              ),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? const [Color(0xff143577), Color(0xff08596c)]
                      : const [Color(0xffceeedf), Color(0xffa7e4d7)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -52,
                    top: -36,
                    child: Icon(
                      Icons.language,
                      size: 245,
                      color: (dark ? Colors.white : colors.primary).withValues(
                        alpha: 0.11,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          country.flag,
                          style: const TextStyle(fontSize: 60, height: 1.15),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          country.name,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${country.region}  ·  ${country.code}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final (icon, label, value) in facts)
              Card(
                color: colors.surface,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: colors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Text(
              state is DetailsReady
                  ? 'countries.dev/alpha/${country.code}'
                  : state is DetailsLoading
                  ? 'Загрузка сведений…'
                  : 'Источник — список стран',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
