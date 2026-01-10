import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../theme/weather_theme.dart';
import '../error/error_types.dart';

class ErrorView extends StatelessWidget {
  final ErrorType type;
  final VoidCallback onRetry;
  final String? technicalDetails;

  const ErrorView({
    super.key,
    required this.type,
    required this.onRetry,
    this.technicalDetails,
  });

  @override
  Widget build(BuildContext context) {
    final color = WeatherTheme.getPrimaryColor('default');
    final config = _getErrorConfig();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Matching soft off-white
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                    maxWidth: 600, // Limit width for better web readability
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(10000),
                          child: Image.asset(
                            config.imagePath,
                            height: constraints.maxHeight * 0.25,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              config.fallbackIcon,
                              size: 100,
                              color: color.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          config.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1A1C1E),
                              ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          config.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 48),
                        // Actions
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 400),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: onRetry,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: color,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    'Try Again',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              if (type == ErrorType.permission) ...[
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: () => openAppSettings(),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: color,
                                      side: BorderSide(
                                        color: color.withValues(alpha: 0.3),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 18,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Text(
                                      'Open Settings',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  _ErrorConfig _getErrorConfig() {
    switch (type) {
      case ErrorType.network:
        return _ErrorConfig(
          title: 'No connection',
          message:
              'It seems you\'re offline. Check your internet connection to get the latest weather updates.',
          imagePath: 'assets/images/no_internet_illustration.png',
          fallbackIcon: Icons.wifi_off_rounded,
        );
      case ErrorType.permission:
        return _ErrorConfig(
          title: 'Location Access',
          message:
              'We need your location to show you local weather. Please enable it in your settings.',
          imagePath: 'assets/images/location_permission_illustration.png',
          fallbackIcon: Icons.location_on_rounded,
        );
      case ErrorType.location:
        return _ErrorConfig(
          title: 'Location Error',
          message:
              'We couldn\'t determine your precise location. Make sure your GPS is turned on.',
          imagePath:
              'assets/images/location_permission_illustration.png', // Reuse for now
          fallbackIcon: Icons.my_location_rounded,
        );
      case ErrorType.server:
      case ErrorType.unknown:
        return _ErrorConfig(
          title: 'Something went wrong',
          message:
              'We encountered an unexpected error. Don\'t worry, we\'re on it. Please try again.',
          imagePath:
              'assets/images/no_internet_illustration.png', // Placeholder
          fallbackIcon: Icons.error_outline_rounded,
        );
    }
  }
}

class _ErrorConfig {
  final String title;
  final String message;
  final String imagePath;
  final IconData fallbackIcon;

  _ErrorConfig({
    required this.title,
    required this.message,
    required this.imagePath,
    required this.fallbackIcon,
  });
}
