import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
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

  @override
  void initState() {
    super.initState();
    _futureArticle = _fetchArticle();
  }

  Future<DetailTech> _fetchArticle() {
    return DetailTechnologyRepository().getTechnologyById(widget.articleId);
  }

  Future<void> _refresh() async {
    setState(() {
      _futureArticle = _fetchArticle();
    });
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
                children: [
                  const SizedBox(height: 200),
                  Center(
                    child: Text(
                      snapshot.hasError
                          ? 'Failed to load. Pull down to retry.'
                          : 'No article found. Pull down to refresh.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            );
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(article.id);

          return RefreshIndicator(
            color: Colors.black,
            backgroundColor: Colors.white,
            onRefresh: _refresh,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Icons Row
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
                              ),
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
                                          isBookmarked
                                              ? 'Removed from bookmarks'
                                              : 'Added to bookmarks',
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
                                    final documentName = article.title;
                                    Share.share(
                                      'I just read "$documentName" on this awesome app! Check it out on Play Store: https://play.google.com/store/apps/details?id=com.news.updates.crescendo',
                                    );
                                  },
                                  child: SvgPicture.asset(
                                    'assets/images/share.svg',
                                    width: 39,
                                    height: 39,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Title
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                        child: Text(
                          article.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // Image with tag
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.all(Radius.circular(16)),
                              child: CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                height: 260,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Image.asset(
                                  'assets/error_image.png',
                                  height: 260,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              child: _tagChip(
                                label: article.name,
                                color: Colors.white,
                                textColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Article Content
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "By ${article.author}",
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '• ${_formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  '• 10 min read',
                                  style: TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Divider(color: Colors.grey.shade300),
                            const SizedBox(height: 20),

                            // Content with clickable links
                            _buildLinkifiedText(article.content),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ],
                  ),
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

  Widget _tagChip({
    required String label,
    Color color = Colors.white,
    Color textColor = Colors.black,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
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
