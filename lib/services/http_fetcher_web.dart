// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

Future<({int statusCode, String body})> fetchHttpGet(Uri uri) async {
  final request = await html.HttpRequest.request(
    uri.toString(),
    method: 'GET',
  ).timeout(const Duration(seconds: 7));

  return (
    statusCode: request.status ?? 200,
    body: request.responseText ?? '',
  );
}
