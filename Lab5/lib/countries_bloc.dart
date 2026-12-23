import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'country.dart';

abstract interface class CountriesRepository {
  Future<List<Country>> fetch();
  Future<Country> byCode(String code);
}

class ApiRepository implements CountriesRepository {
  ApiRepository(this.dio);
  final Dio dio;

  @override
  Future<Country> byCode(String code) async {
    if (!RegExp(r'^[A-Z]{3}$').hasMatch(code)) throw FormatException(code);
    final response = await dio.get<Map<String, dynamic>>('/alpha/$code');
    final json = response.data;
    if (json == null || json['alpha3Code'] != code) {
      throw const FormatException('Код страны не совпадает');
    }
    return Country.fromJson(json);
  }

  @override
  Future<List<Country>> fetch() async {
    final response = await dio.get<List<dynamic>>('/countries');
    final rows = response.data;
    if (rows == null) throw const FormatException();
    return parseCountries(rows);
  }
}

List<Country> parseCountries(List rows) {
  final items = rows.map((row) => Country.fromJson(row)).toList();
  items.sort(
    (a, b) => a.name
        .toLowerCase()
        .replaceAll('ё', 'е')
        .compareTo(b.name.toLowerCase().replaceAll('ё', 'е')),
  );
  return items;
}

Future<List<Country>> bundledCountries() async {
  final data = await rootBundle.loadString('assets/countries.json');
  return parseCountries(jsonDecode(data) as List);
}

class LoadCountries {}

sealed class CountriesState extends Equatable {
  const CountriesState();
  @override
  List<Object> get props => [];
}

class Loading extends CountriesState {}

class Loaded extends CountriesState {
  const Loaded(this.items, {this.offline = false});
  final bool offline;
  final List<Country> items;
  @override
  List<Object> get props => [items, offline];
}

class Failed extends CountriesState {
  const Failed(this.message);
  final String message;
  @override
  List<Object> get props => [message];
}

class CountriesBloc extends Bloc<LoadCountries, CountriesState> {
  CountriesBloc(
    CountriesRepository repository, {
    Future<List<Country>> Function()? fallback,
  }) : super(Loading()) {
    on<LoadCountries>((event, emit) async {
      emit(Loading());
      try {
        final items = await repository.fetch();
        emit(Loaded(items));
      } catch (error) {
        if (fallback != null) {
          try {
            emit(Loaded(await fallback(), offline: true));
            return;
          } catch (_) {
            emit(const Failed('Не удалось прочитать резервный список'));
            return;
          }
        }
        emit(
          Failed(
            error is DioException
                ? 'Нет связи с API'
                : 'Некорректный ответ сервера',
          ),
        );
      }
    });
  }
}
