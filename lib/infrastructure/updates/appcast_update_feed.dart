import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_updates.dart';
import 'appcast_parser.dart';

/// Reads [appcastUrl]: a plain GET with no identifiers, cookies or query.
/// The host sees only the request itself (IP address, user agent).
class AppcastUpdateFeed implements UpdateFeed {
  AppcastUpdateFeed({
    Uri? url,
    http.Client Function()? clientFactory,
    this.timeout = const Duration(seconds: 20),
  }) : _url = url ?? appcastUrl,
       _clientFactory = clientFactory ?? http.Client.new;

  final Uri _url;
  final http.Client Function() _clientFactory;
  final Duration timeout;

  @override
  Future<List<AppRelease>> releases(UpdateOs os) async {
    final client = _clientFactory();
    try {
      final response = await client.get(_url).timeout(timeout);
      if (response.statusCode != 200) {
        throw http.ClientException(
          'Update feed answered ${response.statusCode}',
          _url,
        );
      }
      return parseAppcast(utf8.decode(response.bodyBytes), os);
    } finally {
      client.close();
    }
  }
}
