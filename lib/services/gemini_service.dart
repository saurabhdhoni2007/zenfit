import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey = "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";

  static Future<String> ask(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse("https://api.groq.com/openai/v1/chat/completions"),
        headers: {
          "Authorization": "Bearer $apiKey",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "openai/gpt-oss-120b",
          "temperature": 0.6,
          "max_completion_tokens": 300,
          "messages": [
            {
              "role": "system",
              "content":
                  "You are ZenFit AI Coach. You are an expert fitness, nutrition and wellness coach. Give practical, short and easy-to-understand answers using bullet points whenever appropriate."
            },
            {
              "role": "user",
              "content": prompt
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["choices"][0]["message"]["content"];
      } else {
        return "Error ${response.statusCode}\n${response.body}";
      }
    } catch (e) {
      return "Error: $e";
    }
  }
}