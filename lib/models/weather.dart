enum WeatherKind {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  storm,
}

/// Codes météo WMO renvoyés par Open-Meteo.
WeatherKind weatherKindFromCode(int code) {
  if (code == 0) return WeatherKind.clear;
  if (code == 1 || code == 2) return WeatherKind.partlyCloudy;
  if (code == 3) return WeatherKind.cloudy;
  if (code == 45 || code == 48) return WeatherKind.fog;
  if (code >= 51 && code <= 57) return WeatherKind.drizzle;
  if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
    return WeatherKind.rain;
  }
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return WeatherKind.snow;
  }
  if (code >= 95) return WeatherKind.storm;
  return WeatherKind.cloudy;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTemperature,
    required this.minTemperature,
    this.rainProbability,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTemperature;
  final double minTemperature;
  final int? rainProbability;

  WeatherKind get kind => weatherKindFromCode(weatherCode);
}

/// L'événement est au-delà de l'horizon de prévision (16 jours).
class ForecastOutOfRange implements Exception {
  const ForecastOutOfRange();
}
