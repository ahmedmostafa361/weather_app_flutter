import 'package:flutter/material.dart';

import '../core/services/weather_service.dart';
import '../models/current_weather_model.dart';
import '../models/forecast_model.dart';

/// WeatherProvider manages all weather state for the app.
///
/// UI listens to this provider and rebuilds when notifyListeners() is called.
///
/// Flow:
///   UI calls fetchWeather() → WeatherProvider → WeatherService → WeatherApi → API
class WeatherProvider extends ChangeNotifier {
  // ---------------------------------------------------------------------------
  // DEPENDENCIES
  // ---------------------------------------------------------------------------

  final WeatherService _weatherService;

  WeatherProvider({WeatherService? weatherService})
    : _weatherService = weatherService ?? WeatherService();

  // ---------------------------------------------------------------------------
  // PUBLIC STATE VARIABLES
  // UI reads these directly — no getters needed
  // ---------------------------------------------------------------------------

  /// The current weather data. Null until first successful fetch.
  CurrentWeatherModel? currentWeather;

  /// The 5-day forecast data. Null until first successful fetch.
  ForecastModel? forecast;

  /// True while a network request is in progress.
  bool isLoading = false;

  /// Holds an error message if something went wrong. Null when no error.
  String? errorMessage;

  /// The last city that was successfully searched.
  String lastCity = '';

  // ---------------------------------------------------------------------------
  // FETCH WEATHER
  // ---------------------------------------------------------------------------

  /// Fetches both current weather and forecast for [cityName].
  /// Updates [currentWeather], [forecast], [isLoading], and [errorMessage].
  ///
  /// Called from UI like:
  ///   context.read<WeatherProvider>().fetchWeather('Cairo');
  Future<void> fetchWeather(String cityName) async {
    // Don't fetch if city name is empty
    if (cityName.trim().isEmpty) {
      errorMessage = 'Please enter a city name.';
      notifyListeners();
      return;
    }

    // Show loading spinner and clear previous error
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Fetch both current weather and forecast at the same time
      final (weather, forecastData) = await _weatherService.fetchAll(
        cityName.trim(),
      );

      // Save results to public variables
      currentWeather = weather;
      forecast = forecastData;
      lastCity = cityName.trim();
      errorMessage = null;
    } catch (e) {
      // Something went wrong — save the error message for the UI to display
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      // Keep old data visible if we already had some
    } finally {
      // Always hide the loading spinner when done (success or fail)
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // REFRESH WEATHER
  // ---------------------------------------------------------------------------

  /// Re-fetches weather for the last searched city.
  /// Does nothing if no city has been searched yet.
  ///
  /// Called from UI like:
  ///   context.read<WeatherProvider>().refreshWeather();
  Future<void> refreshWeather() async {
    if (lastCity.isEmpty) {
      errorMessage = 'No city to refresh. Please search for a city first.';
      notifyListeners();
      return;
    }

    // Re-use fetchWeather with the last city
    await fetchWeather(lastCity);
  }

  // ---------------------------------------------------------------------------
  // CLEAR STATE
  // ---------------------------------------------------------------------------

  /// Resets all state back to initial values.
  /// Useful when the user wants to start a fresh search.
  void clearWeather() {
    currentWeather = null;
    forecast = null;
    isLoading = false;
    errorMessage = null;
    lastCity = '';
    notifyListeners();
  }
}
