import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app_flutter/ui/screens/forecast/widgets/forecast_row_item.dart';

import '../../../models/hourly_weather_model.dart';
import '../../../providers/forecast_provider.dart';
import '../../../providers/weather_provider.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_styles.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final width = MediaQuery.sizeOf(context).width;

    final fp = context.watch<ForecastProvider>();
    final wp = context.watch<WeatherProvider>();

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
          child: Column(
            children: [
              _buildHeader(context, width, height),

              // ── LOADING STATE ──────────────────────────────────────────────
              if (fp.isLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              // ── ERROR STATE ────────────────────────────────────────────────
              else if (fp.errorMessage != null)
                Expanded(
                  child: Center(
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
                            fp.errorMessage!,
                            textAlign: TextAlign.center,
                            style: AppTextStyle.regular14Variant.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(height: height * 0.03),
                          ElevatedButton(
                            onPressed: () => fp.refreshForecast(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              // ── DATA STATE ─────────────────────────────────────────────────
              else
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.06),
                    child: Column(
                      children: [
                        SizedBox(height: height * 0.015),

                        _buildTodayHeroCard(width, height, fp, wp),

                        SizedBox(height: height * 0.035),

                        _buildForecastList(width, height, fp),

                        _buildAtmosphericFooter(width, height),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, double width, double height) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.04,
        vertical: height * 0.015,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            width: width,
            onTap: () => Navigator.pop(context),
          ),
          Text(
            '5-Day Forecast',
            style: AppTextStyle.semi20Main.copyWith(color: AppColors.textLight),
          ),
          _circleButton(icon: Icons.search_rounded, width: width, onTap: () {}),
        ],
      ),
    );
  }

  // ── CIRCLE BUTTON ─────────────────────────────────────────────────────────
  Widget _circleButton({
    required IconData icon,
    required double width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width * 0.11,
        height: width * 0.11,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.18),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.15)),
        ),
        child: Icon(icon, color: AppColors.textLight, size: width * 0.05),
      ),
    );
  }

  // ── TODAY HERO CARD ───────────────────────────────────────────────────────
  Widget _buildTodayHeroCard(
    double width,
    double height,
    ForecastProvider fp,
    WeatherProvider wp,
  ) {
    final HourlyWeatherModel? today = fp.hourlyList.isNotEmpty
        ? fp.hourlyList.first
        : null;

    final currentWeather = wp.currentWeather;
    final dayName = _dayName(DateTime.now());
    final icon = _conditionToIcon(today?.condition);

    // FIX: Pull true High and Low limits from provider calculations.
    // Falls back gracefully to live real-time temp if forecast slots are stale.
    final highTemp = fp.todayHigh != null
        ? '${fp.todayHigh!.round()}°'
        : (currentWeather != null ? '${currentWeather.temp.round()}°' : '--°');

    final lowTemp = fp.todayLow != null
        ? '/ ${fp.todayLow!.round()}°'
        : '/ --°';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(width * 0.07),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(width * 0.08),
        border: Border.all(color: AppColors.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TODAY',
                    style: AppTextStyle.bold12Outline.copyWith(
                      color: AppColors.warningYellow,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: height * 0.006),
                  Text(dayName, style: AppTextStyle.bold32Main),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: EdgeInsets.all(width * 0.03),
                    decoration: BoxDecoration(
                      color: AppColors.warningYellow.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.warningYellow,
                      size: width * 0.1,
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  Text(
                    today?.condition ?? '--',
                    style: AppTextStyle.regular14Muted,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: height * 0.035),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                highTemp,
                style: AppTextStyle.light80Primary.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 72,
                  height: 1,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  bottom: height * 0.018,
                  left: width * 0.02,
                ),
                child: Text(
                  lowTemp,
                  style: AppTextStyle.semi20Main.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── FORECAST LIST ─────────────────────────────────────────────────────────
  Widget _buildForecastList(double width, double height, ForecastProvider fp) {
    final days = fp.dailyList.take(5).toList();

    if (days.isEmpty) return const SizedBox.shrink();

    return Column(
      children: List.generate(days.length, (index) {
        final HourlyWeatherModel slot = days[index];

        final date = DateTime.parse(slot.dtText);
        final dayLabel = _dayName(date);
        final icon = _conditionToIcon(slot.condition);
        final colors = _conditionColors(slot.condition);

        final dateKey = slot.dtText.split(' ')[0];
        final high =
            fp.dailyHighLow[dateKey]?['high']?.round() ?? slot.temp.round();
        final low =
            fp.dailyHighLow[dateKey]?['low']?.round() ?? slot.temp.round();

        return Column(
          children: [
            ForecastRowItem(
              day: dayLabel,
              status: slot.description,
              highTemp: '$high°',
              lowTemp: '$low°',
              icon: icon,
              iconColor: colors['iconColor']!,
              avatarBg: colors['avatarBg']!,
              width: width,
              height: height,
            ),

            if (index < days.length - 1) SizedBox(height: height * 0.02),
          ],
        );
      }),
    );
  }

  // ── FOOTER ────────────────────────────────────────────────────────────────
  Widget _buildAtmosphericFooter(double width, double height) {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');

    return Padding(
      padding: EdgeInsets.symmetric(vertical: height * 0.04),
      child: Column(
        children: [
          Icon(
            Icons.air_rounded,
            color: AppColors.textLight,
            size: width * 0.08,
          ),
          SizedBox(height: height * 0.01),
          Text(
            'Updated at $hour:$min',
            style: AppTextStyle.bold12Outline.copyWith(
              color: AppColors.textLight.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────

  String _dayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[date.weekday - 1];
  }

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

  Map<String, Color> _conditionColors(String? condition) {
    switch (condition?.toLowerCase()) {
      case 'rain':
      case 'drizzle':
      case 'thunderstorm':
        return {
          'iconColor': AppColors.warningYellow,
          'avatarBg': AppColors.warningYellow.withOpacity(0.18),
        };
      case 'clouds':
        return {
          'iconColor': AppColors.skyBlueDark,
          'avatarBg': AppColors.skyBlueLight.withOpacity(0.18),
        };
      case 'mist':
      case 'fog':
      case 'haze':
        return {
          'iconColor': AppColors.textSecondary,
          'avatarBg': Colors.white.withOpacity(0.35),
        };
      default:
        return {
          'iconColor': AppColors.warningYellow,
          'avatarBg': AppColors.warningYellow.withOpacity(0.18),
        };
    }
  }
}
