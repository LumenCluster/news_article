import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/widgets/Footer.dart';
import '../../data/models/Entertainment.dart';
import '../../data/repository/entertainment_repository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../feature/detail/detailWebScreen.dart';

class EntertainmentWebScreen extends StatefulWidget {
  const EntertainmentWebScreen({super.key});

  @override
  State<EntertainmentWebScreen> createState() => _EntertainmentScreenState();
}

class _EntertainmentScreenState extends State<EntertainmentWebScreen> {
  late Future<List<Entertainment>> _entertainmentNewsFuture;
  final ScrollController _scrollController = ScrollController();
  int activeTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _entertainmentNewsFuture = EntertainmentRepository().getEntertainment();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PrimaryScrollController(
        controller: _scrollController,
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: true),
          child: Focus(
            autofocus: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white], // ✅ same as Economy
                    stops: [0.22, 0.22],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 40, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Entertainment News',
                            style: TextStyle(
                              color: Colors.black, // ✅ black text
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Divider(
                            color: Colors.black, // ✅ black divider
                            thickness: 1,
                          ),
                        ],
                      ),
                    ),
                    _buildEntertainmentArticles(),
                    const SizedBox(height: 24),
                    Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEntertainmentArticles() {
    return FutureBuilder<List<Entertainment>>(
      future: _entertainmentNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text(
            'Error loading entertainment articles: ${snapshot.error}',
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No entertainment articles available.');
        }

        final articles = snapshot.data!;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: articles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 5 / 3.5,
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
                      builder:
                          (context) => DetailWebTechPage(articleId: article.id),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      showImageLayout
                          ? Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.bottomLeft,
                            children: [
                              article.imageUrl.isNotEmpty == true
                                  ? CachedNetworkImage(
                                    imageUrl: article.imageUrl,
                                    fit: BoxFit.cover,
                                    placeholder:
                                        (context, url) => const Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                    errorWidget:
                                        (context, url, error) => Image.asset(
                                          'assets/images/back.png',
                                          fit: BoxFit.cover,
                                        ),
                                  )
                                  : Image.asset(
                                    'assets/images/back.png',
                                    fit: BoxFit.cover,
                                  ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.7),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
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
                                        fontSize: 14,
                                        fontFamily: "Bricolage_Grotesque",
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${article.author} • ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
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
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Color(0xFFFDFDFD), // ✅ same as Economy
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
                              children: [
                                Text(
                                  article.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black, // ✅ black text
                                    fontFamily: 'Bricolage_Grotesque',
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'By ${article.author}    ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black54, // ✅ black54
                                    fontFamily: "Bricolage_Grotesque",
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 60,
                                  child: Text(
                                    article.content,
                                    maxLines: 4,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.black87, // ✅ black87
                                      fontFamily: 'Bricolage_Grotesque',
                                    ),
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
      },
    );
  }

  Widget _buildFooter(
    BuildContext context,
    void Function(int) onNavigateToTab,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            alignment: WrapAlignment.center,
            spacing: 40,
            runSpacing: 24,
            children: [
              // LEFT COLUMN (unchanged)
              SizedBox(
                width:
                    screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CRESCENDO NEWS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: Colors.white54,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: const [
                              Icon(
                                Icons.water_drop,
                                color: Colors.white54,
                                size: 16,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Copyright © 2025 - crescendo news | The Crescendo News app is the official mobile application of Crescendo News',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  const url =
                                      'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(
                                      Uri.parse(url),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                                child: SvgPicture.asset(
                                  'assets/images/insta.svg',
                                  height: 20,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  const url = 'https://x.com/asim_awan955194';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(
                                      Uri.parse(url),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                                child: SvgPicture.asset(
                                  'assets/images/x.svg',
                                  height: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: Colors.white38,
                      ),
                    ],
                  ),
                ),
              ),

              // CENTER COLUMN 1
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FooterCategory(
                      text: 'Home',
                      tabIndex: 0,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'World',
                      tabIndex: 1,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'Economy',
                      tabIndex: 2,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'Science & Tech',
                      tabIndex: 3,
                      onTapTab: onNavigateToTab,
                    ),
                  ],
                ),
              ),

              // CENTER COLUMN 2
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FooterCategory(
                      text: 'Travel',
                      tabIndex: 5,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'Sports',
                      tabIndex: 7,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'Privacy Policy',
                      tabIndex: 8,
                      onTapTab: onNavigateToTab,
                    ),
                    FooterCategory(
                      text: 'Contact Us',
                      tabIndex: 9,
                      onTapTab: onNavigateToTab,
                    ),
                  ],
                ),
              ),

              // RIGHT COLUMN (unchanged)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.email, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'lumencluster@gmail.com',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          '+447940935860',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToTab(int index) {
    setState(() {
      activeTabIndex = index;
      _isSearching = false;
      _searchController.clear();
    });
  }
}

class FooterCategory extends StatelessWidget {
  final String text;
  final int tabIndex;
  final void Function(int) onTapTab;

  const FooterCategory({
    super.key,
    required this.text,
    required this.tabIndex,
    required this.onTapTab,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTapTab(tabIndex),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
    );
  }
}
