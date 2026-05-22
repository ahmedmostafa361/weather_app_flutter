import 'dart:convert'; // for jsonDecode()

import 'package:http/http.dart' as http; // for http.get()

import '../../models/current_weather_model.dart';
import '../../models/forecast_model.dart';
import '../network/api_constants.dart';

/// Handles all HTTP calls to the OpenWeatherMap API.
///
/// Usage example:
///   final api = WeatherApi();
///   final weather = await api.getCurrentWeather('Cairo');
class WeatherApi {
  // We reuse one http.Client for all requests (better for performance & testing)
  final http.Client _client;

  // If no client is passed in, we create a default one
  WeatherApi({http.Client? client}) : _client = client ?? http.Client();

  // ---------------------------------------------------------------------------
  // GET CURRENT WEATHER
  // ---------------------------------------------------------------------------

  /// Fetches the current weather for a given [cityName].
  /// Returns a [CurrentWeatherModel] on success.
  /// Throws an [Exception] on network or API errors.
  ///
  /// Example:
  ///   final weather = await weatherApi.getCurrentWeather('London');
  ///   print(weather.temp); // 18.5
  Future<CurrentWeatherModel> getCurrentWeather(String cityName) async {
    // Build the full URL using our helper in ApiConstants
    final url = ApiConstants.currentWeatherUrl(cityName);

    try {
      // Make the GET request
      final response = await _client.get(Uri.parse(url));

      // Parse and return the model
      return _parseCurrentWeather(response);
    } on http.ClientException catch (e) {
      // This happens when there is no internet or the request fails entirely
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      // Catch anything else unexpected
      throw Exception('Unexpected error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // GET 5-DAY FORECAST
  // ---------------------------------------------------------------------------

  /// Fetches the 5-day / 3-hour forecast for a given [cityName].
  /// Returns a [ForecastModel] on success.
  /// Throws an [Exception] on network or API errors.
  ///
  /// Example:
  ///   final forecast = await weatherApi.get5DayForecast('Cairo');
  ///   print(forecast.hourlyList.length); // up to 40 slots
  Future<ForecastModel> get5DayForecast(String cityName) async {
    // Build the full URL using our helper in ApiConstants
    final url = ApiConstants.forecastUrl(cityName);

    try {
      // Make the GET request
      final response = await _client.get(Uri.parse(url));

      // Parse and return the model
      return _parseForecast(response);
    } on http.ClientException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // PRIVATE HELPERS — parse the HTTP responses
  // ---------------------------------------------------------------------------

  /// Parses the HTTP [response] from the current weather endpoint.
  /// Handles status codes and JSON decoding.
  CurrentWeatherModel _parseCurrentWeather(http.Response response) {
    // Decode the raw JSON string into a Dart Map
    final Map<String, dynamic> json = jsonDecode(response.body);

    // Check for a successful 200 response
    if (response.statusCode == 200) {
      return CurrentWeatherModel.fromJson(json);
    }

    // 401 means the API key is wrong or inactive
    if (response.statusCode == 401) {
      throw Exception('Invalid API key. Check your key in api_constants.dart');
    }

    // 404 means the city name was not found
    if (response.statusCode == 404) {
      throw Exception('City not found. Check the city name and try again.');
    }

    // Any other error — include the API message if available
    final message = json['message'] ?? 'Unknown API error';
    throw Exception('API error ${response.statusCode}: $message');
  }

  /// Parses the HTTP [response] from the forecast endpoint.
  /// Handles status codes and JSON decoding.
  ForecastModel _parseForecast(http.Response response) {
    final Map<String, dynamic> json = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return ForecastModel.fromJson(json);
    }

    if (response.statusCode == 401) {
      throw Exception('Invalid API key. Check your key in api_constants.dart');
    }

    if (response.statusCode == 404) {
      throw Exception('City not found. Check the city name and try again.');
    }

    final message = json['message'] ?? 'Unknown API error';
    throw Exception('API error ${response.statusCode}: $message');
  }
}
