import 'hourly_weather_model.dart';

/// Model for the full 5-Day Forecast API response.
/// API endpoint: GET /data/2.5/forecast?q={city}&appid={key}&units=metric
///
/// Real JSON response looks like:
/// {
///   "city": {
///     "name": "Cairo",
///     "country": "EG",
///     "sunrise": 1700000000,
///     "sunset":  1700040000
///   },
///   "list": [
///     { ...hourly slot 1... },
///     { ...hourly slot 2... },
///     ...up to 40 slots (5 days × 8 slots per day)
///   ]
/// }

class ForecastModel {
  final String cityName; // e.g. "Cairo"
  final String country; // e.g. "EG"
  final int sunrise; // unix timestamp
  final int sunset; // unix timestamp
  final List<HourlyWeatherModel> hourlyList; // all 3-hour slots (up to 40)

  const ForecastModel({
    required this.cityName,
    required this.country,
    required this.sunrise,
    required this.sunset,
    required this.hourlyList,
  });

  /// Parses the full forecast API JSON response into a [ForecastModel].
  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    // "city" holds city name and country
    final city = json['city'] as Map<String, dynamic>;

    // "list" is a JSON array — we map each item to a [HourlyWeatherModel]
    final rawList = json['list'] as List<dynamic>;
    final hourlyList = rawList
        .map(
          (item) => HourlyWeatherModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();

    return ForecastModel(
      cityName: city['name'] as String,
      country: city['country'] as String,
      sunrise: city['sunrise'] as int,
      sunset: city['sunset'] as int,
      hourlyList: hourlyList,
    );
  }

  /// Converts this model back to a JSON map (useful for local caching).
  Map<String, dynamic> toJson() {
    return {
      'city': {
        'name': cityName,
        'country': country,
        'sunrise': sunrise,
        'sunset': sunset,
      },
      // Convert each HourlyWeatherModel back to JSON
      'list': hourlyList.map((h) => h.toJson()).toList(),
    };
  }

  /// Helper: groups the flat hourly list by day (date string).
  ///
  /// Returns a map where:
  ///   key   = date string e.g. "2024-01-15"
  ///   value = list of hourly slots for that day
  ///
  /// Usage:
  ///   final byDay = forecast.byDay;
  ///   final tuesdaySlots = byDay['2024-01-16'];
  Map<String, List<HourlyWeatherModel>> get byDay {
    final Map<String, List<HourlyWeatherModel>> grouped = {};

    for (final slot in hourlyList) {
      // dt_txt format is "2024-01-15 15:00:00" — we just take the date part
      final date = slot.dtText.split(' ')[0];

      if (grouped.containsKey(date)) {
        grouped[date]!.add(slot);
      } else {
        grouped[date] = [slot];
      }
    }

    return grouped;
  }

  /// Helper: returns just the first slot of each day — good for a daily summary view.
  List<HourlyWeatherModel> get dailySummary {
    final seen = <String>{};
    final result = <HourlyWeatherModel>[];

    for (final slot in hourlyList) {
      final date = slot.dtText.split(' ')[0];
      if (!seen.contains(date)) {
        seen.add(date);
        result.add(slot);
      }
    }

    return result;
  }
}
