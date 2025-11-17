import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../model/detail_technology.dart';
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
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea( // 🚀 FIX: No more overlap with status bar
        child: FutureBuilder<List<DetailTech>>(
          future: _futureDownloads,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No downloaded articles yet."));
            }

            final downloads = snapshot.data!;

            return RefreshIndicator(
              onRefresh: _refresh,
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
                          color: Colors.black87,
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F5F8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: const [
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Icon(Icons.search, color: Colors.grey),
                                ),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'topic, media, or journalist',
                                      hintStyle: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                      border: InputBorder.none,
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

                  // 📌 SECTION TITLE
                  const Text(
                    "Download Articles",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 📄 LIST OF DOWNLOADED ARTICLES
                  ...downloads.map((article) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center, // 🚀 Delete icon centered vertically
                        children: [
                          // 🖼 IMAGE
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const Icon(Icons.image),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // 📚 TEXT CONTENT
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
                                  const Text(
                                    "• Politics",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),

                                  const SizedBox(height: 3),

                                  Text(
                                    article.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  // AUTHOR + DATE + OFFLINE READING (Right-aligned)
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          "By ${article.author} • Mar 4, 2025",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 11,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),

                                      Spacer(), // 🚀 Pushes offline reading to right end

                                      const Icon(Icons.check_circle,
                                          size: 12, color: Colors.green),
                                      const SizedBox(width: 3),
                                      const Text(
                                        "Offline reading",
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          // 🗑 DELETE ICON — centered vertically
                          SizedBox(
                            height: 60, // same height as image
                            child: Center(
                              child: InkWell(
                                onTap: () async {
                                  await DownloadHelper.deleteArticle(article.id);
                                  _refresh();
                                },
                                child: SvgPicture.asset(
                                  'assets/images/delete.svg',   // <-- your SVG path
                                  width: 18,
                                  height: 18,
                                  color: Colors.red,           // optional (if you want color override)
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
