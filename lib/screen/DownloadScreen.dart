import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../model/detail_technology.dart';
import '../provider/TextSizeProvider.dart';
import '../provider/ThemeProvider.dart';
import '../DownloadHelper.dart';
import 'OfflineArticleDetailScreen.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({Key? key}) : super(key: key);

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  late Future<List<DetailTech>> _futureDownloads;

  @override
  void initState() {
    super.initState();
    _futureDownloads = DownloadHelper.getAllArticles();
  }

  Future<void> _refresh() async {
    setState(() {
      _futureDownloads = DownloadHelper.getAllArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textSize = context.watch<TextSizeProvider>().textSize;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define Dynamic Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color subTextColor = isDark ? Colors.grey[500]! : Colors.grey;
    final Color deleteIconColor = isDark ? Colors.red.shade300 : Colors.red;

    return Scaffold(
      backgroundColor: bgColor, // Dynamic BG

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
                  style: TextStyle(fontSize: textSize, color: textColor), // Dynamic Text Color
                ),
              );
            }

            final downloads = snapshot.data!;

            return RefreshIndicator(
              onRefresh: _refresh,
              color: textColor, // Dynamic refresh indicator color
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: SvgPicture.asset(
                          'assets/images/back.svg',
                          width: 24,
                          height: 24,
                          color: iconColor, // Dynamic Icon Color
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),

                      // Search Bar
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: searchBarBg, // Dynamic Search BG
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  child: Icon(Icons.search, color: searchHintColor), // Dynamic Icon Color
                                ),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'topic, media, or journalist',
                                      hintStyle: TextStyle(
                                        color: searchHintColor, // Dynamic Hint Color
                                        fontSize: textSize,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                    style: TextStyle(fontSize: textSize, color: textColor), // Dynamic Input Color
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

                  // SECTION TITLE
                  Text(
                    "Download Articles",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: textSize + 2,
                      color: textColor, // Dynamic Title Color
                    ),
                  ),

                  const SizedBox(height: 15),

                  // DOWNLOADED ARTICLES LIST
                  ...downloads.map((article) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        // Crucial for vertical centering
                        crossAxisAlignment: CrossAxisAlignment.center, // <--- IMPLEMENTED VERTICAL CENTER
                        children: [
                          // IMAGE
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 60,
                                height: 60,
                                color: isDark ? Colors.grey.shade800 : Colors.grey.shade300,
                                child: Icon(Icons.broken_image, color: subTextColor),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // TEXT CONTENT
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        OfflineArticleDetailScreen(article: article),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Category Label
                                  Text(
                                    "• Politics", // This seems hardcoded; ideally should be dynamic
                                    style: TextStyle(
                                      color: subTextColor, // Dynamic Subtext Color
                                      fontSize: textSize - 3,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  // Title
                                  Text(
                                    article.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: textSize + 1,
                                      color: textColor, // Dynamic Title Color
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Row(
                                    children: [
                                      // Author + Date
                                      Flexible(
                                        child: Text(
                                          "By ${article.author} • Mar 4, 2025", // Date is hardcoded here
                                          style: TextStyle(
                                            color: subTextColor, // Dynamic Subtext Color
                                            fontSize: textSize - 2,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),

                                      const Spacer(),

                                      // Offline Indicator
                                      const Icon(Icons.check_circle,
                                          size: 12, color: Colors.green),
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

                          // DELETE BUTTON
                          SizedBox(
                            height: 60, // Ensure the entire target area is tall
                            child: Center(
                              child: InkWell(
                                onTap: () async {
                                  await DownloadHelper.deleteArticle(article.id);
                                  _refresh();
                                },
                                child: SvgPicture.asset(
                                  'assets/images/delete.svg',
                                  width: 18,
                                  height: 18,
                                  colorFilter: ColorFilter.mode(deleteIconColor, BlendMode.srcIn), // Dynamic Icon Color
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}