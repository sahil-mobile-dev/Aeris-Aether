import '../../domain/entities/forecast.dart';
import 'weather_model.dart';

class ForecastModel extends Forecast {
  const ForecastModel({required super.cityName, required super.list});

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final cityName = json['city']['name'];
    final coord = json['city']['coord'];

    return ForecastModel(
      cityName: cityName,
      list: (json['list'] as List).map((i) {
        final itemMap = Map<String, dynamic>.from(i);
        itemMap['name'] = cityName;
        itemMap['coord'] = coord;
        return WeatherModel.fromJson(itemMap);
      }).toList(),
    );
  }
}
