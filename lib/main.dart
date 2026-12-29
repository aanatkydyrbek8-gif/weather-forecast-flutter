import 'dart:convert';
import 'weather_request.dart';
import 'package:flutter/material.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xfff44336),
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.red, brightness: Brightness.dark)),
    home: const WeatherPage(),
  );
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});
  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final search = TextEditingController();
  String city = 'Murmansk, RU';
  double temp = 14, wind = 5, humidity = 20, rain = 3;
  String condition = 'LIGHT SNOW';
  DateTime date = DateTime.now();
  List<double> days = [6, 5, 22, 24, 19, 16, 12];
  List<DateTime> dates = List.generate(7, (i) => DateTime.now().add(Duration(days:i)));
  bool loading = false, sample = true;
  String? error;
  bool fahrenheit = true;

  String weather(int code) => code == 0 ? 'CLEAR SKY' : code <= 3 ? 'CLOUDY'
    : code <= 48 ? 'FOG' : code <= 57 ? 'DRIZZLE' : code <= 67 ? 'RAIN'
    : code <= 77 ? 'SNOW' : code <= 82 ? 'RAIN SHOWERS' : code <= 86 ? 'SNOW SHOWERS' : 'THUNDERSTORM';
  IconData icon(String value) => value.contains('SNOW') ? Icons.ac_unit
    : value.contains('RAIN') || value == 'DRIZZLE' ? Icons.grain
    : value.contains('CLOUD') || value == 'FOG' ? Icons.cloud
    : value.contains('THUNDER') ? Icons.thunderstorm : Icons.wb_sunny;
  String tempText(double f) => '${(fahrenheit ? f : (f-32)*5/9).round()} °${fahrenheit ? 'F' : 'C'}';
  String dayName(DateTime d) => ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'][d.weekday-1];
  String dateText(DateTime d) => '${dayName(d)}, ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.month-1]} ${d.day}, ${d.year}';
  Future<dynamic> getJson(String url) async {
    final response = await getWeatherResponse(url);
    return jsonDecode(response);
  }
  Future<void> findCity(String query) async {
    if (query.trim().isEmpty || loading) return;
    FocusScope.of(context).unfocus();
    setState(() { loading = true; error = null; });
    try {
      final geo = await getJson('https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeQueryComponent(query.trim())}&count=1&language=en&format=json');
      if (geo['results'] == null || geo['results'].isEmpty) throw Exception('City not found');
      final g = geo['results'][0];
      final w = await getJson('https://api.open-meteo.com/v1/forecast?latitude=${g['latitude']}&longitude=${g['longitude']}&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m&daily=temperature_2m_max,precipitation_probability_max&timezone=auto&forecast_days=7');
      final c = w['current'], daily = w['daily'];
      if (!mounted) return;
      setState(() {
        city = '${g['name']}, ${g['country_code'] ?? ''}';
        temp = (c['temperature_2m'] as num).toDouble()*9/5+32;
        wind = (c['wind_speed_10m'] as num).toDouble();
        humidity = (c['relative_humidity_2m'] as num).toDouble();
        rain = (daily['precipitation_probability_max'][0] as num).toDouble();
        condition = weather(c['weather_code']);
        date = DateTime.parse(c['time']);
        days = (daily['temperature_2m_max'] as List).map((v) => (v as num).toDouble()*9/5+32).toList();
        dates = (daily['time'] as List).map((v) => DateTime.parse(v)).toList();
        sample = false;
        search.clear();
      });
    } catch (_) {
      if (mounted) setState(() => error = 'City not found or network unavailable. Try again.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() { search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
      final mobile = constraints.maxWidth < 600;
      final width = mobile ? constraints.maxWidth : 560.0;
      return Center(child: SizedBox(width: width, child: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(children: [
            const Text('Weather Forecast', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            const SizedBox(height: 26),
            TextField(controller: search, onSubmitted: findCity, textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: 'Enter City Name', border: InputBorder.none,
                prefixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () => findCity(search.text)),
                suffixIcon: IconButton(tooltip: 'Search', icon: const Icon(Icons.arrow_forward), onPressed: () => findCity(search.text)))),
            if (loading) const LinearProgressIndicator(),
            if (error != null) Text(error!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 32),
            Text(city, textAlign: TextAlign.center, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w300)),
            const SizedBox(height: 8),
            Text(dateText(date), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w300)),
            const SizedBox(height: 42),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon(condition), size: 82),
              const SizedBox(width: 24),
              Column(children: [
                TextButton(onPressed: () => setState(() => fahrenheit = !fahrenheit),
                  child: Text(tempText(temp), style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w200, color: Colors.white))),
                Text(condition, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w300)),
              ])
            ]),
            const SizedBox(height: 54),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              metric(Icons.air, '${wind.round()}', 'km/hr'),
              metric(Icons.water_drop_outlined, '${rain.round()}', '% rain'),
              metric(Icons.water_outlined, '${humidity.round()}', '% humidity'),
            ]),
            const SizedBox(height: 48),
            const Text('7-DAY WEATHER FORECAST', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w300)),
            const SizedBox(height: 16),
            SizedBox(height: 124, child: ListView.separated(scrollDirection: Axis.horizontal,
              itemCount: days.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => Container(width: 164, color: const Color(0xffef7779),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(dayName(dates[i]), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w300)),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(tempText(days[i]), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w300)),
                    const SizedBox(width: 8), const Icon(Icons.wb_sunny, size: 30),
                  ])
                ])))),
            const SizedBox(height: 20),
            Text(sample ? 'Sample forecast · Search for live weather' : 'Weather data · Open-Meteo',
              style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ]))
      )));
    })),
  );

  Widget metric(IconData symbol, String value, String unit) => Column(children: [
    Icon(symbol, size: 30), const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w300)),
    Text(unit, style: const TextStyle(fontSize: 12)),
  ]);
}
