import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const _apiKey = '7ab91c88c2fc3465f083d41fc3750f60';

  Future<double> convert({
    required double amount,
    required String from,
    required String to,
  }) async {
    if (from == to) return amount;

    final uri = Uri.parse(
      'https://api.exchangerate.host/convert'
      '?access_key=$_apiKey'
      '&from=$from'
      '&to=$to'
      '&amount=$amount',
    );

    final response = await http.get(uri);

    final data = jsonDecode(response.body);

    if (data['success'] != true) {
      throw Exception(data['error']['info']);
    }

    return (data['result'] as num).toDouble();
  }
}
