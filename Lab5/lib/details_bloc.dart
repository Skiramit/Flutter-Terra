import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'country.dart';
import 'countries_bloc.dart';

class LoadDetails {}

sealed class DetailsState {}

class DetailsLoading extends DetailsState {}

class DetailsReady extends DetailsState {
  DetailsReady(this.country);
  final Country country;
}

class DetailsFailed extends DetailsState {
  DetailsFailed(this.message);
  final String message;
}

class DetailsBloc extends Bloc<LoadDetails, DetailsState> {
  DetailsBloc(CountriesRepository repository, String code)
    : super(DetailsLoading()) {
    on<LoadDetails>((event, emit) async {
      emit(DetailsLoading());
      try {
        final country = await repository.byCode(code);
        emit(DetailsReady(country));
      } on DioException catch (e) {
        emit(
          DetailsFailed(
            e.response?.statusCode == 404
                ? 'Страна не найдена'
                : 'Не удалось обновить данные',
          ),
        );
      } catch (_) {
        emit(DetailsFailed('Ошибка в данных страны'));
      }
    });
  }
}
