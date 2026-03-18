import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rate_model.dart';

class ApiService {
  static const String apiKey = 'fca_live_PjbptMNhcyxbxUui3xTiMs6MjKC1FnVQdRu03Fni';

  static Future<RateModel> fetchRate(String from, String to) async {
    final url = Uri.parse(
      'https://api.freecurrencyapi.com/v1/latest?apikey=$apiKey&base_currency=$from&currencies=$to',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      return RateModel.fromJson(jsonData, to);
    } else {
      throw Exception('Failed to load rate');
    }
  }
}