/// Model for the Current Weather API response.
/// API endpoint: GET /data/2.5/weather?q={city}&appid={key}&units=metric
///
/// Real JSON response looks like:
/// {
///   "name": "Cairo",
///   "main": { "temp": 32.5, "feels_like": 31.0, "humidity": 40, "pressure": 1012 },
///   "weather": [ { "main": "Clear", "description": "clear sky", "icon": "01d" } ],
///   "wind": { "speed": 3.6 },
///   "visibility": 10000,
///   "sys": { "country": "EG", "sunrise": 1700000000, "sunset": 1700040000 },
///   "dt": 1700020000
/// }

class CurrentWeatherModel {
  final String cityName; // e.g. "Cairo"
  final String country; // e.g. "EG"
  final double temp; // current temp in °C (because we use units=metric)
  final double feelsLike; // feels like temp in °C
  final int humidity; // humidity in %
  final int pressure; // atmospheric pressure in hPa
  final String condition; // e.g. "Clear", "Clouds", "Rain"
  final String description; // e.g. "clear sky"
  final String icon; // e.g. "01d" — use to build icon URL
  final double windSpeed; // wind speed in m/s
  final int visibility; // visibility in meters
  final int sunrise; // unix timestamp
  final int sunset; // unix timestamp
  final int dateTime; // unix timestamp of the data update

  const CurrentWeatherModel({
    required this.cityName,
    required this.country,
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.pressure,
    required this.condition,
    required this.description,
    required this.icon,
    required this.windSpeed,
    required this.visibility,
    required this.sunrise,
    required this.sunset,
    required this.dateTime,
  });

  /// Parses the raw JSON map returned by the API into a [CurrentWeatherModel].
  factory CurrentWeatherModel.fromJson(Map<String, dynamic> json) {
    // "weather" is a list — we always grab the first item [0]
    final weather = json['weather'][0] as Map<String, dynamic>;

    // "main" holds temp, humidity, pressure
    final main = json['main'] as Map<String, dynamic>;

    // "wind" holds wind speed
    final wind = json['wind'] as Map<String, dynamic>;

    // "sys" holds country, sunrise, sunset
    final sys = json['sys'] as Map<String, dynamic>;

    return CurrentWeatherModel(
      cityName: json['name'] as String,
      country: sys['country'] as String,
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      humidity: main['humidity'] as int,
      pressure: main['pressure'] as int,
      condition: weather['main'] as String,
      description: weather['description'] as String,
      icon: weather['icon'] as String,
      windSpeed: (wind['speed'] as num).toDouble(),
      visibility: json['visibility'] as int,
      sunrise: sys['sunrise'] as int,
      sunset: sys['sunset'] as int,
      dateTime: json['dt'] as int,
    );
  }

  /// Converts this model back to a JSON map (useful for local caching).
  Map<String, dynamic> toJson() {
    return {
      'name': cityName,
      'sys': {'country': country, 'sunrise': sunrise, 'sunset': sunset},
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
      'visibility': visibility,
      'dt': dateTime,
    };
  }

  /// Helper: builds the full icon URL from the icon code.
  /// Example: "01d" → "https://openweathermap.org/img/wn/01d@2x.png"
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
}
