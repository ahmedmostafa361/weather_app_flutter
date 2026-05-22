import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app_flutter/utils/app_routes.dart';

import '../../../models/hourly_weather_model.dart';
import '../../../providers/forecast_provider.dart';
import '../../../providers/weather_provider.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_styles.dart';
import 'fore_cast_card.dart';

class SkyCastScreen extends StatefulWidget {
  const SkyCastScreen({super.key});

  @override
  State<SkyCastScreen> createState() => _SkyCastScreenState();
}

class _SkyCastScreenState extends State<SkyCastScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch weather once the first frame is rendered
    // We use addPostFrameCallback so the widget tree is ready before we call providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadWeather();
    });
  }

  /// Triggers both providers to fetch data for the default city
  Future<void> _loadWeather() async {
    const defaultCity = 'Cairo'; // Change this to any city you want as default

    // Read providers without listening (we're outside build())
    final weatherProvider = context.read<WeatherProvider>();
    final forecastProvider = context.read<ForecastProvider>();

    // Fetch both at the same time
    await Future.wait([
      weatherProvider.fetchWeather(defaultCity),
      forecastProvider.fetchForecast(defaultCity),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final width = MediaQuery.sizeOf(context).width;

    // Watch providers — UI rebuilds automatically when they call notifyListeners()
    final wp = context.watch<WeatherProvider>();
    final fp = context.watch<ForecastProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgGradientEnd,
      body: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgGradientStart,
              AppColors.bgGradientMiddle,
              AppColors.bgGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: wp.isLoading
              // ── LOADING STATE ──────────────────────────────────────────────
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              // ── ERROR STATE ────────────────────────────────────────────────
              : wp.errorMessage != null
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(width * 0.08),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off_rounded,
                          color: Colors.white70,
                          size: width * 0.15,
                        ),
                        SizedBox(height: height * 0.02),
                        Text(
                          wp.errorMessage!,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.regular14Variant.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: height * 0.03),
                        ElevatedButton(
                          onPressed: _loadWeather,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              // ── DATA STATE ─────────────────────────────────────────────
              : SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: height * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(width, height, wp),

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: width * 0.06),
                        child: Column(
                          children: [
                            _buildHeroSection(height, width, wp),

                            _buildMainStatsCard(height, width, wp),

                            _buildForecastHeader(width, context),

                            SizedBox(height: height * 0.025),

                            _buildHourlyForecastList(height, width, fp),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // ── HEADER — shows real city name ────────────────────────────────────────
  Widget _buildHeader(double width, double height, WeatherProvider wp) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.06,
        vertical: height * 0.025,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: AppColors.textLight,
                size: width * 0.07,
              ),

              SizedBox(width: width * 0.02),

              // Real city name from API, fallback to '...' while loading
              Text(
                wp.currentWeather?.cityName ?? '...',
                style: AppTextStyle.medium20Primary.copyWith(
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),

          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {},
              icon: Icon(
                Icons.search_rounded,
                color: AppColors.textLight,
                size: width * 0.065,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HERO — shows real temp, condition, date ──────────────────────────────
  Widget _buildHeroSection(double height, double width, WeatherProvider wp) {
    final weather = wp.currentWeather;

    // Map API condition string to a matching Flutter icon
    final icon = _conditionToIcon(weather?.condition);

    // Format today's date
    final now = DateTime.now();
    final dateStr = _formatDate(now);

    return Column(
      children: [
        SizedBox(height: height * 0.01),

        // Real formatted date
        Text(
          dateStr,
          style: AppTextStyle.regular14Variant.copyWith(
            color: AppColors.textLight.withOpacity(0.9),
          ),
        ),

        SizedBox(height: height * 0.03),

        Container(
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.22),
            shape: BoxShape.circle,
          ),
          // Real weather icon based on condition
          child: Icon(icon, color: AppColors.warningYellow, size: width * 0.28),
        ),

        SizedBox(height: height * 0.03),

        // Real temperature — rounded to nearest whole number
        Text(
          weather != null ? '${weather.temp.round()}°' : '--°',
          style: AppTextStyle.light80Primary.copyWith(
            color: AppColors.textLight,
            height: 1,
          ),
        ),

        SizedBox(height: height * 0.005),

        // Real weather condition e.g. "Clear", "Clouds", "Rain"
        Text(
          weather?.condition ?? '--',
          style: AppTextStyle.bold24Variant.copyWith(
            color: AppColors.textLight,
          ),
        ),

        SizedBox(height: height * 0.05),
      ],
    );
  }

  // ── STATS CARD — shows real humidity and wind speed ──────────────────────
  Widget _buildMainStatsCard(double height, double width, WeatherProvider wp) {
    final weather = wp.currentWeather;

    return Container(
      padding: EdgeInsets.all(width * 0.07),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(width * 0.07),
        border: Border.all(color: AppColors.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              icon: Icons.water_drop_rounded,
              title: 'HUMIDITY',
              // Real humidity value from API
              value: weather != null ? '${weather.humidity}%' : '--%',
              width: width,
              height: height,
            ),
          ),

          Container(
            height: height * 0.07,
            width: 1,
            color: AppColors.dividerColor,
          ),

          Expanded(
            child: _buildStatItem(
              icon: Icons.air_rounded,
              title: 'WIND',
              // Real wind speed in m/s from API
              value: weather != null ? '${weather.windSpeed} m/s' : '-- m/s',
              width: width,
              height: height,
            ),
          ),
        ],
      ),
    );
  }

  // ── STAT ITEM — unchanged widget ─────────────────────────────────────────
  Widget _buildStatItem({
    required IconData icon,
    required String title,
    required String value,
    required double width,
    required double height,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.skyBlueDark, size: width * 0.08),
        SizedBox(height: height * 0.012),
        Text(title, style: AppTextStyle.bold12Outline),
        SizedBox(height: height * 0.006),
        Text(value, style: AppTextStyle.bold20Main),
      ],
    );
  }

  // ── FORECAST HEADER — unchanged ───────────────────────────────────────────
  Widget _buildForecastHeader(double width, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: width * 0.08),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Today's Forecast", style: AppTextStyle.bold20Main),

          TextButton(
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.foreCastScreen);
            },
            child: Text(
              'Next 7 Days',
              style: AppTextStyle.bold14Primary.copyWith(
                color: AppColors.skyBlueDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HOURLY LIST — real data from ForecastProvider ────────────────────────
  Widget _buildHourlyForecastList(
    double height,
    double width,
    ForecastProvider fp,
  ) {
    final hourlyList = fp.hourlyList;

    // If no hourly data yet, show an empty sized box to preserve layout
    if (hourlyList.isEmpty) {
      return SizedBox(height: height * 0.22);
    }

    return SizedBox(
      height: height * 0.22,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: hourlyList.length,
        separatorBuilder: (_, __) => SizedBox(width: width * 0.04),
        itemBuilder: (context, index) {
          final HourlyWeatherModel slot = hourlyList[index];

          // Extract hour from dt_txt e.g. "2024-01-15 15:00:00" → "15:00"
          final timeParts = slot.dtText.split(' ');
          final timeLabel = timeParts.length > 1
              ? timeParts[1].substring(0, 5) // "15:00"
              : '--';

          return ForecastCard(
            time: index == 0 ? 'Now' : timeLabel,
            icon: _conditionToIcon(slot.condition),
            temp: '${slot.temp.round()}°',
            isActive: index == 0,
            // highlight the first (current) slot
            width: width,
          );
        },
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────

  /// Maps OpenWeatherMap condition string to a Flutter icon.
  /// condition values: "Clear", "Clouds", "Rain", "Drizzle", "Thunderstorm", "Snow", "Mist"
  IconData _conditionToIcon(String? condition) {
    switch (condition?.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny_rounded;
      case 'clouds':
        return Icons.cloud_rounded;
      case 'rain':
      case 'drizzle':
        return Icons.grain_rounded;
      case 'thunderstorm':
        return Icons.thunderstorm_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'mist':
      case 'fog':
      case 'haze':
        return Icons.filter_drama_rounded;
      default:
        return Icons.wb_sunny_rounded;
    }
  }

  /// Formats a DateTime into a readable string e.g. "Monday, Jan 15"
  String _formatDate(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dayName = days[date.weekday - 1];
    final monthName = months[date.month - 1];
    return '$dayName, $monthName ${date.day}';
  }
}
