import 'package:article_news/model/english.dart';
import 'package:article_news/repository/LatestRepository.dart';
import 'package:article_news/repository/SportsRepository.dart';
import 'package:article_news/repository/TechnologyRepository.dart';
import 'package:article_news/repository/english_repository.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../model/SportsModel.dart';
import '../../model/latest.dart';
import '../../model/technology.dart';
import '../../model/trending.dart';
import '../../repository/trending_news_repository.dart';
import '../detail/detailScreen.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../detail/detailWebScreen.dart';
import '../world/TrendingWebScreen.dart';


class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key});

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}


class _WorldScreenState extends State<WorldScreen> {
  late Future<List<Trending>> _trendingNewsFuture;

  @override
  void initState() {
    super.initState();
    _trendingNewsFuture = TrendingNewsRepository().getTrendingNews();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black, Color(0xFFF2F2F2)],
              stops: [0.22, 0.22],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom AppBar-style Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 40, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'World News',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Divider(
                      color: Colors.white70,
                      thickness: 1,
                      endIndent: 0,
                    ),
                  ],
                ),
              ),

              _buildtechArticles(),
              const SizedBox(height: 24),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildtechArticles() {
    return FutureBuilder<List<Trending>>(
      future: _trendingNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error loading latest articles: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No latest articles available.');
        }

        final articles = snapshot.data!;
        const itemWidth = 300.0;
        const itemHeight = 300.0;

        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final columns = screenWidth ~/ (itemWidth + 8);
            final actualColumns = columns > 0 ? columns : 1;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Center(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: articles.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: actualColumns,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: itemWidth / itemHeight,
                  ),
                  itemBuilder: (context, index) {
                    final article = articles[index];
                    final inGroupIndex = index % 6;
                    final showImageLayout = inGroupIndex < 3;

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetailWebTechPage(articleId: article.id),
                          ),
                        );
                      },
                      child: SizedBox(
                        width: itemWidth,
                        height: itemHeight,
                        child: showImageLayout
                            ? Stack(
                          alignment: Alignment.bottomLeft,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                errorWidget: (context, url, error) =>
                                    Image.asset('assets/images/entertain.png',
                                        fit: BoxFit.cover),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withOpacity(0.7),
                                    Colors.transparent,
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    article.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    "${article.author} • ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}",
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                            : Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                article.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: "Bricolage_Grotesque",
                                  color: Colors.black,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'By ${article.author}    ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black54,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                article.content,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFooter() {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          // Main Row: Left (Logo, Copyright, Socials) | Right (Categories)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// LEFT SIDE
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.only(left: 30), // <-- Added left padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CRESCENDO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(color: Colors.white54, thickness: 0.5),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          /// Left: Copyright text
                          Row(
                            children: const [
                              Icon(Icons.water_drop, color: Colors.white54, size: 16),
                              SizedBox(width: 8),
                              Text(
                                'Copyright © 2024 - crescendo - All rights reserved',
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                            ],
                          ),

                          /// Right: Social media icons
                          Row(
                            children: [
                              SvgPicture.asset('assets/images/insta.svg', height: 16, color: Colors.white),
                              const SizedBox(width: 8),
                              SvgPicture.asset('assets/images/in.svg', height: 16, color: Colors.white),
                              const SizedBox(width: 8),
                              SvgPicture.asset('assets/images/you.svg', height: 16, color: Colors.white),
                              const SizedBox(width: 8),
                              SvgPicture.asset('assets/images/twitter.svg', height: 16, color: Colors.white),
                              const SizedBox(width: 8),
                              SvgPicture.asset('assets/images/emoji.svg', height: 16, color: Colors.white),
                            ],
                          )
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.white38, thickness: 0.5),
                    ],
                  ),
                ),
              ),

              /// RIGHT SIDE (Categories)
              Expanded(
                flex: 1,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60, right: 50),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FooterCategory(
                              text: 'World',
                              onTap: () {
                                Navigator.pushNamed(context, '/world');
                              },
                            ),
                            FooterCategory(
                              text: 'Economy',
                              onTap: () {
                                Navigator.pushNamed(context, '/economy');
                              },
                            ),
                            FooterCategory(
                              text: 'Science & Tech',
                              onTap: () {
                                Navigator.pushNamed(context, '/science');
                              },
                            ),
                          ],
                        ),
                        const SizedBox(width: 40),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FooterCategory(
                              text: 'Travel',
                              onTap: () {
                                Navigator.pushNamed(context, '/travel');
                              },
                            ),
                            FooterCategory(
                              text: 'Sports',
                              onTap: () {
                                Navigator.pushNamed(context, '/sports');
                              },
                            ),
                            FooterCategory(
                              text: 'Entertainment',
                              onTap: () {
                                Navigator.pushNamed(context, '/entertainment');
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }


}
class FooterCategory extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const FooterCategory({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4), // spacing between items
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
    );
  }
}


