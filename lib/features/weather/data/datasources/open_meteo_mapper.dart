class OpenMeteoMapper {
  static String getWeatherCondition(int code) {
    if (code == 0) return 'Clear';
    if (code >= 1 && code <= 3) return 'Clouds';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 55) return 'Drizzle';
    if (code >= 61 && code <= 65) return 'Rain';
    if (code >= 71 && code <= 77) return 'Snow';
    if (code >= 80 && code <= 82) return 'Rain';
    if (code >= 85 && code <= 86) return 'Snow';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Clear';
  }

  static String getDescription(int code) {
    switch (code) {
      case 0:
        return 'clear sky';
      case 1:
        return 'mainly clear';
      case 2:
        return 'partly cloudy';
      case 3:
        return 'overcast';
      case 45:
        return 'fog';
      case 48:
        return 'depositing rime fog';
      case 51:
        return 'light drizzle';
      case 53:
        return 'moderate drizzle';
      case 55:
        return 'dense drizzle';
      case 61:
        return 'slight rain';
      case 63:
        return 'moderate rain';
      case 65:
        return 'heavy rain';
      case 71:
        return 'slight snow fall';
      case 73:
        return 'moderate snow fall';
      case 75:
        return 'heavy snow fall';
      case 77:
        return 'snow grains';
      case 80:
        return 'slight rain showers';
      case 81:
        return 'moderate rain showers';
      case 82:
        return 'violent rain showers';
      case 85:
        return 'slight snow showers';
      case 86:
        return 'heavy snow showers';
      case 95:
        return 'thunderstorm';
      case 96:
        return 'thunderstorm with light hail';
      case 99:
        return 'thunderstorm with heavy hail';
      default:
        return 'clear sky';
    }
  }

  static String getIconCode(int code, bool isDay) {
    if (code == 0) return isDay ? '01d' : '01n';
    if (code == 1) return isDay ? '02d' : '02n';
    if (code == 2) return isDay ? '03d' : '03n';
    if (code == 3) return isDay ? '04d' : '04n';
    if (code == 45 || code == 48) return '50d';
    if (code >= 51 && code <= 55) return '09d';
    if (code >= 61 && code <= 65) return '10d';
    if (code >= 71 && code <= 77) return '13d';
    if (code >= 80 && code <= 82) return '09d';
    if (code >= 85 && code <= 86) return '13d';
    if (code >= 95 && code <= 99) return '11d';
    return '01d';
  }
}
