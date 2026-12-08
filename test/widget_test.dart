import 'dart:convert';
import 'dart:math';

import 'package:abot_mobile/screens/chat_screen.dart';
import 'package:abot_mobile/services/chatbot_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _sampleJson = '''
[
  {
    "input": "halo",
    "response": ["Halo! Ada yang bisa aku bantu?", "Hai!"]
  },
  {
    "input": "cek suhu telur",
    "response": ["Suhu inkubator saat ini 37,6°C dengan kelembapan 58%."]
  }
]
''';

void main() {
  group('ChatbotService local JSON', () {
    test('normalize mirrors funcs.php whitespace and punctuation removal', () {
      expect(ChatbotService.normalize(' Halo, apa kabar? '), 'haloapakabar');
      expect(ChatbotService.normalize('Cek. Suhu!'), 'ceksuhu');
    });

    test('matches JSON input and picks a response from data.json', () {
      final service = ChatbotService(random: Random(0));
      service.loadFromJsonString(_sampleJson);

      final reply = service.getLocalReply('Halo!');
      expect(reply.isFallback, isFalse);
      expect(reply.sourceLabel, contains('JSON match'));
      expect(
        ['Halo! Ada yang bisa aku bantu?', 'Hai!'],
        contains(reply.text),
      );
    });

    test('returns fallback when input has very low similarity', () {
      final service = ChatbotService(random: Random(0));
      service.loadFromJsonString(_sampleJson);

      final reply = service.getLocalReply('zzzzqxwy12345');
      expect(reply.isFallback, isTrue);
    });
  });

  group('ChatbotService PHP API', () {
    test('builds index.php URI with key and input parameters', () {
      final service = ChatbotService()
        ..phpBaseUrl = 'http://192.168.1.10/abot/'
        ..phpApiKey = 'qna-st407';

      final uri = service.buildPhpEndpointUri('cek suhu telur');
      expect(uri.scheme, 'http');
      expect(uri.host, '192.168.1.10');
      expect(uri.path, '/abot/index.php');
      expect(uri.queryParameters['key'], 'qna-st407');
      expect(uri.queryParameters['input'], 'cek suhu telur');
    });

    test('parses valid 200 OK JSON response from index.php', () async {
      final service = ChatbotService(
        httpGetHandler: (uri) async {
          expect(uri.queryParameters['key'], 'qna-st407');
          expect(uri.queryParameters['input'], 'cek suhu telur');
          return (
            statusCode: 200,
            body: jsonEncode({
              'timestamp': '2026-12-08 22:20:00',
              'message': 'OK',
              'input': 'cek suhu telur',
              'response': 'Suhu inkubator 37,6°C dan penyimpanan 14°C.',
            }),
          );
        },
      );

      final reply =
          await service.sendQuery('cek suhu telur', mode: BotMatchMode.phpApi);
      expect(reply.isFallback, isFalse);
      expect(reply.text, 'Suhu inkubator 37,6°C dan penyimpanan 14°C.');
      expect(reply.sourceLabel, 'PHP API • 2026-12-08 22:20:00');
    });

    test('handles 401 invalid API key error cleanly', () async {
      final service = ChatbotService(
        httpGetHandler: (_) async => (
          statusCode: 401,
          body: jsonEncode({
            'timestamp': '2026-12-08 22:20:00',
            'message': 'API Key is not valid.',
            'input': null,
            'response': null,
          }),
        ),
      );

      final reply = await service.sendQuery('halo', mode: BotMatchMode.phpApi);
      expect(reply.isFallback, isTrue);
      expect(reply.text, contains('API Key is not valid.'));
    });
  });

  group('ChatScreen UI', () {
    testWidgets('renders egg monitor greeting state and replies from JSON',
        (tester) async {
      final service = ChatbotService(random: Random(0));
      service.loadFromJsonString(_sampleJson);

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(service: service),
        ),
      );
      await tester.pump();

      expect(find.text('Tanya kondisi suhu telur...'), findsOneWidget);
      expect(find.text('Quantum 3'), findsOneWidget);
      expect(find.text('Pemantauan Suhu Telur & Inkubator'), findsOneWidget);
      expect(find.text('37,6°C'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'cek suhu telur');
      await tester.pump();

      await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('cek suhu telur'), findsOneWidget);
      expect(
        find.text('Suhu inkubator saat ini 37,6°C dengan kelembapan 58%.'),
        findsOneWidget,
      );
    });

    testWidgets('loads bundled assets/data.json cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ChatScreen(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'cek suhu inkubator');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('cek suhu inkubator'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    });
  });
}
