import 'package:article_news/model/english.dart';
import 'package:article_news/politicsWebScreen.dart';
import 'package:article_news/repository/LatestRepository.dart';
import 'package:article_news/repository/SportsRepository.dart';
import 'package:article_news/repository/TechnologyRepository.dart';
import 'package:article_news/repository/english_repository.dart';
import 'package:article_news/screen/English/EnglishWebScreen.dart';
import 'package:article_news/screen/econonmy/EconomyWebScreen.dart';
import 'package:article_news/screen/entertainment/enterWebScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsWebScreen.dart';
import 'package:article_news/screen/technology/technologyWebScreen.dart';
import 'package:article_news/screen/travel/travelWebScreen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../Footer.dart';
import '../../model/SportsModel.dart';
import '../../model/latest.dart';
import '../../model/searchResult.dart';
import '../../model/technology.dart';
import '../../model/trending.dart';
import '../../repository/trending_news_repository.dart';
import '../contactUSPage.dart';
import '../detail/detailScreen.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../detail/detailWebScreen.dart';
import '../world/TrendingWebScreen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:url_launcher/url_launcher.dart';

class HomeWebScreen extends StatefulWidget {
  const HomeWebScreen({super.key});

  @override
  State<HomeWebScreen> createState() => _HomeWebScreenState();
}

class _HomeWebScreenState extends State<HomeWebScreen> {
  int activeTabIndex = 0;
  bool _latestNewsLoaded = false;
  bool _sportsNewsLoaded = false;

  late Future<List<Trending>> _trendingNewsFuture;
  late Future<List<English>> _englishNewsFuture;
  late Future<List<Technology>> _technologyNewsFuture;
  late Future<List<Latest>> _latestNewsFuture;
  late Future<List<Sports>> _sportsNewsFuture;
  final ScrollController _scrollController = ScrollController();

  final PageController _trendingPageController = PageController();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;
  final int _currentTrendingPage = 0;
  List<SearchResult> _allArticles = [];
  List<SearchResult> _filteredArticles = [];

  final tabs = [
    'Home',
    'World',
    'Economy',
    'Science & Tech',
    'Entertainment',
    'Editorial',
    'English Literature',
    'Sports',
    'Politics',
  ];

  @override
  void initState() {
    super.initState();
    _trendingNewsFuture = TrendingNewsRepository().getTrendingNews();
    _englishNewsFuture = EnglishRepository().getEnglishArticles();
    _technologyNewsFuture = TechnologyRepository().getTechnologies();
    _latestNewsFuture = LatestRepository().getAllLatest();
    _sportsNewsFuture = SportsRepository().getSports();
    _searchController.addListener(_onSearchChanged);
    _fetchAllArticles();
  }

  void _fetchAllArticles() async {
    final results = await Future.wait([
      _trendingNewsFuture,
      _englishNewsFuture,
      _technologyNewsFuture,
      _latestNewsFuture,
      _sportsNewsFuture,
    ]);

    final all = <SearchResult>[
      ...(results[0] as List<Trending>).map(
        (e) => SearchResult(id: e.id, title: e.title, description: e.content),
      ),
      ...(results[1] as List<English>).map(
        (e) => SearchResult(id: e.id, title: e.title, description: e.content),
      ),
      ...(results[2] as List<Technology>).map(
        (e) => SearchResult(id: e.id, title: e.title, description: e.content),
      ),
      ...(results[3] as List<Latest>).map(
        (e) => SearchResult(id: e.id, title: e.title, description: e.content),
      ),
      ...(results[4] as List<Sports>).map(
        (e) => SearchResult(id: e.id, title: e.title, description: e.content),
      ),
    ];

    setState(() {
      _allArticles = all;
      _filteredArticles = all;
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _isSearching = query.isNotEmpty;
      _filteredArticles =
          _allArticles.where((article) {
            return article.title.toLowerCase().contains(query) ||
                article.description.toLowerCase().contains(query);
          }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Center(
        child: Column(
          children: [
            _buildHeader(),
            // _buildNavigationBar(),
            Expanded(child: _getTabContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white, // 👈 background white
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left side: Logo/Title
          const Text(
            'CRESCENDO NEWS',
            style: TextStyle(
              color: Colors.black, // 👈 black text
              fontSize: 30,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontFamily: 'Bricolage_Grotesque',
            ),
          ),

          // Right side: Search field OR Categories + Search icon
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_isSearching)
                SizedBox(
                  width: 300, // control search bar width
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[200], // 👈 light grey field bg
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              hintText: "Search for articles...",
                              hintStyle: TextStyle(
                                color: Colors.black54, // 👈 darker hint
                                fontFamily: 'Bricolage_Grotesque',
                              ),
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(
                              color: Colors.black, // 👈 black input text
                              fontFamily: 'Bricolage_Grotesque',
                            ),
                            onSubmitted: (query) {
                              setState(() {
                                _filteredArticles =
                                    _allArticles
                                        .where(
                                          (article) => article.title
                                              .toLowerCase()
                                              .contains(query.toLowerCase()),
                                        )
                                        .toList();
                              });
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.black,
                          ), // 👈 black close
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _isSearching = false;
                              _filteredArticles = _allArticles;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    // Categories Dropdown linked to tabs
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        dropdownColor: Colors.white, // 👈 dropdown white
                        style: const TextStyle(
                          color: Colors.black, // 👈 dropdown text black
                          fontFamily: 'Bricolage_Grotesque',
                        ),
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.black,
                        ), // 👈 black icon
                        hint: const Text(
                          "Categories",
                          style: TextStyle(
                            color: Colors.black,
                            fontFamily: 'Bricolage_Grotesque',
                            fontSize: 25,
                          ),
                        ),
                        items:
                            tabs.map((tab) {
                              return DropdownMenuItem<String>(
                                value: tab,
                                child: Text(tab),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              activeTabIndex = tabs.indexOf(value);
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 20),

                    // Search icon
                    IconButton(
                      icon: const Icon(
                        Icons.search,
                        color: Colors.black,
                      ), // 👈 black search
                      onPressed: () {
                        setState(() {
                          _isSearching = true;
                        });
                      },
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _getTabContent() {
    // If user is searching
    if (_isSearching) {
      if (_filteredArticles.isEmpty) {
        return const Center(
          child: Text('No results found.', style: TextStyle(fontSize: 16)),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _filteredArticles.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final article = _filteredArticles[index];

          return InkWell(
            onTap: () async {
              // Navigate to detail page
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailWebTechPage(articleId: article.id),
                ),
              );

              // Reset search after coming back
              _searchController.clear();
              setState(() {
                _isSearching = false;
                _filteredArticles = _allArticles;
              });
            },
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    // Normal tab content
    switch (activeTabIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return const WorldScreen();
      case 2:
        return const EconomyWebScreen();
      case 3:
        return const TechnologyWebScreen();
      case 4:
        return const EntertainmentWebScreen();
      case 5:
        return const TravelWebScreen();
      case 6:
        return const EnglishWebScreen();
      case 7:
        return const SportsWebScreen();
      case 8:
        return const PoliticsWebScreen();
      default:
        return Center(
          child: Text(
            'No content available for "${tabs[activeTabIndex]}" yet.',
            style: const TextStyle(fontSize: 18),
          ),
        );
    }
  }

  Widget _buildHomeContent() {
    return Container(
      color: Colors.white,
      child: PrimaryScrollController(
        controller: _scrollController,
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: true),
          child: Focus(
            autofocus: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left side
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              color: Colors.white,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLatestNewsHeader(),
                                  const SizedBox(height: 12),
                                  _buildLatestArticles(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right side
                      Expanded(
                        flex: 2,
                        child: Container(
                          color: Colors.white,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 24),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Container(
                                  color: const Color(0xFFFDFDFD),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSportsNewsHeader(),
                                      const SizedBox(height: 8),
                                      _buildSportsArticles(),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 100),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ✅ Only show footer when data is ready
                  if (_latestNewsLoaded && _sportsNewsLoaded)
                    // _buildFooter(context),
                    Footer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildSportsArticles() {
    return FutureBuilder<List<Sports>>(
      future: _sportsNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Error loading Sports articles: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'No Sports articles available.',
              style: TextStyle(color: Colors.black),
            ),
          );
        }

        // ✅ Mark as loaded so footer can show
        if (!_sportsNewsLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _sportsNewsLoaded = true);
            }
          });
        }

        final articles = snapshot.data!;

        return Column(
          children: List.generate(articles.length, (index) {
            final article = articles[index];
            return Column(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (context) =>
                                DetailWebTechPage(articleId: article.id),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDFDFD), // ✅ plain box
                      borderRadius: BorderRadius.circular(10),
                      // ⛔ removed shadow completely
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 📷 Article Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: article.imageUrl,
                            width: 120,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder:
                                (context, url) => const SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                            errorWidget:
                                (context, url, error) => Image.asset(
                                  'assets/images/entertain.png',
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                article.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                article.content,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black87,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    "By ${article.author}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    DateFormat(
                                      "MMM d, yyyy",
                                    ).format(article.createdAt),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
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

                // 📏 Divider under each article (except last)
                if (index < articles.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      color: Color(0xFFF1F0F0),
                      thickness: 1,
                      height: 20,
                    ),
                  ),
              ],
            );
          }),
        );
      },
    );
  }

  Widget _buildLatestNewsHeader() {
    return Row(
      children: [
        const Text(
          'Latest News',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        const Expanded(child: Divider(thickness: 1, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSportsNewsHeader() {
    return Row(
      children: [
        const Text(
          'Sports Headlines',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildLatestArticles() {
    return FutureBuilder<List<Latest>>(
      future: _latestNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text(
            'Error loading latest articles: ${snapshot.error}',
            style: const TextStyle(color: Colors.red),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No latest articles available.');
        }

        // ✅ Mark as loaded so footer can show
        if (!_latestNewsLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _latestNewsLoaded = true);
            }
          });
        }

        final articles = snapshot.data!;
        final limitedArticles =
            articles.length > 6 ? articles.sublist(0, 6) : articles;

        return Padding(
          padding: const EdgeInsets.only(
            top: 16,
            left: 16,
            right: 16,
            bottom: 8, // ⬅ reduced bottom padding
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: limitedArticles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 5 / 4, // shorter cards
            ),
            itemBuilder: (context, index) {
              final article = limitedArticles[index];
              final showImageLayout = (index ~/ 2) % 2 == 0;

              return GestureDetector(
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => DetailWebTechPage(articleId: article.id),
                      ),
                    ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:
                      showImageLayout
                          // ───────────── IMAGE CARD ─────────────
                          ? Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.bottomLeft,
                            children: [
                              CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                fit: BoxFit.cover,
                                placeholder:
                                    (_, __) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                errorWidget:
                                    (_, __, ___) => Image.asset(
                                      'assets/images/default_image.png',
                                      fit: BoxFit.cover,
                                    ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.75),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      article.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        fontFamily: 'Bricolage_Grotesque',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${article.author} • ${article.createdAt}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontFamily: 'Bricolage_Grotesque',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                          // ───────────── TEXT-ONLY CARD ─────────────
                          : Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDFDFD),
                              borderRadius: BorderRadius.circular(10),
                              // ⛔ Removed shadow completely
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    fontFamily: 'Bricolage_Grotesque',
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: Text(
                                    article.content,
                                    maxLines: 6,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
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

  // Widget _buildFooter(BuildContext context) {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //
  //   return Container(
  //     width: double.infinity,
  //     color: Colors.black,
  //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
  //     child: Center(
  //       child: ConstrainedBox(
  //         constraints: const BoxConstraints(maxWidth: 1200),
  //         child: Wrap(
  //           crossAxisAlignment: WrapCrossAlignment.start,
  //           alignment: WrapAlignment.center,
  //           spacing: 40,
  //           runSpacing: 24,
  //           children: [
  //             // LEFT COLUMN
  //             SizedBox(
  //               width: screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
  //               child: Padding(
  //                 padding: const EdgeInsets.only(left: 20),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     const Text(
  //                       'CRESCENDO',
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 24,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 24),
  //                     Container(
  //                       width: double.infinity,
  //                       height: 0.5,
  //                       color: Colors.white54,
  //                     ),
  //                     const SizedBox(height: 24),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         Row(
  //                           children: [
  //                             const Icon(Icons.water_drop,
  //                                 color: Colors.white54, size: 16),
  //                             const SizedBox(width: 8),
  //                             GestureDetector(
  //                               onTap: () =>
  //                                   Navigator.pushNamed(context, '/copyright'),
  //                               child: const Text(
  //                                 'Copyright © 2025 - crescendo | The Crescendo News app is the official mobile application of Crescendo News \n Developed by https://lumencluster.com',
  //                                 style: TextStyle(
  //                                   color: Colors.white70,
  //                                   fontSize: 11,
  //                                   decoration: TextDecoration.underline,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                         Row(
  //                           children: [
  //                             GestureDetector(
  //                               onTap: () async {
  //                                 const url = 'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
  //                                 if (await canLaunchUrl(Uri.parse(url))) {
  //                                   await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  //                                 } else {
  //                                   throw 'Could not launch $url';
  //                                 }
  //                               },
  //                               child: SvgPicture.asset('assets/images/insta.svg',
  //                                   height: 20, color: Colors.white),
  //                             ),
  //                             const SizedBox(width: 8),
  //                             GestureDetector(
  //                               onTap: () async {
  //                                 const url = 'https://x.com/asim_awan955194';
  //                                 if (await canLaunchUrl(Uri.parse(url))) {
  //                                   await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  //                                 } else {
  //                                   throw 'Could not launch $url';
  //                                 }
  //                               },
  //                               child: SvgPicture.asset('assets/images/x.svg',
  //                                   height: 16, color: Colors.white),
  //                             ),
  //                           ],
  //                         ),
  //                       ],
  //                     ),
  //                     const SizedBox(height: 16),
  //                     Container(
  //                       width: double.infinity,
  //                       height: 0.5,
  //                       color: Colors.white38,
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //
  //             // CENTER COLUMN 1
  //             Padding(
  //               padding: const EdgeInsets.only(top: 30),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   FooterCategory(
  //                     text: 'Home',
  //                     onTap: () => Navigator.pushNamed(context, '/home'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'World',
  //                     onTap: () => Navigator.pushNamed(context, '/world'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Economy',
  //                     onTap: () => Navigator.pushNamed(context, '/economy'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Science & Tech',
  //                     onTap: () => Navigator.pushNamed(context, '/science'),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             // CENTER COLUMN 2
  //             Padding(
  //               padding: const EdgeInsets.only(top: 30),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   FooterCategory(
  //                     text: 'Travel',
  //                     onTap: () => Navigator.pushNamed(context, '/travel'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Sports',
  //                     onTap: () => Navigator.pushNamed(context, '/sports'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Privacy Policy',
  //                     onTap: () => Navigator.pushNamed(context, '/privacy'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Contact Us',
  //                     onTap: () => Navigator.pushNamed(context, '/contact'),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             // RIGHT COLUMN
  //             Padding(
  //               padding: const EdgeInsets.only(top: 40),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: const [
  //                       Icon(Icons.email, color: Colors.white70, size: 16),
  //                       SizedBox(width: 8),
  //                       Text(
  //                         'lumencluster@gmail.com',
  //                         style: TextStyle(color: Colors.white70, fontSize: 13),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 8),
  //                   Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: const [
  //                       Icon(Icons.phone, color: Colors.white70, size: 16),
  //                       SizedBox(width: 8),
  //                       Text(
  //                         '+447940935860',
  //                         style: TextStyle(color: Colors.white70, fontSize: 13),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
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
        padding: const EdgeInsets.symmetric(
          vertical: 4,
        ), // spacing between items
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
    );
  }
}
