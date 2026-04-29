import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  static const _apiKey = '50beb87a802580bf635ee62bb1b92a24';
  static const _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Map<String, dynamic>> getCurrentWeather(String city) async {
    final url =
        '$_baseUrl/weather?q=$city&appid=$_apiKey&units=metric';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Weather API failed');
    }

    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getForecast(String city) async {
    final url =
        '$_baseUrl/forecast?q=$city&appid=$_apiKey&units=metric';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Forecast API failed');
    }

    return jsonDecode(response.body)['list'];
  }
}
