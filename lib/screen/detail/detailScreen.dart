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
import 'package:shared_preferences/shared_preferences.dart';
import '../../DownloadHelper.dart';
import '../../model/detail_technology.dart';
import '../../provider/ThemeProvider.dart';
import '../../repository/detail_technology_repository.dart';
import '../../provider/bookmark_provider.dart';
import '../../provider/TextSizeProvider.dart';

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
  bool isPaused = false;
  int _currentIndex = 0;
  List<String> _chunks = [];

  @override
  void initState() {
    super.initState();
    _futureArticle = _fetchArticle();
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
  }

  Future<DetailTech> _fetchArticle() async {
    return await DetailTechnologyRepository().getTechnologyById(widget.articleId);
  }

  Future<void> _refresh() async {
    setState(() {
      _futureArticle = _fetchArticle();
    });
  }

  List<String> _prepareChunks(String title, String content) {
    final cleaned = (title + ". " + content)
        .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return cleaned
        .split(RegExp(r'[.!?]\s+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tts_article_${widget.articleId}_index', _currentIndex);
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt('tts_article_${widget.articleId}_index') ?? 0;
    setState(() {
      _currentIndex = savedIndex;
    });
  }

  void _toggleTTS(String title, String content) async {
    if (isPlaying && !isPaused) {
      await flutterTts.stop();
      setState(() => isPaused = true);
      _saveProgress();
      return;
    }

    if (isPlaying && isPaused) {
      setState(() => isPaused = false);
      _speakChunks(_currentIndex);
      return;
    }

    _chunks = _prepareChunks(title, content);

    if (_chunks.isEmpty) return;

    setState(() {
      isPlaying = true;
      isPaused = false;
    });

    _speakChunks(_currentIndex);
  }

  void _speakChunks(int fromIndex) async {
    if (_chunks.isEmpty || fromIndex >= _chunks.length) {
      setState(() {
        isPlaying = false;
        isPaused = false;
      });
      return;
    }

    final chunk = _chunks[fromIndex].trim();
    await flutterTts.speak(chunk);

    flutterTts.setCompletionHandler(() async {
      if (!isPaused) {
        _currentIndex = fromIndex + 1;
        await _saveProgress();
        _speakChunks(_currentIndex);
      }
    });

    flutterTts.setErrorHandler((msg) {
      debugPrint("[TTS] Error: $msg");
      setState(() {
        isPlaying = false;
        isPaused = false;
      });
    });
  }

  @override
  void dispose() {
    _saveProgress();
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textSize = Provider.of<TextSizeProvider>(context).textSize;
    // Access ThemeProvider
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color contentTextColor = isDark ? Colors.white70 : Colors.black87;
    final Color iconColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;

    const Color fixedIconBgColor = Color(0xFF0075FF); // Blue background (#0075FF)
    const Color fixedIconFgColor = Colors.white; // White icon color

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG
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
                children: [
                  const SizedBox(height: 200),
                  Center(
                    child: Text(
                      'Failed to load. Pull down to retry.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: textSize,
                        color: contentTextColor, // Dynamic Text Color
                      ),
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
                    // --- Header Row ---
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: SvgPicture.asset(
                              'assets/images/back.svg',
                              width: 24,
                              height: 24,
                              color: iconColor, // Dynamic Icon Color (Black/White)
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  await DownloadHelper.saveArticle(article);

                                  final isDark = Theme.of(context).brightness == Brightness.dark;
                                  final bgColor = isDark ? Colors.black : Colors.white;
                                  final textColor = isDark ? Colors.white : Colors.black;

                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return Padding(
                                        padding: const EdgeInsets.all(16.0), // Padding around the whole dialog
                                        child: Dialog(
                                          backgroundColor: bgColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Stack(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                                                child: Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const SizedBox(height: 16),
                                                    Image.asset(
                                                      'assets/images/check.png',
                                                      width: 100,
                                                      height: 100,
                                                    ),
                                                    const SizedBox(height: 16),
                                                    Text(
                                                      "Article Successfully Saved In App\nFor Offline Reading!",
                                                      textAlign: TextAlign.center,
                                                      style: TextStyle(
                                                        fontFamily: 'Bricolage_Grotesque',
                                                        fontSize: 13,
                                                        fontWeight: FontWeight.w500,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 24),
                                                    SizedBox(
                                                      width: double.infinity,
                                                      child: ElevatedButton(
                                                        onPressed: () => Navigator.pop(context),
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor: const Color(0xFF0075FF),
                                                          foregroundColor: Colors.white,
                                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius: BorderRadius.circular(8),
                                                          ),
                                                        ),
                                                        child: const Text("Okay"),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 12),
                                                    GestureDetector(
                                                      onTap: () {
                                                        Navigator.pop(context);
                                                        Navigator.pushNamed(context, '/downloads');
                                                      },
                                                      child: Text(
                                                        "Go To Downloads",
                                                        style: TextStyle(
                                                          fontFamily: 'Bricolage_Grotesque',
                                                          color: const Color(0xFF0075FF),
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Close icon at top-right
                                              Positioned(
                                                top: 8,
                                                right: 8,
                                                child: GestureDetector(
                                                  onTap: () => Navigator.pop(context),
                                                  child: Icon(
                                                    Icons.close,
                                                    color: textColor,
                                                    size: 24,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );


                                },
                                child: SvgPicture.asset(
                                  'assets/images/down.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),

                              const SizedBox(width: 8),
                              // --- Bookmark Icon (Circular Blue Background, White Icon) ---
                              GestureDetector(
                                onTap: () {
                                  context.read<BookmarkProvider>().toggleBookmark(article);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isBookmarked
                                            ? 'Removed from bookmarks'
                                            : 'Added to bookmarks',
                                      ),
                                    ),
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/images/book.svg', // <-- your custom image
                                  width: 32,
                                  height: 32,
                                ),
                              ),                              const SizedBox(width: 8),
                              // --- Share Icon (Remains Dynamic) ---
                              GestureDetector(
                                onTap: () {
                                  Share.share(
                                    'Check out this article: ${article.title}\n\nDownload the app here: https://play.google.com/store/apps/details?id=com.news.updates.crescendo',
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/images/share.svg',
                                  width: 32,
                                  height: 32,
                                  color: iconColor, // Dynamic Icon Color (Black/White)
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // --- Title ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Text(
                        article.title,
                        style: TextStyle(
                          fontSize: textSize + 4,
                          fontWeight: FontWeight.bold,
                          height: 1.4,
                          color: textColor, // Dynamic Text Color
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorWidget: (context, url, error) =>
                              Icon(Icons.broken_image, size: 100, color: subTextColor),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // --- Author and Read Button ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "By ${article.author}",
                                    style: TextStyle(color: subTextColor, fontSize: textSize - 4),
                                  ),
                                  const SizedBox(width: 6),
                                  Text("•", style: TextStyle(color: subTextColor, fontSize: textSize - 4)),
                                  const SizedBox(width: 6),
                                  Text(
                                    _formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt)),
                                    style: TextStyle(color: subTextColor, fontSize: textSize - 4),
                                  ),
                                ],
                              ),
                              Text(
                                '10 min read',
                                style: TextStyle(color: subTextColor, fontSize: textSize - 4),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: hasText
                                    ? () => _toggleTTS(article.title, article.content)
                                    : null,
                                icon: Icon(
                                  isPlaying
                                      ? (isPaused ? Icons.play_arrow : Icons.pause)
                                      : Icons.volume_up,
                                  size: textSize - 4,
                                ),
                                label: Text(
                                  isPlaying
                                      ? (isPaused ? "Resume" : "Pause")
                                      : (_currentIndex > 0 ? "Resume Reading" : "Read Aloud"),
                                  style: TextStyle(fontSize: textSize - 6),
                                ),
                                style: ElevatedButton.styleFrom(
                                  // In Dark Mode, flip button colors to stand out
                                  backgroundColor: isDark ? Colors.white : Colors.black,
                                  foregroundColor: isDark ? Colors.black : Colors.white,
                                  elevation: 4,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // --- Content ---
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildLinkifiedText(article.content, textSize, contentTextColor),
                    ),

                    const SizedBox(height: 40),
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

  Widget _buildLinkifiedText(String text, double textSize, Color textColor) {
    if (text.trim().isEmpty) {
      return Text(
        "No description available.",
        style: TextStyle(color: Colors.grey, fontSize: textSize),
      );
    }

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
              style: TextStyle(
                color: Colors.blue, // Links stay blue
                fontSize: textSize,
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
              style: TextStyle(
                color: textColor, // Dynamic Text Color
                fontSize: textSize,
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