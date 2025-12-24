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

  const DetailTechPage({super.key, required this.articleId});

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

  // Track downloaded state
  bool isDownloaded = false;

  @override
  void initState() {
    super.initState();
    _futureArticle = _fetchArticle();
    _initTts();
    _loadProgress();
    _checkDownloadStatus();
  }

  // Check if article is downloaded
  Future<void> _checkDownloadStatus() async {
    final status = await DownloadHelper.isDownloaded(widget.articleId);
    setState(() => isDownloaded = status);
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
    return await DetailTechnologyRepository().getTechnologyById(
      widget.articleId,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _futureArticle = _fetchArticle();
    });
  }

  List<String> _prepareChunks(String title, String content) {
    final cleaned =
        ("$title. $content")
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
    final savedIndex =
        prefs.getInt('tts_article_${widget.articleId}_index') ?? 0;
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
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color contentTextColor = isDark ? Colors.white70 : Colors.black87;
    final Color iconColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;

    return Scaffold(
      backgroundColor: bgColor,
      body: FutureBuilder<DetailTech>(
        future: _futureArticle,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError || !snapshot.hasData) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                children: [
                  const SizedBox(height: 200),
                  Center(
                    child: Text(
                      'Failed to load. Pull down to retry.',
                      style: TextStyle(
                        fontSize: textSize,
                        color: contentTextColor,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(
            article.id,
          );

          return RefreshIndicator(
            onRefresh: _refresh,
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- HEADER ----------------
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
                              color: iconColor,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                          Row(
                            children: [
                              // DOWNLOAD ICON
                              GestureDetector(
                                onTap: () async {
                                  if (!isDownloaded) {
                                    await DownloadHelper.saveArticle(article);
                                    setState(() => isDownloaded = true);
                                  }

                                  final dialogBg =
                                      isDark ? Colors.black : Colors.white;
                                  final dialogText =
                                      isDark ? Colors.white : Colors.black;

                                  showDialog(
                                    context: context,
                                    builder:
                                        (_) => Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Dialog(
                                            backgroundColor: dialogBg,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            child: Stack(
                                              children: [
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 24,
                                                        vertical: 32,
                                                      ),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const SizedBox(
                                                        height: 16,
                                                      ),
                                                      Image.asset(
                                                        'assets/images/check.png',
                                                        width: 100,
                                                        height: 100,
                                                      ),
                                                      const SizedBox(
                                                        height: 16,
                                                      ),
                                                      Text(
                                                        "Article Successfully Saved In App\nFor Offline Reading!",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Bricolage_Grotesque',
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: dialogText,
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        height: 24,
                                                      ),
                                                      SizedBox(
                                                        width: double.infinity,
                                                        child: ElevatedButton(
                                                          onPressed:
                                                              () =>
                                                                  Navigator.pop(
                                                                    context,
                                                                  ),
                                                          style: ElevatedButton.styleFrom(
                                                            backgroundColor:
                                                                const Color(
                                                                  0xFF0075FF,
                                                                ),
                                                            foregroundColor:
                                                                Colors.white,
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  vertical: 12,
                                                                ),
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    8,
                                                                  ),
                                                            ),
                                                          ),
                                                          child: const Text(
                                                            "Okay",
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        height: 12,
                                                      ),
                                                      GestureDetector(
                                                        onTap: () {
                                                          Navigator.pop(
                                                            context,
                                                          );
                                                          Navigator.pushNamed(
                                                            context,
                                                            '/downloads',
                                                          );
                                                        },
                                                        child: Text(
                                                          "Go To Downloads",
                                                          style: TextStyle(
                                                            fontFamily:
                                                                'Bricolage_Grotesque',
                                                            color: const Color(
                                                              0xFF0075FF,
                                                            ),
                                                            fontSize: 13,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 8,
                                                  right: 8,
                                                  child: GestureDetector(
                                                    onTap:
                                                        () => Navigator.pop(
                                                          context,
                                                        ),
                                                    child: Icon(
                                                      Icons.close,
                                                      color: dialogText,
                                                      size: 24,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                  );
                                },
                                child: SvgPicture.asset(
                                  isDownloaded
                                      ? 'assets/images/down.svg'
                                      : 'assets/images/stroke_down.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // BOOKMARK ICON
                              GestureDetector(
                                onTap: () {
                                  context
                                      .read<BookmarkProvider>()
                                      .toggleBookmark(article);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        !isBookmarked
                                            ? "Added to bookmarks"
                                            : "Removed from bookmarks",
                                      ),
                                    ),
                                  );
                                },
                                child: SvgPicture.asset(
                                  isBookmarked
                                      ? 'assets/images/book.svg'
                                      : 'assets/images/stroke_book.svg',
                                  width: 32,
                                  height: 32,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // SHARE ICON
                              GestureDetector(
                                onTap: () {
                                  Share.share(
                                    'Check out this article: ${article.title}\n\nDownload the app here: https://play.google.com/store/apps/details?id=com.news.updates.crescendo',
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/images/stroke_share.svg',
                                  width: 32,
                                  height: 32,
                                  color: isDark ? Colors.white : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    // ---------------- TITLE ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return Text(
                            article.title,
                            style: TextStyle(
                              fontSize: textSize + 4,
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                              color: textColor,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    // ---------------- IMAGE ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorWidget:
                              (context, url, error) => Icon(
                                Icons.broken_image,
                                size: 100,
                                color: subTextColor,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // ---------------- AUTHOR ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "By ${article.author} • ${_formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}",
                              style: TextStyle(
                                color: subTextColor,
                                fontSize: textSize - 4,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            "10 min read",
                            style: TextStyle(
                              color: subTextColor,
                              fontSize: textSize - 4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // ---------------- TTS BUTTON ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed:
                                article.content.trim().isNotEmpty
                                    ? () => _toggleTTS(
                                      article.title,
                                      article.content,
                                    )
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
                                  : (_currentIndex > 0
                                      ? "Resume Reading"
                                      : "Read Aloud"),
                              style: TextStyle(fontSize: textSize - 6),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? Colors.white : Colors.black,
                              foregroundColor:
                                  isDark ? Colors.black : Colors.white,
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
                    ),
                    const SizedBox(height: 16),
                    // ---------------- CONTENT ----------------
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildLinkifiedText(
                        article.content,
                        textSize,
                        contentTextColor,
                      ),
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
        children:
            elements.map((element) {
              if (element is LinkableElement) {
                return TextSpan(
                  text: element.text,
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: textSize,
                    fontFamily: 'Georgia',
                    height: 1.5,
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
                  style: TextStyle(
                    color: textColor,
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
