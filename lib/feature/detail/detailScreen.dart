import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:linkify/linkify.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/gestures.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/widgets/DownloadHelper.dart';
import '../../data/models/detail_technology.dart';
import '../../data/repository/detail_technology_repository.dart';
import '../../data/serices/ads/SmallNativeAdWidget.dart';
import '../../core/theme/ThemeProvider.dart';
import '../bookmark/provider/bookmark_provider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/utils/analytics_helper.dart';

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
            return const Center(child: Text("Error loading article"));
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(
            article.id,
          );
          return Column( // Changed from Stack to Column for cleaner layout
            children: [
              /// 🔹 MAIN CONTENT (Expanded to take available space)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: SafeArea(
                    bottom: false, // Ad container handles the bottom safe area
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// HEADER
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
                                          AnalyticsHelper.logEvent('download_article', parameters: {
                                            'article_id': article.id,
                                            'article_title': article.title,
                                          });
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
                                        AnalyticsHelper.logBookmark(article.id, article.title, !isBookmarked);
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
                                        AnalyticsHelper.logShare(article.id.toString(), 'article');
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

                          /// TITLE
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              article.title,
                              style: TextStyle(
                                fontSize: textSize + 4,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// IMAGE
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// AUTHOR & READ TIME
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "By ${article.author}",
                                    style: TextStyle(
                                      color: subTextColor,
                                      fontSize: textSize - 4,
                                    ),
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

                          /// TTS BUTTON
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    _toggleTTS(article.title, article.content);
                                    AnalyticsHelper.logEvent('tts_toggle', parameters: {
                                      'article_id': article.id,
                                      'action': isPlaying ? 'stop' : 'start',
                                    });
                                  },
                                  icon: Icon(
                                    isPlaying ? (isPaused ? Icons.play_arrow : Icons.pause) : Icons.volume_up,
                                    color: Colors.black,
                                  ),
                                  label: Text(
                                    isPlaying ? (isPaused ? "Resume" : "Pause") : "Read Aloud",
                                    style: const TextStyle(color: Colors.black),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    elevation: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          /// CONTENT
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
                ),
              ),

              /// 🔥 FIXED SMALL NATIVE AD (BOTTOM)
              /// 🔥 FIXED SMALL NATIVE AD (BOTTOM)
              Container(
                width: double.infinity,
                // We remove the hardcoded height here because the Widget internal
                // height (90) + these paddings will define the total height.
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE3E3E3),
                  border: Border(
                    top: BorderSide(
                      color: isDark ? Colors.white10 : Colors.black12,
                      width: 0.5,
                    ),
                  ),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                  ],
                ),
                padding: EdgeInsets.only(
                  top: 12, // Slightly more room for the ad headline
                  left: 8,
                  right: 8,
                  bottom: MediaQuery.of(context).padding.bottom > 0
                      ? MediaQuery.of(context).padding.bottom + 8
                      : 12,
                ),

                /// ✅ CALLING THE UPDATED TEMPLATE WIDGET
                child: const SmallNativeAdWidget(),
              ),            ],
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
