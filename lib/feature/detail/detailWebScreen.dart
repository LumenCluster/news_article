import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:linkify/linkify.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:html/parser.dart' as html_parser;
import '../../data/models/detail_technology.dart';
import '../../data/repository/detail_technology_repository.dart';
import '../bookmark/provider/bookmark_provider.dart';

class DetailWebTechPage extends StatefulWidget {
  final int articleId;

  const DetailWebTechPage({super.key, required this.articleId});

  @override
  State<DetailWebTechPage> createState() => _DetailWebTechPageState();
}

class _DetailWebTechPageState extends State<DetailWebTechPage> {
  late Future<DetailTech> _futureArticle;
  late FlutterTts flutterTts;

  bool isPlaying = false;
  bool isPaused = false;

  List<String> _chunks = [];
  int _currentChunkIndex = 0;

  @override
  void initState() {
    super.initState();
    _futureArticle = DetailTechnologyRepository().getTechnologyById(
      widget.articleId,
    );
    _initTts();
    _loadProgress();
  }

  Future<void> _initTts() async {
    flutterTts = FlutterTts();
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);
    await flutterTts.awaitSpeakCompletion(true);

    if (Platform.isIOS) {
      await flutterTts.setSharedInstance(true);
      await flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
        ],
        IosTextToSpeechAudioMode.defaultMode,
      );
    }

    flutterTts.setStartHandler(() {
      setState(() => isPlaying = true);
    });

    flutterTts.setCompletionHandler(() {
      // We let _speakChunks handle final completion
    });

    flutterTts.setErrorHandler((msg) {
      debugPrint("[TTS] Error: $msg");
      setState(() => isPlaying = false);
    });
  }

  String _cleanHtml(String input) {
    final doc = html_parser.parse(input);
    return doc.body?.text ?? input;
  }

  List<String> _prepareChunks(String text) {
    final clean = _cleanHtml(text).replaceAll(RegExp(r'\s+'), ' ').trim();
    final sentences = clean.split(RegExp(r'(?<=[.!?])\s+'));
    return sentences.where((s) => s.trim().isNotEmpty).toList();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'tts_article_${widget.articleId}_chunk',
      _currentChunkIndex,
    );
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _currentChunkIndex =
        prefs.getInt('tts_article_${widget.articleId}_chunk') ?? 0;
  }

  Future<void> _toggleTts(String title, String content) async {
    if (isPlaying && !isPaused) {
      // Pause
      await flutterTts.stop();
      await _saveProgress();
      setState(() => isPaused = true);
      return;
    }

    if (isPlaying && isPaused) {
      // Resume
      setState(() => isPaused = false);
      await _speakChunks(fromIndex: _currentChunkIndex);
      return;
    }

    // First time play
    final combinedText = "${_cleanHtml(title)}. ${_cleanHtml(content)}";
    _chunks = _prepareChunks(combinedText);
    if (_chunks.isEmpty) return;

    setState(() {
      isPlaying = true;
      isPaused = false;
    });

    await _speakChunks(fromIndex: _currentChunkIndex);
  }

  Future<void> _speakChunks({required int fromIndex}) async {
    for (int i = fromIndex; i < _chunks.length; i++) {
      if (isPaused) break;

      _currentChunkIndex = i;
      await _saveProgress();

      await flutterTts.speak(_chunks[i]);
      await Future.delayed(const Duration(milliseconds: 500));

      if (!isPlaying || isPaused) break;
    }

    if (!isPaused) {
      setState(() {
        isPlaying = false;
        _currentChunkIndex = 0;
      });
      await _saveProgress();
    }
  }

  @override
  void dispose() {
    _saveProgress();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<DetailTech>(
        future: _futureArticle,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No article found'));
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(
            article.id,
          );

          return SafeArea(
            child: Stack(
              children: [
                ScrollConfiguration(
                  behavior: const ScrollBehavior().copyWith(scrollbars: true),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 18),

                        Center(
                          child: CachedNetworkImage(
                            imageUrl: article.imageUrl,
                            height: 300,
                            width: 320,
                            fit: BoxFit.cover,
                            errorWidget:
                                (context, url, error) => Image.asset(
                                  'assets/images/entertain.png',
                                  height: 300,
                                  width: 320,
                                  fit: BoxFit.cover,
                                ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          article.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircleAvatar(
                              radius: 10,
                              backgroundColor: Colors.black,
                              child: Icon(
                                Icons.person,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "By ${article.author}",
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _formatDate(
                                DateTime.fromMillisecondsSinceEpoch(
                                  article.createdAt,
                                ),
                              ),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              '• 2 min read',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ElevatedButton.icon(
                              onPressed:
                                  article.content.trim().isNotEmpty
                                      ? () => _toggleTts(
                                        article.title,
                                        article.content,
                                      )
                                      : null,
                              icon: Icon(
                                isPlaying
                                    ? (isPaused
                                        ? Icons.play_arrow
                                        : Icons.pause)
                                    : Icons.volume_up,
                                size: 14,
                              ),
                              label: Text(
                                isPlaying
                                    ? (isPaused ? "Resume" : "Pause")
                                    : (_currentChunkIndex > 0
                                        ? "Resume Reading"
                                        : "Read Aloud"),
                                style: const TextStyle(fontSize: 10),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildLinkifiedText(article.content),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  Widget _buildLinkifiedText(String text) {
    final elements = linkify(
      text,
      options: const LinkifyOptions(humanize: true),
    );

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children:
            elements.map((element) {
              if (element is LinkableElement) {
                return TextSpan(
                  text: element.text,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                    height: 1.5,
                    fontFamily: 'Georgia',
                    decoration: TextDecoration.underline,
                  ),
                  recognizer:
                      TapGestureRecognizer()
                        ..onTap = () async {
                          final Uri url = Uri.parse(element.url);
                          if (await canLaunchUrl(url)) {
                            await launchUrl(
                              url,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                );
              } else {
                return TextSpan(
                  text: element.text,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    height: 1.5,
                    fontFamily: 'Georgia',
                  ),
                );
              }
            }).toList(),
      ),
    );
  }
}
