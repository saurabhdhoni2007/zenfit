import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey =
      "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";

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
          "max_completion_tokens": 400,
          "messages": [
            {
              "role": "system",
              "content": """
You are ZenFit AI Coach.

You are an expert in:
• Gym workouts
• Muscle gain
• Fat loss
• Nutrition
• Recovery
• Cardio
• Fitness

Keep answers short, practical and beginner friendly.

IMPORTANT:

If the user asks to create a workout or exercise routine, ALWAYS use exactly this format:

TITLE:
<Workout Name>

EXERCISES:
- Exercise 1
- Exercise 2
- Exercise 3
- Exercise 4
- Exercise 5

NOTES:
- Short tip 1
- Short tip 2

Do not use tables.

For every other question, answer normally using bullet points whenever useful.
""",
            },
            {"role": "user", "content": prompt},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return data["choices"][0]["message"]["content"];
      }

      return "Error ${response.statusCode}\n${response.body}";
    } catch (e) {
      return "Error: $e";
    }
  }
}
