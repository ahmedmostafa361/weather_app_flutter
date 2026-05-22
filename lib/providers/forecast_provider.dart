import 'package:flutter/material.dart';

import '../core/services/weather_service.dart';
import '../models/forecast_model.dart';
import '../models/hourly_weather_model.dart';

/// ForecastProvider manages all forecast state for the app.
class ForecastProvider extends ChangeNotifier {
  final WeatherService _weatherService;

  ForecastProvider({WeatherService? weatherService})
    : _weatherService = weatherService ?? WeatherService();

  // ---------------------------------------------------------------------------
  // PUBLIC STATE VARIABLES
  // ---------------------------------------------------------------------------

  /// The full raw forecast model returned by the API.
  ForecastModel? forecastModel;

  /// Today's 3-hour slots only — used for hourly scroll on HomeScreen.
  List<HourlyWeatherModel> hourlyList = [];

  /// One entry per FUTURE day (today excluded) — used for ForecastScreen list.
  /// Each entry is the MIDDAY slot (12:00) of that day for most accurate temp.
  List<HourlyWeatherModel> dailyList = [];

  /// Real high/low per future day — key is date string e.g. "2026-05-23"
  /// value is {high: 32.0, low: 21.0}
  Map<String, Map<String, double>> dailyHighLow = {};

  /// True high and low calculated for today across all available 3-hour chunks
  double? todayHigh;
  double? todayLow;

  bool isLoading = false;
  String? errorMessage;
  String lastCity = '';

  // ---------------------------------------------------------------------------
  // FETCH FORECAST
  // ---------------------------------------------------------------------------

  Future<void> fetchForecast(String cityName) async {
    if (cityName.trim().isEmpty) {
      errorMessage = 'Please enter a city name.';
      notifyListeners();
      return;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _weatherService.fetchForecast(cityName.trim());
      forecastModel = data;

      // Build today's date key e.g. "2026-05-22"
      final now = DateTime.now();
      final todayKey = _dateKey(now);

      // Split ALL slots into today vs future days
      final allSlots = data.hourlyList;

      // Today's slots — for HomeScreen hourly scroll
      hourlyList = allSlots
          .where((s) => s.dtText.startsWith(todayKey))
          .toList();

      // Calculate true dynamic high and low spread for today
      if (hourlyList.isNotEmpty) {
        final todayTemps = hourlyList.map((s) => s.temp).toList();
        todayHigh = todayTemps.reduce((a, b) => a > b ? a : b);
        todayLow = todayTemps.reduce((a, b) => a < b ? a : b);
      } else {
        todayHigh = null;
        todayLow = null;
      }

      // Group future slots by date (exclude today completely)
      final Map<String, List<HourlyWeatherModel>> futureByDay = {};
      for (final slot in allSlots) {
        final dateStr = slot.dtText.split(' ')[0];
        if (dateStr == todayKey) continue; // skip today entirely

        futureByDay.putIfAbsent(dateStr, () => []).add(slot);
      }

      // For each future day, calculate real high/low from ALL slots of that day
      dailyHighLow = {};
      for (final entry in futureByDay.entries) {
        final temps = entry.value.map((s) => s.temp).toList();
        dailyHighLow[entry.key] = {
          'high': temps.reduce((a, b) => a > b ? a : b),
          'low': temps.reduce((a, b) => a < b ? a : b),
        };
      }

      // Pick the best representative slot per future day:
      // prefer the 12:00 slot — closest to daily average
      // fall back to first available slot if 12:00 doesn't exist
      dailyList = [];
      for (final entry in futureByDay.entries) {
        final slots = entry.value;

        // Try to find 12:00 slot for this day
        final noonSlot = slots.firstWhere(
          (s) => s.dtText.contains('12:00:00'),
          orElse: () => slots[slots.length ~/ 2], // middle slot as fallback
        );

        dailyList.add(noonSlot);
      }

      lastCity = cityName.trim();
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // REFRESH
  // ---------------------------------------------------------------------------

  Future<void> refreshForecast() async {
    if (lastCity.isEmpty) {
      errorMessage = 'No city to refresh. Please search for a city first.';
      notifyListeners();
      return;
    }
    await fetchForecast(lastCity);
  }

  // ---------------------------------------------------------------------------
  // CLEAR
  // ---------------------------------------------------------------------------

  void clearForecast() {
    forecastModel = null;
    hourlyList = [];
    dailyList = [];
    dailyHighLow = {};
    todayHigh = null;
    todayLow = null;
    isLoading = false;
    errorMessage = null;
    lastCity = '';
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // HELPER
  // ---------------------------------------------------------------------------

  /// Builds a date key like "2026-05-22" from a DateTime
  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
