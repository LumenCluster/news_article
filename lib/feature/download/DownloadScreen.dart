import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../data/models/detail_technology.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../core/widgets/DownloadHelper.dart';
import '../home/HomeScreen.dart';
import '../offline/OfflineArticleDetailScreen.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  late Future<List<DetailTech>> _futureDownloads;
  TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _futureDownloads = DownloadHelper.getAllArticles();

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.toLowerCase();
      });
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _futureDownloads = DownloadHelper.getAllArticles();
      searchQuery = "";
      searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textSize = context.watch<TextSizeProvider>().textSize;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color subTextColor = isDark ? Colors.grey[500]! : Colors.grey;
    final Color deleteIconColor = isDark ? Colors.red.shade300 : Colors.red;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: FutureBuilder<List<DetailTech>>(
          future: _futureDownloads,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator(color: textColor));
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  "No downloaded articles yet.",
                  style: TextStyle(fontSize: textSize, color: textColor),
                ),
              );
            }

            final downloads = snapshot.data!;

            // 🔍 FILTER ARTICLES BASED ON SEARCH
            final filteredDownloads =
                downloads.where((article) {
                  final title = article.title.toLowerCase();
                  final author = article.author.toLowerCase();

                  return title.contains(searchQuery) ||
                      author.contains(searchQuery);
                }).toList();

            return RefreshIndicator(
              onRefresh: _refresh,
              color: textColor,
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  // ----------------- TOP BAR -----------------
                  Row(
                    children: [
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/images/back.svg',
                          width: 24,
                          height: 24,
                          color: iconColor,
                        ),
                        onPressed:
                            () => Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => HomeScreen()),
                              (route) => false,
                            ),
                      ),

                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: searchBarBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Icon(
                                    Icons.search,
                                    color: searchHintColor,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: searchController,
                                    decoration: InputDecoration(
                                      hintText: 'topic, media, or journalist',
                                      hintStyle: TextStyle(
                                        color: searchHintColor,
                                        fontSize: textSize,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                    style: TextStyle(
                                      fontSize: textSize,
                                      color: textColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Text(
                    "Download Articles",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: textSize + 2,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // ----------------- NO RESULTS FOUND -----------------
                  if (filteredDownloads.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Center(
                        child: Text(
                          "No matching articles found.",
                          style: TextStyle(
                            fontSize: textSize,
                            color: subTextColor,
                          ),
                        ),
                      ),
                    ),

                  // ----------------- ARTICLE LIST -----------------
                  ...filteredDownloads.map((article) {
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorWidget:
                                    (_, __, ___) => Container(
                                      width: 60,
                                      height: 60,
                                      color:
                                          isDark
                                              ? Colors.grey.shade800
                                              : Colors.grey.shade300,
                                      child: Icon(
                                        Icons.broken_image,
                                        color: subTextColor,
                                      ),
                                    ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => OfflineArticleDetailScreen(
                                            article: article,
                                          ),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "• Politics",
                                      style: TextStyle(
                                        color: subTextColor,
                                        fontSize: textSize - 3,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      article.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: textSize + 1,
                                        decoration: TextDecoration.underline,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            "By ${article.author}",
                                            style: TextStyle(
                                              color: subTextColor,
                                              fontSize: textSize - 2,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const Spacer(),
                                        const Icon(
                                          Icons.check_circle,
                                          size: 12,
                                          color: Colors.green,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          "Offline reading",
                                          style: TextStyle(
                                            color: Colors.green,
                                            fontSize: textSize - 2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 10),

                            SizedBox(
                              height: 60,
                              child: Center(
                                child: InkWell(
                                  onTap: () async {
                                    await DownloadHelper.deleteArticle(
                                      article.id,
                                    );
                                    _refresh();
                                  },
                                  child: SvgPicture.asset(
                                    'assets/images/delete.svg',
                                    width: 18,
                                    height: 18,
                                    colorFilter: ColorFilter.mode(
                                      deleteIconColor,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),
                        const Divider(
                          color: Color(0xFFD1D1D1),
                          thickness: 1,
                          height: 20,
                        ),
                      ],
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
