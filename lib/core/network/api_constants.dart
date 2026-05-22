/// API constants for the SkyCast Weather App.
/// All values here are static and constant — no need to create an instance.

class ApiConstants {
  // Private constructor — prevents anyone from creating an instance of this class.
  ApiConstants._();

  // ---------------------------------------------------------------------------
  // Base URL
  // ---------------------------------------------------------------------------

  /// The root URL for all OpenWeatherMap API v2.5 requests.
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';

  // ---------------------------------------------------------------------------
  // API Key
  // ---------------------------------------------------------------------------

  /// Your OpenWeatherMap API key.
  static const String apiKey = '0dcad9694a03b7a16b8db84310e48844';

  // ---------------------------------------------------------------------------
  // Endpoints
  // ---------------------------------------------------------------------------

  /// Endpoint for current weather.
  static const String currentWeatherEndpoint = '/weather';

  /// Endpoint for 5-day forecast.
  static const String forecastEndpoint = '/forecast';

  // ---------------------------------------------------------------------------
  // Full URL Helpers
  // ---------------------------------------------------------------------------

  /// Returns full URL for current weather by city name.
  static String currentWeatherUrl(String cityName) {
    return '$baseUrl$currentWeatherEndpoint?q=$cityName&appid=$apiKey&units=metric';
  }

  /// Returns full URL for 5-day forecast by city name.
  static String forecastUrl(String cityName) {
    return '$baseUrl$forecastEndpoint?q=$cityName&appid=$apiKey&units=metric';
  }
}
