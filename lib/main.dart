import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app_flutter/providers/forecast_provider.dart';
import 'package:weather_app_flutter/providers/weather_provider.dart';
import 'package:weather_app_flutter/ui/screens/forecast/forecast_screen.dart';
import 'package:weather_app_flutter/ui/screens/home/home_screen.dart';
import 'package:weather_app_flutter/utils/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => ForecastProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.weatherHomeScreen,
        routes: {
          AppRoutes.weatherHomeScreen: (context) => const SkyCastScreen(),
          AppRoutes.foreCastScreen: (context) => const ForecastScreen(),
        },
      ),
    );
  }
}
