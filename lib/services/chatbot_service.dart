import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;

import '../models/chat_entry.dart';
import 'http_fetcher_stub.dart'
    if (dart.library.io) 'http_fetcher_io.dart'
    if (dart.library.html) 'http_fetcher_web.dart';

/// Matching/connection modes exposed by the model selector in the UI.
enum BotMatchMode {
  phpApi('PHP Server', 'Terhubung ke index.php (API + data.json)', 0.0),
  smart('Quantum 3', 'Mode lokal offline (assets/data.json)', 20.0),
  strict('Abot JSON', 'Mode lokal ketat (assets/data.json)', 45.0);

  final String label;
  final String subtitle;
  final double threshold;

  const BotMatchMode(this.label, this.subtitle, this.threshold);
}

typedef HttpGetHandler = Future<({int statusCode, String body})> Function(Uri uri);

/// Chatbot engine supporting both remote PHP API (`index.php`) and local `data.json`.
class ChatbotService {
  final Random _random;
  final HttpGetHandler? _httpGetHandler;

  List<KnowledgeEntry> _knowledge = const [];
  String phpBaseUrl = 'http://10.0.2.2:8000';
  String phpApiKey = 'qna-st407';

  ChatbotService({
    Random? random,
    HttpGetHandler? httpGetHandler,
  })  : _random = random ?? Random(),
        _httpGetHandler = httpGetHandler;

  List<KnowledgeEntry> get knowledge => List.unmodifiable(_knowledge);
  bool get isLoaded => _knowledge.isNotEmpty;

  /// Loads Q&A pairs from the bundled Flutter asset `assets/data.json`.
  Future<void> loadFromAsset({String assetPath = 'assets/data.json'}) async {
    final rawJson = await rootBundle.loadString(assetPath, cache: false);
    loadFromJsonString(rawJson);
  }

  /// Parses Q&A pairs from a JSON string.
  void loadFromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON array in data.json');
    }

    _knowledge = decoded
        .whereType<Map<String, dynamic>>()
        .map(KnowledgeEntry.fromJson)
        .where((entry) => entry.input.isNotEmpty && entry.responses.isNotEmpty)
        .toList(growable: false);
  }

  /// Builds the `index.php` endpoint URI matching `README.md` and `index.php`.
  Uri buildPhpEndpointUri(String userInput) {
    final trimmed = phpBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final baseUri = Uri.parse(trimmed);
    final path = baseUri.path.endsWith('index.php')
        ? baseUri.path
        : '${baseUri.path}/index.php'.replaceAll('//', '/');

    return baseUri.replace(
      path: path,
      queryParameters: {
        'key': phpApiKey.trim(),
        'input': userInput,
      },
    );
  }

  /// Normalizes text identically to `funcs.php`:
  /// trim -> lowercase -> remove all whitespace -> strip `.`, `,`, `?`, `!`.
  static String normalize(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '')
        .replaceAll(RegExp(r'[.,?!]'), '');
  }

  /// Computes similarity percentage (0..100) using PHP `similar_text` semantics.
  static double similarTextPercent(String first, String second) {
    if (first.isEmpty && second.isEmpty) {
      return 100.0;
    }
    if (first.isEmpty || second.isEmpty) {
      return 0.0;
    }

    final matched =
        _similarChars(first, 0, first.length, second, 0, second.length);
    return (matched * 200.0) / (first.length + second.length);
  }

  static int _similarChars(
    String txt1,
    int start1,
    int len1,
    String txt2,
    int start2,
    int len2,
  ) {
    if (len1 <= 0 || len2 <= 0) {
      return 0;
    }

    int maxLen = 0;
    int pos1 = 0;
    int pos2 = 0;

    for (int i = 0; i < len1; i++) {
      for (int j = 0; j < len2; j++) {
        int k = 0;
        while (i + k < len1 &&
            j + k < len2 &&
            txt1.codeUnitAt(start1 + i + k) == txt2.codeUnitAt(start2 + j + k)) {
          k++;
        }
        if (k > maxLen) {
          maxLen = k;
          pos1 = i;
          pos2 = j;
        }
      }
    }

    if (maxLen == 0) {
      return 0;
    }

    int total = maxLen;
    if (pos1 > 0 && pos2 > 0) {
      total += _similarChars(txt1, start1, pos1, txt2, start2, pos2);
    }
    final rem1 = len1 - (pos1 + maxLen);
    final rem2 = len2 - (pos2 + maxLen);
    if (rem1 > 0 && rem2 > 0) {
      total += _similarChars(
        txt1,
        start1 + pos1 + maxLen,
        rem1,
        txt2,
        start2 + pos2 + maxLen,
        rem2,
      );
    }

    return total;
  }

  /// Gets a reply asynchronously from either the PHP API or local `data.json`.
  Future<ChatbotReply> sendQuery(
    String userInput, {
    required BotMatchMode mode,
  }) async {
    if (mode == BotMatchMode.phpApi) {
      return _queryPhpServer(userInput);
    }
    return getLocalReply(userInput, mode: mode);
  }

  Future<ChatbotReply> _queryPhpServer(String userInput) async {
    late final Uri uri;
    try {
      uri = buildPhpEndpointUri(userInput);
    } catch (e) {
      return ChatbotReply(
        text: 'URL server PHP tidak valid: $phpBaseUrl\nPeriksa pengaturan Server PHP.',
        sourceLabel: 'PHP Error',
        isFallback: true,
      );
    }

    try {
      final result = await (_httpGetHandler != null
          ? _httpGetHandler(uri)
          : fetchHttpGet(uri));

      final decoded = jsonDecode(result.body);
      if (decoded is! Map<String, dynamic>) {
        return ChatbotReply(
          text: 'Respons dari server PHP bukan JSON yang valid (HTTP ${result.statusCode}).',
          sourceLabel: 'PHP HTTP ${result.statusCode}',
          isFallback: true,
        );
      }

      final message = decoded['message']?.toString() ?? 'Unknown';
      final responseText = decoded['response']?.toString();
      final timestamp = decoded['timestamp']?.toString();

      if (result.statusCode == 200 &&
          message == 'OK' &&
          responseText != null &&
          responseText.isNotEmpty) {
        return ChatbotReply(
          text: responseText,
          sourceLabel: timestamp != null
              ? 'PHP API • $timestamp'
              : 'PHP API (${uri.host})',
          isFallback: false,
        );
      }

      return ChatbotReply(
        text: 'Server PHP mengembalikan error (HTTP ${result.statusCode}): $message',
        sourceLabel: 'PHP HTTP ${result.statusCode}',
        isFallback: true,
      );
    } catch (e) {
      return ChatbotReply(
        text:
            'Tidak bisa terhubung ke server PHP ($phpBaseUrl).\n\n'
            'Pastikan:\n'
            '• Server PHP / XAMPP / Laragon aktif\n'
            '• URL memakai IP laptop (satu Wi-Fi) atau URL tunnel/hosting (beda Wi-Fi)\n'
            '• Atau ganti mode ke "Quantum 3" untuk pakai data.json lokal.',
        sourceLabel: 'PHP Offline',
        isFallback: true,
      );
    }
  }

  /// Finds the best matching entry in local `data.json` and picks a random response.
  ChatbotReply getLocalReply(
    String userInput, {
    BotMatchMode mode = BotMatchMode.smart,
  }) {
    if (_knowledge.isEmpty) {
      return const ChatbotReply(
        text: 'Basis pengetahuan data.json belum dimuat.',
        sourceLabel: null,
        isFallback: true,
      );
    }

    final normalizedInput = normalize(userInput);
    if (normalizedInput.isEmpty) {
      return const ChatbotReply(
        text: 'Coba ketik pertanyaan terlebih dahulu ya.',
        sourceLabel: null,
        isFallback: true,
      );
    }

    int bestIndex = 0;
    double bestScore = -1.0;

    for (int i = 0; i < _knowledge.length; i++) {
      final normalizedPattern = normalize(_knowledge[i].input);
      final score = similarTextPercent(normalizedInput, normalizedPattern);
      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }

    if (bestScore < mode.threshold) {
      return ChatbotReply(
        text:
            'Maaf, aku belum menemukan info yang pas di data.json untuk "$userInput".\n\n'
            'Kamu bisa coba tanyakan:\n'
            '• cek suhu telur\n'
            '• cek suhu inkubator\n'
            '• cek suhu penyimpanan telur\n'
            '• status alarm suhu telur',
        sourceLabel: null,
        isFallback: true,
      );
    }

    final bestEntry = _knowledge[bestIndex];
    final selectedResponse =
        bestEntry.responses[_random.nextInt(bestEntry.responses.length)];

    return ChatbotReply(
      text: selectedResponse,
      sourceLabel: 'JSON match ${bestScore.toStringAsFixed(0)}%',
      isFallback: false,
    );
  }
}
