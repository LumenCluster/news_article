import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsReader extends StatefulWidget {
  final String title;
  final String content;

  const TtsReader({super.key, required this.title, required this.content});

  @override
  State<TtsReader> createState() => _TtsReaderState();
}

class _TtsReaderState extends State<TtsReader> {
  final FlutterTts flutterTts = FlutterTts();

  String? fullText;
  int lastCharIndex = 0;
  bool isPlaying = false;
  bool isPaused = false;

  @override
  void initState() {
    super.initState();
    fullText = _buildFullText(widget.title, widget.content);
    _initTtsHandlers();
  }

  String _buildFullText(String title, String content) {
    return "$title. $content";
  }

  void _initTtsHandlers() {
    flutterTts.setProgressHandler((text, start, end, word) {
      lastCharIndex = start; // save the character position
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        isPlaying = false;
        isPaused = false;
        lastCharIndex = 0;
      });
    });
  }

  Future<void> _playFromIndex(int startIndex) async {
    if (fullText == null || fullText!.isEmpty) return;

    final remaining = fullText!.substring(startIndex);
    await flutterTts.speak(remaining);
    setState(() {
      isPlaying = true;
      isPaused = false;
    });
  }

  Future<void> _pauseSpeaking() async {
    // Save progress before stopping
    int indexToSave = lastCharIndex;

    // Android doesn't support pause — fallback to stop
    try {
      await flutterTts.pause();
    } catch (_) {
      await flutterTts.stop();
    }

    setState(() {
      lastCharIndex = indexToSave;
      isPlaying = false;
      isPaused = true;
    });
  }

  Future<void> _resumeSpeaking() async {
    await flutterTts.stop(); // ensure no overlapping speech
    await Future.delayed(const Duration(milliseconds: 50));
    await _playFromIndex(lastCharIndex);
  }

  Future<void> _startSpeaking() async {
    lastCharIndex = 0;
    await flutterTts.stop();
    await _playFromIndex(0);
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("TTS Pause & Resume")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: isPlaying
                  ? _pauseSpeaking
                  : isPaused
                  ? _resumeSpeaking
                  : _startSpeaking,
              child: Text(
                isPlaying
                    ? "Pause"
                    : isPaused
                    ? "Resume"
                    : "Play",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
