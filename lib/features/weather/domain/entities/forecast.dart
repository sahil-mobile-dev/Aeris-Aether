import 'package:equatable/equatable.dart';
import 'weather.dart';

class Forecast extends Equatable {
  final String cityName;
  final List<Weather> list;

  const Forecast({required this.cityName, required this.list});

  @override
  List<Object?> get props => [cityName, list];
}
