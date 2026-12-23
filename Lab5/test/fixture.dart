import 'dart:convert';
import 'dart:io';

import 'package:terra/countries_bloc.dart';
import 'package:terra/country.dart';

final allCountries = (jsonDecode(
  File('assets/countries.json').readAsStringSync(),
) as List).map((e) => Country.fromJson(e)).toList();

final countries = allCountries
    .where(
      (c) => const [
        'JPN',
        'AUS',
        'BRA',
        'EGY',
        'ITA',
        'CAN',
        'FRA',
      ].contains(c.code),
    )
    .toList();

class Fixture implements CountriesRepository {
  @override
  Future<Country> byCode(String code) async =>
      countries.singleWhere((c) => c.code == code);
  @override
  Future<List<Country>> fetch() async => countries;
}
