import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terra/countries_bloc.dart';

void main() {
  test(
    'HTTP: ошибка, повторная загрузка, пустой список и неверный JSON',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
      final bloc = CountriesBloc(ApiRepository(dio));
      addTearDown(() async {
        await bloc.close();
        dio.close();
        await server.close(force: true);
      });
      var calls = 0;
      server.listen((request) async {
        expect(request.uri.path, '/countries');
        final r = request.response;
        r.headers.contentType = ContentType.json;
        switch (calls++) {
          case 0:
            r.statusCode = 503;
            r.write('[]');
          case 1:
            r.write(File('assets/countries.json').readAsStringSync());
          case 2:
            r.write('[]');
          default:
            r.write('[{}]');
        }
        await r.close();
      });
      for (final expected in [
        isA<Failed>(),
        isA<Loaded>().having((v) => v.items.last.name, 'name', 'Япония'),
        isA<Loaded>().having((v) => v.items, 'items', isEmpty),
        isA<Failed>(),
      ]) {
        final done = bloc.stream.firstWhere((s) => s is! Loading);
        bloc.add(LoadCountries());
        expect(await done, expected);
      }
      expect(calls, 4);
    },
  );
}
