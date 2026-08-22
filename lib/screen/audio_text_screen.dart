import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class AudioToTextScreen extends StatefulWidget {
  @override
  _AudioToTextScreenState createState() => _AudioToTextScreenState();
}

class _AudioToTextScreenState extends State<AudioToTextScreen> {
  final  record = AudioRecorder();
  
  String _transcript = '';
  bool _isLoading = false;

  Future<void> recordAndSend() async {
    final hasPermission = await record.hasPermission();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Microphone permission not granted')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _transcript = '';
    });

    final dir = await getTemporaryDirectory();
    final path = "${dir.path}/recorded_audio.wav";

    await record.start(
      RecordConfig(
        encoder: AudioEncoder.wav,   // WAV output (Google STT supports LINEAR16 PCM)
        sampleRate: 16000,           // 16kHz sample rate (required for speech APIs)
        numChannels: 1,              // Mono audio
        bitRate: 128000,             // Bitrate in bits per second (WAV ignores this, but safe to set)

      ),
      path: path,


    );

    await Future.delayed(Duration(seconds: 5));
    await record.stop();

    File audioFile = File(path);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://stt-server-ldow.onrender.com/stt',
        ), // Use your IP on real device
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
        setState(() => _transcript = data['transcript'] ?? 'No transcript');
      } else {
        setState(() => _transcript = 'Error: ${response.body}');
      }
    } catch (e) {
      setState(() => _transcript = 'Failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Speech to Text')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _isLoading ? null : recordAndSend,
              child: Text(_isLoading ? 'Listening...' : 'Record & Transcribe'),
            ),
            const SizedBox(height: 20),
            Text(_transcript, style: TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
