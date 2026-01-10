import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:latlong2/latlong.dart';
import 'package:weather_icons/weather_icons.dart';
import '../../../../core/theme/weather_theme.dart';
import 'location_picker_page.dart';
import '../bloc/weather_bloc.dart';
import '../widgets/weather_card.dart';
import '../widgets/hourly_forecast_item.dart';
import '../widgets/weather_detail_tile.dart';
import 'permission_page.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/error/error_types.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherBloc, WeatherState>(
      builder: (context, state) {
        final condition = state is WeatherLoaded
            ? state.weather.mainCondition
            : 'default';
        final gradients = WeatherTheme.getGradient(condition);

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  gradients[0].withValues(alpha: 0.5),
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: SafeArea(
              child: state is WeatherInitial
                  ? _buildInitial(context)
                  : state is WeatherLoading
                  ? _buildLoading()
                  : state is WeatherLoaded
                  ? _buildWeatherContent(context, state)
                  : state is WeatherError
                  ? _buildError(context, state)
                  : const SizedBox(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInitial(BuildContext context) {
    context.read<WeatherBloc>().add(WeatherRequestedByLocation());
    return _buildLoading();
  }

  Widget _buildLoading() {
    return const Center(
      child: SpinKitPulse(color: Color(0xFFA084E8), size: 80.0),
    );
  }

  Widget _buildError(BuildContext context, WeatherError state) {
    if (state.errorType == ErrorType.permission) {
      return PermissionPage(
        onGranted: () =>
            context.read<WeatherBloc>().add(WeatherRequestedByLocation()),
        onLocationSelected: (result) {
          context.read<WeatherBloc>().add(
            WeatherRequestedByCoords(
              lat: result.latitude,
              lon: result.longitude,
            ),
          );
        },
      );
    }

    return ErrorView(
      type: state.errorType,
      technicalDetails: state.message,
      onRetry: () =>
          context.read<WeatherBloc>().add(WeatherRequestedByLocation()),
    );
  }

  Widget _buildWeatherContent(BuildContext context, WeatherLoaded state) {
    final weather = state.weather;
    final forecast = state.forecast;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<WeatherBloc>().add(WeatherRequestedByLocation());
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 1024;
          final isTablet =
              constraints.maxWidth > 600 && constraints.maxWidth <= 1024;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 60 : (isTablet ? 40 : 20),
              vertical: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, weather.cityName),
                    const SizedBox(height: 32),
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              children: [
                                _buildHeroSection(context, weather),
                                const SizedBox(height: 32),
                                _buildHourlyForecast(forecast),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildMetricsGrid(context, weather),
                                const SizedBox(height: 32),
                                _buildWeeklyForecast(forecast),
                              ],
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _buildHeroSection(context, weather),
                          const SizedBox(height: 32),
                          _buildMetricsGrid(context, weather),
                          const SizedBox(height: 32),
                          _buildHourlyForecast(forecast),
                          const SizedBox(height: 32),
                          _buildWeeklyForecast(forecast),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String cityName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, d MMMM').format(DateTime.now()),
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              Text(
                cityName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1C1E),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LocationPickerPage(),
              ),
            );
            if (result != null && context.mounted) {
              LatLng? location;
              String? city;

              if (result is Map) {
                location = result['location'] as LatLng?;
                city = result['city'] as String?;
              } else if (result is LatLng) {
                location = result;
              }

              if (location != null) {
                context.read<WeatherBloc>().add(
                  WeatherRequestedByCoords(
                    lat: location.latitude,
                    lon: location.longitude,
                    cityName: city,
                  ),
                );
              }
            }
          },
          icon: const Icon(Icons.search, size: 24),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.9),
            padding: const EdgeInsets.all(10),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context, dynamic weather) {
    return WeatherCard(
      color: Colors.white.withValues(alpha: 0.8),
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${weather.temperature.round()}°',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1C1E),
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  weather.description.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Feels like ${weather.feelsLike.round()}°',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _getHeroIcon(weather.iconCode, size: 100),
        ],
      ),
    );
  }

  Widget _getHeroIcon(String iconCode, {double size = 100}) {
    IconData iconData;
    if (iconCode.startsWith('01')) {
      iconData = WeatherIcons.day_sunny;
    } else if (iconCode.startsWith('02')) {
      iconData = WeatherIcons.day_cloudy;
    } else if (iconCode.startsWith('03') || iconCode.startsWith('04')) {
      iconData = WeatherIcons.cloudy;
    } else if (iconCode.startsWith('09') || iconCode.startsWith('10')) {
      iconData = WeatherIcons.rain;
    } else if (iconCode.startsWith('11')) {
      iconData = WeatherIcons.thunderstorm;
    } else if (iconCode.startsWith('13')) {
      iconData = WeatherIcons.snow;
    } else {
      iconData = WeatherIcons.day_fog;
    }

    return BoxedIcon(iconData, size: size, color: const Color(0xFF1A1C1E));
  }

  Widget _buildMetricsGrid(BuildContext context, dynamic weather) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        WeatherDetailTile(
          icon: WeatherIcons.humidity,
          label: 'Humidity',
          value: '${weather.humidity}',
          unit: '%',
        ),
        WeatherDetailTile(
          icon: WeatherIcons.strong_wind,
          label: 'Wind',
          value: '${weather.windSpeed}',
          unit: 'km/h',
        ),
        WeatherDetailTile(
          icon: WeatherIcons.barometer,
          label: 'Pressure',
          value: '${weather.pressure}',
          unit: 'hPa',
        ),
        WeatherDetailTile(
          icon: WeatherIcons.thermometer,
          label: 'Visibility',
          value: '${((weather.visibility ?? 10000) / 1000).toStringAsFixed(1)}',
          unit: 'km',
        ),
      ],
    );
  }

  Widget _buildHourlyForecast(dynamic forecast) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Hourly Forecast',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1C1E),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Today',
                style: TextStyle(color: Color(0xFFA084E8)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: forecast.list.length > 24 ? 24 : forecast.list.length,
            itemBuilder: (context, index) {
              return HourlyForecastItem(weather: forecast.list[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyForecast(dynamic forecast) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '05-Day Forecast',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1C1E),
          ),
        ),
        const SizedBox(height: 16),
        WeatherCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (context, index) =>
                Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (context, index) {
              final dayWeather = forecast.list[index * 8];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        DateFormat('EEEE').format(dayWeather.dateTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1C1E),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Center(
                        child: _getHeroIcon(dayWeather.iconCode, size: 24),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${dayWeather.tempMax.round()}° / ${dayWeather.tempMin.round()}°',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1C1E),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
