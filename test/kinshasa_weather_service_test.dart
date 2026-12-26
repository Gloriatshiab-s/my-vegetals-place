import 'package:flutter_test/flutter_test.dart';
import 'package:my_vegetals_place/services/kinshasa_weather_service.dart';

void main() {
  test('weather snapshot includes air humidity and yesterday rainfall', () {
    final weather = KinshasaWeather.fromJson({
      'current': {
        'time': '2026-10-03T08:00',
        'temperature_2m': 29.8,
        'relative_humidity_2m': 81,
        'precipitation': 0.0,
      },
      'daily': {
        'time': ['2026-10-02', '2026-10-03'],
        'precipitation_sum': [7.4, 0.0],
      },
    });

    expect(weather.temperatureCelsius, 29.8);
    expect(weather.relativeHumidityPercent, 81);
    expect(weather.yesterdayPrecipitationMm, 7.4);
  });

  test('weather snapshot leaves yesterday rainfall unknown when absent', () {
    final weather = KinshasaWeather.fromJson({
      'current': {
        'time': '2026-10-03T08:00',
        'temperature_2m': 29.8,
        'relative_humidity_2m': 81,
        'precipitation': 0.0,
      },
      'daily': {
        'time': ['2026-10-03'],
        'precipitation_sum': [0.0],
      },
    });

    expect(weather.yesterdayPrecipitationMm, isNull);
  });
}
