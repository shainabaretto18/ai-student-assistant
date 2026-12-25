import 'dart:convert';

import 'package:http/http.dart' as http;

class AiService {
  AiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _url = 'https://openrouter.ai/api/v1/chat/completions';

  /// Returns the answer piece by piece as the model writes it.
  Stream<String> streamMessage(
      String message, {
        List<Map<String, String>>? context,
      }) async* {
    const apiKey = String.fromEnvironment('API_KEY');
    final messages = <Map<String, String>>[
      const {
        'role': 'system',
        'content': 'You are an accurate, helpful AI Student Assistant. Answer '
            'every part of the question directly and correctly. Use short '
            'headings or numbered points when useful. If something is unclear, '
            'ask. Reply in plain text without markdown symbols like ** or #.',
      },
      ...?context,
      {'role': 'user', 'content': message},
    ];

    final request = http.Request('POST', Uri.parse(_url))
      ..headers.addAll({
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'http://localhost',
        'X-Title': 'AI Student Assistant',
      })
      ..body = jsonEncode({
        // Tried in order: the next one is used if a model is unavailable.
        'models': [
          'google/gemma-4-31b-it:free',
          'nvidia/nemotron-3.5-lightning:free',
          'openrouter/free',
        ],
        'messages': messages,
        'temperature': 0.3,
        'stream': true,
      });
    final response = await _client.send(request);

    if (response.statusCode != 200) {
      print('STATUS: ${response.statusCode}');
      throw AiException('AI request failed: ${response.statusCode}');
    }

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());
    await for (final line in lines) {
      if (!line.startsWith('data: ')) continue;
      final data = line.substring(6);
      if (data == '[DONE]') break;
      final json = jsonDecode(data) as Map<String, dynamic>;
      if (json['error'] != null) {
        throw const AiException('The AI stopped. Please retry.');
      }
      final choices = json['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) continue;
      final text = choices.first['delta']?['content'] as String?;
      if (text != null && text.isNotEmpty) yield text;
    }
  }
}

/// Describes an AI request failure that can be shown to the student.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}