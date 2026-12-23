import 'ru.dart';

class Country {
  const Country(
    this.code,
    this.flag,
    this.name,
    this.capital,
    this.region,
    this.population,
    this.area,
    this.language,
    this.currency,
    this.timezones,
  );
  final String code,
      flag,
      name,
      capital,
      region,
      population,
      area,
      language,
      currency,
      timezones;
  factory Country.fromJson(Map<String, dynamic> json) {
    String field(String key) {
      final v = json[key];
      if (v is! String || v.trim().isEmpty) throw FormatException(key);
      return v;
    }

    final id = field('alpha2Code');
    final code = field('alpha3Code');
    final name = field('name');
    final region =
        const {
          'Africa': 'Африка',
          'Europe': 'Европа',
          'Asia': 'Азия',
          'Americas': 'Америка',
          'Oceania': 'Океания',
          'Antarctic Ocean': 'Антарктика',
          'Antarctic': 'Антарктика',
          'Polar': 'Антарктика',
        }[json['region']] ??
        'Прочее';
    String join(Iterable values) {
      final text = values
          .whereType<String>()
          .where((s) => s.isNotEmpty)
          .toSet()
          .join(', ');
      return text.isEmpty ? 'Нет данных' : text;
    }

    String number(dynamic value, String unit) {
      if (value is! num) return 'Нет данных';
      final text = value
          .toString()
          .replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+(?!\d))'), (_) => ' ')
          .replaceAll('.', ',');
      return text + unit;
    }

    final langs = join(
      (json['languages'] as List? ?? []).map(
        (l) => languages[l['iso639_1'] ?? l['iso639_2']] ?? l['name'],
      ),
    );
    final money = join(
      (json['currencies'] as List? ?? []).map(
        (m) => currencies[m['code']] ?? m['name'],
      ),
    );
    return Country(
      code,
      json['flag'] ?? id,
      countryNames[id] ?? name,
      capitals[id] ?? json['capital'] ?? 'Нет данных',
      region,
      number(json['population'], ''),
      number(json['area'], ' км²'),
      langs,
      money,
      join(json['timezones'] ?? []),
    );
  }
}
