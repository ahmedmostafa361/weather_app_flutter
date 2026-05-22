import '../../models/current_weather_model.dart';
import '../../models/forecast_model.dart';
import '../api/weather_api.dart';

/// WeatherService sits between the API layer and the Provider layer.
///
/// Providers call this service — they never talk to WeatherApi directly.
/// This keeps your providers clean and your API layer separate.
///
/// Clean architecture flow:
///   Provider → WeatherService → WeatherApi → OpenWeatherMap API
class WeatherService {
  // WeatherApi handles all HTTP calls
  final WeatherApi _api;

  // If no WeatherApi is passed in, we create a default one
  WeatherService({WeatherApi? api}) : _api = api ?? WeatherApi();

  // ---------------------------------------------------------------------------
  // FETCH CURRENT WEATHER
  // ---------------------------------------------------------------------------

  /// Fetches current weather for the given [cityName].
  /// Returns a [CurrentWeatherModel] on success.
  /// Throws a user-friendly [Exception] on failure.
  ///
  /// Called from your Provider like:
  ///   final weather = await _weatherService.fetchCurrentWeather('Cairo');
  Future<CurrentWeatherModel> fetchCurrentWeather(String cityName) async {
    // Clean up the city name — remove extra spaces
    final cleanCity = cityName.trim();

    // Basic validation before making a network call
    if (cleanCity.isEmpty) {
      throw Exception('City name cannot be empty.');
    }

    try {
      // Call the API layer and return the parsed model
      final weather = await _api.getCurrentWeather(cleanCity);
      return weather;
    } on Exception catch (e) {
      // Re-throw with context so the Provider can show a helpful message
      throw Exception(
        'Could not fetch weather for "$cleanCity". ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // FETCH 5-DAY FORECAST
  // ---------------------------------------------------------------------------

  /// Fetches the 5-day forecast for the given [cityName].
  /// Returns a [ForecastModel] on success.
  /// Throws a user-friendly [Exception] on failure.
  ///
  /// Called from your Provider like:
  ///   final forecast = await _weatherService.fetchForecast('Cairo');
  Future<ForecastModel> fetchForecast(String cityName) async {
    // Clean up the city name — remove extra spaces
    final cleanCity = cityName.trim();

    // Basic validation before making a network call
    if (cleanCity.isEmpty) {
      throw Exception('City name cannot be empty.');
    }

    try {
      // Call the API layer and return the parsed model
      final forecast = await _api.get5DayForecast(cleanCity);
      return forecast;
    } on Exception catch (e) {
      // Re-throw with context so the Provider can show a helpful message
      throw Exception(
        'Could not fetch forecast for "$cleanCity". ${e.toString()}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // FETCH BOTH AT ONCE
  // ---------------------------------------------------------------------------

  /// Fetches current weather AND forecast at the same time using [Future.wait].
  /// This is faster than calling them one after the other.
  ///
  /// Returns a record with both results:
  ///   final (weather, forecast) = await _weatherService.fetchAll('Cairo');
  Future<(CurrentWeatherModel, ForecastModel)> fetchAll(String cityName) async {
    final cleanCity = cityName.trim();

    if (cleanCity.isEmpty) {
      throw Exception('City name cannot be empty.');
    }

    try {
      // Run both requests in parallel — saves time vs awaiting one then the other
      final results = await Future.wait([
        _api.getCurrentWeather(cleanCity),
        _api.get5DayForecast(cleanCity),
      ]);

      // results[0] is CurrentWeatherModel, results[1] is ForecastModel
      return (results[0] as CurrentWeatherModel, results[1] as ForecastModel);
    } on Exception catch (e) {
      throw Exception('Could not fetch data for "$cleanCity". ${e.toString()}');
    }
  }
}
