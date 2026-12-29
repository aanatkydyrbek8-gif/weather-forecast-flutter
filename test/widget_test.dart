import 'package:flutter_test/flutter_test.dart';
import 'package:weather_forecast/main.dart';

void main() {
  testWidgets('Weather forecast displays sample data', (tester) async {
    await tester.pumpWidget(const WeatherApp());
    expect(find.text('Weather Forecast'), findsOneWidget);
    expect(find.text('Murmansk, RU'), findsOneWidget);
    expect(find.text('14 °F'), findsOneWidget);
  });
}
