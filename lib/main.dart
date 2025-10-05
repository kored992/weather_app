import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/assets/provider/weather_provider.dart';
import 'package:weather_app/home.dart';

void main() {
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (_) => WeatherProvider(),
        child: const MyHomePage(),
      )
    ],
    child: const MaterialApp(
      home: MyHomePage(),
    ),
  ));
}
