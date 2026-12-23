import 'package:flutter_test/flutter_test.dart';
import 'package:terra/countries_bloc.dart';
import 'package:terra/country.dart';

class Unavailable implements CountriesRepository {
  @override
  Future<Country> byCode(String code) async => throw const FormatException();
  @override
  Future<List<Country>> fetch() async => throw const FormatException();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Резервная копия: 250 кодов и карточка JPN', () async {
    final bloc = CountriesBloc(Unavailable(), fallback: bundledCountries);
    addTearDown(bloc.close);
    final done = bloc.stream.firstWhere((s) => s is! Loading);
    bloc.add(LoadCountries());
    final result = await done as Loaded;
    expect(result.offline, isTrue);
    expect(result.items.length, 250);
    expect(result.items.map((c) => c.code).toSet().length, 250);
    final japan = result.items.singleWhere((c) => c.code == 'JPN');
    expect(japan.name, 'Япония');
    expect(japan.capital, 'Токио');
  });
}
