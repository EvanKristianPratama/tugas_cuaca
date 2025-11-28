import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:ui';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Prakiraan Cuaca Jakarta',
      theme: CupertinoThemeData(
        primaryColor: CupertinoColors.systemBlue,
      ),
      home: WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late Future<WeatherData> futureWeather;

  @override
  void initState() {
    super.initState();
    futureWeather = fetchWeather();
  }

  Future<WeatherData> fetchWeather() async {
    final response = await http.get(Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=-6.2&longitude=106.8&hourly=temperature_2m'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final hourly = data['hourly'];
      return WeatherData(
        times: List<String>.from(hourly['time']),
        temperatures: List<double>.from(hourly['temperature_2m']),
      );
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Prakiraan Cuaca Jakarta'),
      ),
      child: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                CupertinoColors.systemBlue,
                CupertinoColors.systemTeal,
              ],
            ),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: Container(
              color: CupertinoColors.white.withValues(alpha: 0.1),
              child: FutureBuilder<WeatherData>(
                future: futureWeather,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final weather = snapshot.data!;
                    return CupertinoScrollbar(
                      child: ListView.builder(
                        itemCount: weather.times.length,
                        itemBuilder: (context, index) {
                          return CupertinoListTile(
                            title: Text(
                              'Waktu: ${weather.times[index]}',
                              style: const TextStyle(color: CupertinoColors.white),
                            ),
                            subtitle: Text(
                              'Suhu: ${weather.temperatures[index]} °C',
                              style: const TextStyle(color: CupertinoColors.white),
                            ),
                          );
                        },
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: CupertinoColors.white),
                      ),
                    );
                  }
                  return const Center(child: CupertinoActivityIndicator());
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WeatherData {
  final List<String> times;
  final List<double> temperatures;

  WeatherData({required this.times, required this.temperatures});
}
