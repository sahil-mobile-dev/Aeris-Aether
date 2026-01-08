import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:talker_flutter/talker_flutter.dart';
import '../../../../core/theme/weather_theme.dart';
import '../../../../core/utils/logger.dart';
import '../bloc/weather_bloc.dart';
import '../widgets/glass_container.dart';
import '../widgets/hourly_forecast_item.dart';
import '../widgets/weather_detail_tile.dart';
import '../widgets/fade_in_slide.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: BlocBuilder<WeatherBloc, WeatherState>(
          builder: (context, state) {
            if (state is WeatherLoaded) {
              return FadeInSlide(
                duration: const Duration(milliseconds: 500),
                child: Text(
                  state.weather.cityName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              );
            }
            return const Text('Aeris Aether');
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => TalkerScreen(talker: talker),
                ),
              );
            },
            icon: const Icon(Icons.bug_report_outlined, color: Colors.white70),
          ),
        ],
      ),
      body: BlocBuilder<WeatherBloc, WeatherState>(
        builder: (context, state) {
          if (state is WeatherInitial) {
            context.read<WeatherBloc>().add(WeatherRequestedByLocation());
            return _buildLoading();
          }
          if (state is WeatherLoading) {
            return _buildLoading();
          }
          if (state is WeatherLoaded) {
            return _buildWeatherContent(context, state);
          }
          if (state is WeatherError) {
            return _buildError(context, state.message);
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(child: SpinKitPulse(color: Colors.white54, size: 80.0));
  }

  Widget _buildError(BuildContext context, String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () =>
                  context.read<WeatherBloc>().add(WeatherRequestedByLocation()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white10,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherContent(BuildContext context, WeatherLoaded state) {
    final weather = state.weather;
    final forecast = state.forecast;
    final currentCondition = weather.mainCondition;
    final gradients = WeatherTheme.getGradient(currentCondition);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradients,
        ),
      ),
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<WeatherBloc>().add(WeatherRequestedByLocation());
          },
          color: Colors.white,
          backgroundColor: Colors.white10,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date and Search
                FadeInSlide(
                  delay: const Duration(milliseconds: 100),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, d MMMM').format(DateTime.now()),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            'Today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      GlassContainer(
                        padding: const EdgeInsets.all(10),
                        borderRadius: BorderRadius.circular(15),
                        child: const Icon(Icons.search, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Main Card
                FadeInSlide(
                  delay: const Duration(milliseconds: 300),
                  child: Center(
                    child: Column(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.8, end: 1.0),
                          duration: const Duration(seconds: 2),
                          curve: Curves.elasticOut,
                          builder: (context, value, child) {
                            return Transform.scale(scale: value, child: child);
                          },
                          child: Image.network(
                            'https://openweathermap.org/img/wn/${weather.iconCode}@4x.png',
                            width: 150,
                            height: 150,
                          ),
                        ),
                        Text(
                          '${weather.temperature.round()}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 86,
                            fontWeight: FontWeight.w200,
                          ),
                        ),
                        Text(
                          weather.description.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // Metrics Grid
                FadeInSlide(
                  delay: const Duration(milliseconds: 500),
                  child: GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      WeatherDetailTile(
                        icon: Icons.water_drop_outlined,
                        label: 'Humidity',
                        value: '${weather.humidity}',
                        unit: '%',
                      ),
                      WeatherDetailTile(
                        icon: Icons.air,
                        label: 'Wind Speed',
                        value: '${weather.windSpeed}',
                        unit: 'km/h',
                      ),
                      WeatherDetailTile(
                        icon: Icons.compress,
                        label: 'Pressure',
                        value: '${weather.pressure}',
                        unit: 'hPa',
                      ),
                      WeatherDetailTile(
                        icon: Icons.thermostat_outlined,
                        label: 'Feels Like',
                        value: '${weather.feelsLike.round()}',
                        unit: '°',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Hourly Forecast
                const FadeInSlide(
                  delay: Duration(milliseconds: 700),
                  child: Text(
                    'Hourly Forecast',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeInSlide(
                  delay: const Duration(milliseconds: 800),
                  child: SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: forecast.list.length > 24
                          ? 24
                          : forecast.list.length,
                      itemBuilder: (context, index) {
                        return HourlyForecastItem(
                          weather: forecast.list[index],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Weekly Forecast
                const FadeInSlide(
                  delay: Duration(milliseconds: 900),
                  child: Text(
                    'Upcoming Days',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  itemBuilder: (context, index) {
                    // Filter for 12:00 PM each day (approx)
                    final dayWeather = forecast.list[index * 8];
                    return FadeInSlide(
                      delay: Duration(milliseconds: 1000 + (index * 100)),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassContainer(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width: 80,
                                child: Text(
                                  DateFormat(
                                    'EEEE',
                                  ).format(dayWeather.dateTime),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Image.network(
                                'https://openweathermap.org/img/wn/${dayWeather.iconCode}.png',
                                width: 40,
                                height: 40,
                              ),
                              Text(
                                '${dayWeather.tempMax.round()}° / ${dayWeather.tempMin.round()}°',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
