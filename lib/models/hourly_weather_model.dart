/// Model for a single hourly/3-hour slot in the forecast list.
/// This maps to ONE item inside the "list" array from the forecast API.
///
/// Real JSON for one list item looks like:
/// {
///   "dt": 1700020000,
///   "main": { "temp": 28.0, "feels_like": 27.0, "humidity": 45, "pressure": 1010 },
///   "weather": [ { "main": "Clouds", "description": "few clouds", "icon": "02d" } ],
///   "wind": { "speed": 4.1 },
///   "pop": 0.12,         ← probability of precipitation (0.0 to 1.0)
///   "dt_txt": "2024-01-15 15:00:00"
/// }

class HourlyWeatherModel {
  final int dateTime; // unix timestamp for this slot
  final String dtText; // human-readable datetime e.g. "2024-01-15 15:00:00"
  final double temp; // temperature in °C
  final double feelsLike; // feels like in °C
  final int humidity; // humidity in %
  final int pressure; // pressure in hPa
  final String condition; // e.g. "Rain", "Clear"
  final String description; // e.g. "light rain"
  final String icon; // e.g. "10d"
  final double windSpeed; // wind speed in m/s
  final double pop; // probability of precipitation (0.0 – 1.0)

  const HourlyWeatherModel({
    required this.dateTime,
    required this.dtText,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    required this.condition,
    required this.description,
    required this.icon,
    required this.windSpeed,
    required this.pop,
  });

  /// Parses ONE item from the "list" array of the forecast API response.
  factory HourlyWeatherModel.fromJson(Map<String, dynamic> json) {
    final weather = json['weather'][0] as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return HourlyWeatherModel(
      dateTime: json['dt'] as int,
      dtText: json['dt_txt'] as String,
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: main['humidity'] as int,
      pressure: main['pressure'] as int,
      condition: weather['main'] as String,
      description: weather['description'] as String,
      icon: weather['icon'] as String,
      windSpeed: (wind['speed'] as num).toDouble(),
      // "pop" may be missing in some slots — default to 0.0
      pop: (json['pop'] as num? ?? 0).toDouble(),
    );
  }

  /// Converts this model back to a JSON map (useful for local caching).
  Map<String, dynamic> toJson() {
    return {
      'dt': dateTime,
      'dt_txt': dtText,
      'main': {
        'temp': temp,
        'feels_like': feelsLike,
        'humidity': humidity,
        'pressure': pressure,
      },
      'weather': [
        {'main': condition, 'description': description, 'icon': icon},
      ],
      'wind': {'speed': windSpeed},
      'pop': pop,
    };
  }

  /// Helper: builds the full icon URL from the icon code.
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';

  /// Helper: returns precipitation chance as a readable percentage string.
  /// e.g. 0.45 → "45%"
  String get precipitationChance => '${(pop * 100).round()}%';
}
