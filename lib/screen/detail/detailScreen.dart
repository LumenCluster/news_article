import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:linkify/linkify.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/gestures.dart';

import '../../model/detail_technology.dart';
import '../../repository/detail_technology_repository.dart';
import '../../provider/bookmark_provider.dart';

class DetailTechPage extends StatefulWidget {
  final int articleId;

  const DetailTechPage({Key? key, required this.articleId}) : super(key: key);

  @override
  State<DetailTechPage> createState() => _DetailTechPageState();
}

class _DetailTechPageState extends State<DetailTechPage> {
  late Future<DetailTech> _futureArticle;
  late FlutterTts flutterTts;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    _futureArticle = _fetchArticle();
    _initTts();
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
      debugPrint("[TTS] Started");
      setState(() => isPlaying = true);
    });

    flutterTts.setCompletionHandler(() {
      debugPrint("[TTS] Completed");
      setState(() => isPlaying = false);
    });

    flutterTts.setErrorHandler((msg) {
      debugPrint("[TTS] Error: $msg");
      setState(() => isPlaying = false);
    });
  }

  Future<DetailTech> _fetchArticle() async {
    final article = await DetailTechnologyRepository().getTechnologyById(widget.articleId);
    debugPrint("[TTS] Article title: ${article.title}");
    debugPrint("[TTS] Article content: ${article.content}");
    return article;
  }

  Future<void> _refresh() async {
    setState(() {
      _futureArticle = _fetchArticle();
    });
  }

  void _toggleTTS(String? text) async {
    if (text == null || text.trim().isEmpty) {
      debugPrint("[TTS] Skipped: Empty or null text");
      return;
    }

    debugPrint("[TTS] Toggle Pressed | isPlaying: $isPlaying");

    if (isPlaying) {
      await flutterTts.stop();
      setState(() => isPlaying = false);
      debugPrint("[TTS] Stopped");
    } else {
      var result = await flutterTts.speak(text);
      debugPrint("[TTS] Speak result: $result");
    }
  }

  @override
  void dispose() {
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
          } else if (snapshot.hasError || !snapshot.hasData) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      'Failed to load. Pull down to retry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(article.id);
          final hasText = article.title.trim().isNotEmpty && article.content.trim().isNotEmpty;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: SvgPicture.asset('assets/images/back.svg', width: 24, height: 24),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  context.read<BookmarkProvider>().toggleBookmark(article);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isBookmarked ? 'Removed from bookmarks' : 'Added to bookmarks',
                                      ),
                                    ),
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/images/mark.svg',
                                  width: 39,
                                  height: 39,
                                  color: isBookmarked ? Colors.orange : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  Share.share('Check out this article: ${article.title}');
                                },
                                child: SvgPicture.asset('assets/images/share.svg', width: 39, height: 39),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: hasText
                                ? () => _toggleTTS("${article.title}. ${article.content}")
                                : null,
                            icon: Icon(isPlaying ? Icons.stop : Icons.volume_up),
                            label: Text(isPlaying ? "Stop" : "Read Aloud"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          height: 240,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                          const Icon(Icons.broken_image, size: 100),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text("By ${article.author}",
                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(width: 6),
                              Text('• ${_formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              const SizedBox(width: 6),
                              const Text('• 10 min read',
                                  style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Divider(color: Colors.grey.shade300),
                          const SizedBox(height: 20),
                          _buildLinkifiedText(article.content),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  Widget _buildLinkifiedText(String text) {
    final elements = linkify(
      text,
      options: const LinkifyOptions(humanize: true),
    );

    return RichText(
      text: TextSpan(
        children: elements.map((element) {
          if (element is LinkableElement) {
            return TextSpan(
              text: element.text,
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontFamily: 'Georgia',
                height: 1.5,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  final Uri url = Uri.parse(element.url);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
            );
          } else {
            return TextSpan(
              text: element.text,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontFamily: 'Georgia',
                height: 1.5,
              ),
            );
          }
        }).toList(),
      ),
    );
  }
}
