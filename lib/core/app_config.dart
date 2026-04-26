import 'package:flutter/material.dart';

class AppConfig {
  final String baseUrl = 'https://dev-api.livelongfit.com/api/v2';
  final String userId = '1f60cddc-ae03-4430-b8d7-deb6bf63846c';
  final String latlng = '29.3800453,47.9744896';
  final String storeCode = 'KW';
  final String lang = 'en';
  final String currencyCode = 'KD';

  static const _auth =
      'Y8FyZBClwGhrOYaq1sOi5Kr+vqgI9ZUlRWuqzVaqljqSzejGXrxD158TZ0fSbJWbugCpYXu8w6P'
      'eRSpZjgZJ+Vur1B0ktJDByxpgVdweAJ+4CO1YQ5DltkgFjk+TmgmTmFNc/IwFAVGBtu2kCeWV'
      'ZUf7t5A/dKkQUdCBdfkJaVkYHQRbM+ekxvpVLWsrBp8wLsM12O2UJiy01EMd7MlUUyErdT9K9'
      '+047LTgMTZXs5fiKkPP1GJKx7BjAjMIIF7Mf3k1Z6BQZ0bv/+orMLaGYbpoRvClPdEpRV23pZfe'
      'TqE=';

  Map<String, String> get headers => {
        'Accept': 'application/json',
        'Accept-Charset': 'UTF-8',
        'Content-Type': 'application/json',
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:127.0) Gecko/20100101 Firefox/127.0',
        'auth': _auth,
        'sessiontoken': '',
      };
}

class AppConfigProvider extends InheritedWidget {
  final AppConfig config;

  const AppConfigProvider({
    super.key,
    required this.config,
    required super.child,
  });

  static AppConfigProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppConfigProvider>();
  }

  @override
  bool updateShouldNotify(AppConfigProvider oldWidget) => false;
}
