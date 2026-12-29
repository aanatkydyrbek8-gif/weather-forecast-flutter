# Weather Forecast

Flutter web weather interface. The initial view is sample data. Search a city to load live forecasts from Open-Meteo. Select the temperature to switch between Fahrenheit and Celsius. Scroll the forecast cards horizontally.

Run with Flutter installed:

```sh
flutter pub get
flutter run -d chrome
```

For a deployable static build, run `flutter build web`. Serve the contents of `build/web` with a static web server. Live searches require internet access.
