import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  GenerativeModel? _model;

  GenerativeModel get model {
    _model ??= GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
    );
    return _model!;
  }

  /// Used by the Doubt Board: generates an instant suggested answer
  /// as soon as a message is marked as a doubt.
  Future<String> getDoubtAnswer(String doubtText, String subject) async {
    try {
      final prompt = '''
You are a helpful study assistant for $subject students.
Answer this doubt clearly and concisely in simple language, in a few sentences:
$doubtText
''';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? "Sorry, I couldn't generate an answer.";
    } catch (e) {
      return "AI is unavailable right now. Please check your API key or try again later.";
    }
  }

  /// Used by StudyBot: a dedicated AI chat contact available to every user.
  Future<String> chatWithBot(String userMessage, List<String> recentHistory) async {
    try {
      final prompt = '''
You are StudyBot, a friendly study assistant inside the ChatNest app.
Recent conversation context: ${recentHistory.join(" | ")}
Student's new message: $userMessage
Reply helpfully and briefly.
''';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? "Sorry, I couldn't understand that.";
    } catch (e) {
      return "StudyBot is unavailable right now. Please check your API key or try again later.";
    }
  }
}
