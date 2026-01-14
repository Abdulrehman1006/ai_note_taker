import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/config.dart';

class AIService {
  late final GenerativeModel _model;

  AIService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: AppConfig.geminiApiKey,
    );
  }

  Future<String?> generateNotes({
    List<String>? audioPaths,
    List<String>? imagePaths,
    String prompt = "Create detailed lecture notes from this recording and these images. Organize them with clear headings and bullet points.",
  }) async {
    if (AppConfig.geminiApiKey == "https://jsonplaceholder.typicode.com/comments/500") {
      return "Error: API Key not configured. Please set your Gemini API Key in lib/core/config.dart";
    }

    try {
      final contentParts = <Part>[];
      
      contentParts.add(TextPart(prompt));

      if (imagePaths != null) {
        for (var path in imagePaths) {
          final bytes = await File(path).readAsBytes();
          contentParts.add(DataPart('image/jpeg', bytes));
        }
      }

      if (audioPaths != null) {
        for (var path in audioPaths) {
          final bytes = await File(path).readAsBytes();
          // Gemini supports various audio formats. 
          // ensure the recorded format matches. content-type mostly serves as hint.
          contentParts.add(DataPart('audio/mp4a', bytes)); 
        }
      }

      final content = Content.multi(contentParts);
      final response = await _model.generateContent([content]);
      
      return response.text;
    } catch (e) {
      return "Error generating notes: $e";
    }
  }
}
