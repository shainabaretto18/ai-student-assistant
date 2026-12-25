import 'dart:convert';

import 'package:http/http.dart' as http;

class AiService {
  AiService({
    http.Client ? client
}): _client=client ?? http.Client();
  final http.Client _client;

  static const String _url= 'https://openrouter.ai/api/v1/chat/completions';

  Future<String> sendMessage(
      String message, {
        List<Map<String, String>>? context,
      }) async {
    const apikey= String.fromEnvironment('API_KEY');
    final messages= <Map<String,String>>[
      const {
      'role':'system',
        'content':'You are a helpful, encouraging Ai student assistant. explain concepts clearly with example',

      },
      ...?context,
      {'role':'user','content':message}
    ];
    final response=await _client.post(
      Uri.parse(_url),
      headers:{
        'Authorization':'Bearer $apikey',
        'Content-Type':'application/json',
        'HTTP-Referer':'http://localhost',
        'X-Title':'AI Student Assistant'
      },
      body:jsonEncode({
        'model':'openrouter/free',
        'messages':messages,
        'temperature':0.7
          }),

    );
    if(response.statusCode!=200){
      print('STATUS: ${response.statusCode} ${response.body}');
      throw AiException("AI request failed: ${response.statusCode}");
    }
    final jsonResponse= jsonDecode(response.body) as Map<String,dynamic>;
    final choices=jsonResponse['choices'] as List<dynamic>?;
    if(choices==null || choices.isEmpty){
      throw AiException("No Response");
    }
    final content=(choices.first["message"] as Map<String,dynamic>)['content'];
    final text=content?.toString().trim();

    if(text==null || text.isEmpty){
      throw AiException("Empty Response");
    }
    return text;
  }
}

/// Describes an AI request failure that can be shown to the student.
class AiException implements Exception {
  const AiException(this.message);

  final String message;

  @override
  String toString() => message;
}