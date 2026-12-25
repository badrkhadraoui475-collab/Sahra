import 'package:dio/dio.dart';

import '../core/config/app_config.dart';
import '../core/utils/dates.dart';
import '../models/event.dart';
import '../models/weather.dart';

/// API REST publique Open-Meteo (sans clé) : prévisions à 16 jours.
class WeatherApi {
  WeatherApi({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.open-meteo.com/v1',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );

  final Dio _dio;

  Future<List<DailyForecast>> daily({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/forecast',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
        'timezone': 'auto',
        'forecast_days': AppConfig.forecastHorizonDays,
      },
    );
    final daily =
        (response.data?['daily'] as Map?)?.cast<String, dynamic>() ?? const {};
    final times = (daily['time'] as List?)?.cast<String>() ?? const [];
    final codes = daily['weather_code'] as List? ?? const [];
    final maxima = daily['temperature_2m_max'] as List? ?? const [];
    final minima = daily['temperature_2m_min'] as List? ?? const [];
    final rain = daily['precipitation_probability_max'] as List? ?? const [];

    num? at(List values, int index) =>
        index < values.length ? values[index] as num? : null;

    return [
      for (var i = 0; i < times.length; i++)
        DailyForecast(
          date: DateTime.parse(times[i]),
          weatherCode: at(codes, i)?.toInt() ?? 3,
          maxTemperature: at(maxima, i)?.toDouble() ?? 0,
          minTemperature: at(minima, i)?.toDouble() ?? 0,
          rainProbability: at(rain, i)?.toInt(),
        ),
    ];
  }

  /// Prévision du jour de l'événement.
  /// Lève [ForecastOutOfRange] si l'événement est hors de l'horizon.
  Future<DailyForecast> forecastFor(Event event) async {
    // Jours de Tunis, comme la date affichée et ceux de l'API (`timezone`).
    final today = _dateOnly(toTunisTime(DateTime.now()));
    final day = _dateOnly(event.startInTunis);
    final distance = day.difference(today).inDays;
    if (distance < 0 || distance >= AppConfig.forecastHorizonDays) {
      throw const ForecastOutOfRange();
    }
    final forecasts = await daily(
      latitude: event.latitude!,
      longitude: event.longitude!,
    );
    for (final forecast in forecasts) {
      if (_dateOnly(forecast.date) == day) return forecast;
    }
    throw const ForecastOutOfRange();
  }

  /// En UTC : deux jours sont toujours séparés d'un multiple de 24 heures.
  static DateTime _dateOnly(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);
}
