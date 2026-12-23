import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terra/countries_bloc.dart';
import 'package:terra/details_bloc.dart';

void main() {
  test('Запрос по ID, ошибка, чужой код и повторная загрузка', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    final bloc = DetailsBloc(ApiRepository(dio), 'JPN');
    addTearDown(() async {
      await bloc.close();
      dio.close();
      await server.close(force: true);
    });
    final data =
        jsonDecode(File('assets/countries.json').readAsStringSync()) as List;
    final paths = <String>[];
    server.listen((request) async {
      paths.add(request.uri.path);
      final response = request.response;
      response.headers.contentType = ContentType.json;
      if (paths.length == 1) {
        response.statusCode = 404;
        response.write('{}');
      } else {
        final id = paths.length == 2 ? 'ITA' : 'JPN';
        final row = data.singleWhere((r) => r['alpha3Code'] == id);
        response.write(jsonEncode({...row, 'population': 12345}));
      }
      await response.close();
    });
    for (var i = 1; i <= 3; i++) {
      final done = bloc.stream.firstWhere((s) => s is! DetailsLoading);
      bloc.add(LoadDetails());
      final state = await done;
      if (i < 3) {
        expect(state, isA<DetailsFailed>());
      } else {
        expect((state as DetailsReady).country.population, '12 345');
      }
    }
    expect(paths, List.filled(3, '/alpha/JPN'));
  });
}
