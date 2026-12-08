import 'dart:convert';
import 'dart:io';

Future<({int statusCode, String body})> fetchHttpGet(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 7);
  try {
    final request =
        await client.getUrl(uri).timeout(const Duration(seconds: 7));
    final response =
        await request.close().timeout(const Duration(seconds: 7));
    final body = await response.transform(utf8.decoder).join();
    return (statusCode: response.statusCode, body: body);
  } finally {
    client.close();
  }
}
