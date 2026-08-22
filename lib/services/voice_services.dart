import 'dart:convert';
import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class VoiceServices {
  final FlutterTts tts = FlutterTts();
  final record = AudioRecorder();
  final String geminiKey = "AIzaSyCYtlNpLCsSyUGW2ik9ofrpiJMwaClRO_0";

  List<Map<String, String>> conversation = [];

  Future<String?> init() async {
    // -------------------------------
    // QUESTION 1 (System to User)
    // -------------------------------
    String q1 = "Hello admin, which sketch do you want to draw today?";
    await speak(q1);
    String a1 = await _speechToText();
    conversation.add({"role": "system", "text": q1});
    conversation.add({"role": "user", "text": a1});

    // -------------------------------
    // QUESTION 2 (Gemini generates)
    // -------------------------------
    String q2 = await askGeminiForNextQuestion();
    await speak(q2);
    String a2 = await _speechToText();
    conversation.add({"role": "system", "text": q2});
    conversation.add({"role": "user", "text": a2});

    // -------------------------------
    // QUESTION 3 (Gemini generates)
    // -------------------------------
    String q3 = await askGeminiForNextQuestion();
    await speak(q3);
    String a3 = await _speechToText();
    conversation.add({"role": "system", "text": q3});
    conversation.add({"role": "user", "text": a3});

    // -------------------------------
    // FINAL FACE DESCRIPTION
    // -------------------------------
    await speak("Generating detailed description...");
    String finalDesc = await askGeminiForDetailedDescription();
    print("Final Face Description:\n$finalDesc");
    await speak("Description ready. Check on screen or continue.");
    return finalDesc;
  }

  Future<void> speak(String text) async {
    await tts.setLanguage("en-US");
    await tts.setSpeechRate(0.5);
    await tts.setPitch(1.0);
    await tts.awaitSpeakCompletion(true);
    await tts.speak(text);
  }

  Future<String> _speechToText() async {
    final dir = await getTemporaryDirectory();
    final path = "${dir.path}/recorded_audio.wav";

    await record.start(
      RecordConfig(
        encoder:
            AudioEncoder.wav, // WAV output (Google STT supports LINEAR16 PCM)
        sampleRate: 16000, // 16kHz sample rate (required for speech APIs)
        numChannels: 1, // Mono audio
        bitRate:
            128000, // Bitrate in bits per second (WAV ignores this, but safe to set)
      ),
      path: path,
    );

    await Future.delayed(Duration(seconds: 10));
    await record.stop();

    File audioFile = File(path);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://stt-server-ldow.onrender.com/stt'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          audioFile.path,
          contentType: MediaType.parse(
            lookupMimeType(audioFile.path) ?? 'audio/wav',
          ),
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data['transcript']);
        return data['transcript'] ?? 'No transcript';
      } else {
        return 'Error: ${response.body}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<String> askGeminiForNextQuestion() async {
    final prompt = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  "Continue this conversation as a smart assistant to ask the next important question for generating a sketch of a face:\n" +
                  formatConversation(),
            },
          ],
        },
      ],
    };

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$geminiKey',
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(prompt),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text']
          .replaceAll("```", "")
          .trim();
    } else {
      throw Exception("Gemini question error: ${response.body}");
    }
  }

  Future<String> askGeminiForDetailedDescription() async {
    final prompt = {
      "contents": [
        {
          "parts": [
            {
              "text":
                  "Generate a highly detailed natural-language face sketch description of a criminal based on the following conversation:\n\n${formatConversation()}\n\nRespond in plain English only — no JSON, no formatting, just a paragraph.",
            },
          ],
        },
      ],
    };

    final response = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$geminiKey',
      ),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(prompt),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print(data);
      return data['candidates'][0]['content']['parts'][0]['text']
          .replaceAll("```json", "")
          .replaceAll("```", "")
          .trim();
    } else {
      throw Exception("Gemini final description error: ${response.body}");
    }
  }

  String formatConversation() {
    return conversation
        .map((m) => "${m['role']!.toUpperCase()}: ${m['text']}")
        .join("\n");
  }
}
