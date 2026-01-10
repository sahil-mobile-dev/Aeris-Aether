# Aeris-Aether 🌤️

Aeris-Aether is a premium, high-performance weather application built with Flutter, following **Clean Architecture** and **SOLID** principles. It delivers a serene and adaptive user experience with dynamic themes that evolve based on current weather conditions.

## ✨ Features

- **Real-time Weather**: Get accurate current weather details powered by OpenWeatherMap and Open-Meteo.
- **Adaptive UI**: High-end "Material You" inspired design with dynamic pastel gradients that change with the weather (Sunny, Cloudy, Rainy, Snowy, etc.).
- **Smart Location**: Automatic geolocation detection with a graceful permission handling flow.
- **Interactive Map**: Built-in Mapbox integration for picking locations visually.
- **Hourly & Weekly Forecasts**: Detailed breakdown of the day and a 7-day outlook.
- **Robust Error Handling**: Technical errors are caught and presented as user-friendly states (No Internet, Permission Denied, etc.) with custom 3D illustrations.
- **Advanced Logging**: Integrated with `Talker` for real-time BLoC, Dio, and UI log monitoring.
- **Global Analytics**: Integrated with `Mixpanel` and `Firebase Crashlytics` for performance and usage tracking.
- **Home Screen Widgets**: Quick access to weather updates directly from your home screen (Android).
- **Usage Tracking**: Smart limits and tracking to ensure efficient API usage.

## 🏗️ Architecture

The project follows a strict **Clean Architecture** pattern to ensure maintainability, scalability, and testability:

- **Data Layer**: Responsible for data fetching from remote (Dio) and local (Geolocator) sources. Includes Models and Mappers.
- **Domain Layer**: The heart of the app. Contains Entities, Use Cases, and Repository interfaces.
- **Presentation Layer**: BLoC for state management, highly modular Widgets, and responsive Pages.

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (Latest Stable)
- Dart SDK
- Android Studio / VS Code

### Environment Setup

Create a `.env` file in `assets/` and add your keys:

```env
OPENWEATHER_API_KEY=your_key_here
MAPBOX_ACCESS_TOKEN=your_token_here
MIXPANEL_TOKEN=your_token_here
```

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/Aeris-Aether.git
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Generate Launcher Icons:
   ```bash
   dart run flutter_launcher_icons
   ```
4. Run the app:
   ```bash
   flutter run
   ```

## 🛠️ Tech Stack

- **State Management**: [flutter_bloc](https://pub.dev/packages/flutter_bloc)
- **Networking**: [dio](https://pub.dev/packages/dio)
- **Dependency Injection**: [get_it](https://pub.dev/packages/get_it)
- **Functional Programming**: [fpdart](https://pub.dev/packages/fpdart)
- **Logging**: [talker](https://pub.dev/packages/talker)
- **Maps**: [flutter_map](https://pub.dev/packages/flutter_map) + [mapbox](https://www.mapbox.com/)
- **Animation**: [flutter_spinkit](https://pub.dev/packages/flutter_spinkit)

## 🎨 Design System

Aeris-Aether uses a custom `WeatherTheme` system that maps weather conditions to specific HSL-based color palettes and gradients, ensuring the app feels "alive" and connected to nature.

Built with ❤️ by Sahil Chudasama
