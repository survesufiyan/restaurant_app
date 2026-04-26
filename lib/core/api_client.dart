import 'dart:convert';
import 'dart:io';
import 'app_config.dart';
import 'exception_handler.dart';

class ApiClient {
  final AppConfig config;
  final HttpClient _client = HttpClient();

  ApiClient({required this.config}) {
    _client.connectionTimeout = const Duration(seconds: 15);
  }

  Future<Map<String, dynamic>> searchRestaurants({
    String query = '',
    int page = 1,
  }) async {
    final url = '${config.baseUrl}/restaurant/search'
        '?lang=${config.lang}'
        '&storeCode=${config.storeCode}'
        '&page=$page'
        '&perPage=20'
        '&q=$query'
        '&categoryId='
        '&macroCategoryId='
        '&nearBy='
        '&sortBy=1'
        '&homeManagementId='
        '&latlng=${config.latlng}'
        '&userId=${config.userId}'
        '&calories=&carbs=&proteins=&fats=&isCheat=0';

    try {
      final req = await _client.postUrl(Uri.parse(url));
      _applyHeaders(req);
      req.write(jsonEncode({'categoryId': ''}));

      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode != 200) {
        throw ServerException(statusCode: res.statusCode, message: body);
      }

      return jsonDecode(body) as Map<String, dynamic>;
    } on ServerException {
      rethrow;
    } on SocketException {
      throw NetworkException('No internet connection.');
    } catch (e) {
      if (e is NetworkException || e is ParseException) rethrow;
      throw NetworkException('Something went wrong, please try again.');
    }
  }

  Future<Map<String, dynamic>> getRestaurantDetail(int id) async {
    final url = '${config.baseUrl}/restaurant/details'
        '?lang=${config.lang}'
        '&storeCode=${config.storeCode}'
        '&currencyCode=${config.currencyCode}'
        '&restaurantId=$id'
        '&userId=${config.userId}'
        '&latlng=${config.latlng}';

    try {
      final req = await _client.getUrl(Uri.parse(url));
      _applyHeaders(req);

      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode != 200) {
        throw ServerException(statusCode: res.statusCode, message: body);
      }

      return jsonDecode(body) as Map<String, dynamic>;
    } on ServerException {
      rethrow;
    } on SocketException {
      throw NetworkException('No internet connection.');
    } catch (e) {
      if (e is NetworkException) rethrow;
      throw NetworkException('Something went wrong, please try again.');
    }
  }

  void _applyHeaders(HttpClientRequest req) {
    config.headers.forEach((k, v) => req.headers.set(k, v));
  }

  void dispose() => _client.close();
}
