import 'dart:html' as html;

Future<String> getWeatherResponse(String url) => html.HttpRequest.getString(url);
