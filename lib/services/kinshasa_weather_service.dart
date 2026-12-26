import 'dart:convert';

import 'package:http/http.dart' as http;

class KinshasaWeather {
  const KinshasaWeather({
    required this.localTime,
    required this.temperatureCelsius,
    required this.relativeHumidityPercent,
    required this.currentPrecipitationMm,
    required this.yesterdayPrecipitationMm,
  });

  final DateTime localTime;
  final double temperatureCelsius;
  final int relativeHumidityPercent;
  final double currentPrecipitationMm;
  final double? yesterdayPrecipitationMm;

  factory KinshasaWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final daily = json['daily'];
    if (current is! Map<String, dynamic> || daily is! Map<String, dynamic>) {
      throw const FormatException('Réponse météo incomplète.');
    }

    final currentTime = current['time'];
    final dailyTimes = daily['time'];
    final dailyPrecipitation = daily['precipitation_sum'];
    if (currentTime is! String ||
        dailyTimes is! List<dynamic> ||
        dailyPrecipitation is! List<dynamic> ||
        dailyTimes.length != dailyPrecipitation.length) {
      throw const FormatException('Données météo invalides.');
    }

    final localTime = DateTime.parse(currentTime);
    final yesterday = DateTime.utc(localTime.year, localTime.month, localTime.day)
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    final yesterdayIndex = dailyTimes.indexOf(yesterday);
    final yesterdayValue = yesterdayIndex < 0
        ? null
        : dailyPrecipitation[yesterdayIndex];

    return KinshasaWeather(
      localTime: localTime,
      temperatureCelsius: _readNumber(current, 'temperature_2m').toDouble(),
      relativeHumidityPercent:
          _readNumber(current, 'relative_humidity_2m').round(),
      currentPrecipitationMm:
          _readNumber(current, 'precipitation').toDouble(),
      yesterdayPrecipitationMm:
          yesterdayValue is num ? yesterdayValue.toDouble() : null,
    );
  }

  static num _readNumber(Map<String, dynamic> values, String key) {
    final value = values[key];
    if (value is! num) {
      throw FormatException('Donnée météo invalide : $key.');
    }
    return value;
  }
}

class KinshasaWeatherService {
  KinshasaWeatherService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<KinshasaWeather> fetch() async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      const {
        'latitude': '-4.325',
        'longitude': '15.322',
        'current':
            'temperature_2m,relative_humidity_2m,precipitation',
        'daily': 'precipitation_sum',
        'past_days': '1',
        'forecast_days': '1',
        'timezone': 'Africa/Kinshasa',
      },
    );
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw StateError('Service météo indisponible (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Réponse météo invalide.');
    }
    return KinshasaWeather.fromJson(decoded);
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
