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
  const HomeWebScreen({Key? key}) : super(key: key);

  @override
  State<HomeWebScreen> createState() => _HomeWebScreenState();
}

class _HomeWebScreenState extends State<HomeWebScreen> {
  int activeTabIndex = 0;

  late Future<List<Trending>> _trendingNewsFuture;
  late Future<List<English>> _englishNewsFuture;
  late Future<List<Technology>> _technologyNewsFuture;
  late Future<List<Latest>> _latestNewsFuture;
  late Future<List<Sports>> _sportsNewsFuture;
  final ScrollController _scrollController = ScrollController();

  final PageController _trendingPageController = PageController();
  final TextEditingController _searchController = TextEditingController();

  bool _isSearching = false;
  int _currentTrendingPage = 0;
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
      ...(results[0] as List<Trending>)
          .map((e) => SearchResult(id: e.id, title: e.title, description: e.content)),
      ...(results[1] as List<English>)
          .map((e) => SearchResult(id: e.id, title: e.title, description: e.content)),
      ...(results[2] as List<Technology>)
          .map((e) => SearchResult(id: e.id, title: e.title, description: e.content)),
      ...(results[3] as List<Latest>)
          .map((e) => SearchResult(id: e.id, title: e.title, description: e.content)),
      ...(results[4] as List<Sports>)
          .map((e) => SearchResult(id: e.id, title: e.title, description: e.content)),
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
      _filteredArticles = _allArticles.where((article) {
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
            _buildNavigationBar(),
            Expanded(child: _getTabContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.black,
      child: Row(
        children: [
          const Text(
            'CRESCENDO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontFamily: 'Bricolage_Grotesque',
            ),
          ),
          const SizedBox(width: 40),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search for headlines',
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontFamily: 'Bricolage_Grotesque',
                        ),
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Bricolage_Grotesque',
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_searchController.text.trim().isNotEmpty) {
                          setState(() {
                            _isSearching = true;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'SEARCH',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Bricolage_Grotesque',
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      color: Colors.grey[900],
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemBuilder: (_, index) {
          final isActive = index == activeTabIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                activeTabIndex = index;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: isActive
                  ? BoxDecoration(
                color: const Color(0xFF0075FF),
                borderRadius: BorderRadius.circular(4),
              )
                  : null,
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontFamily: 'Bricolage_Grotesque',
                  color: isActive ? Colors.white : Colors.white70,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: tabs.length,
      ),
    );
  }

  Widget _getTabContent() {
    // If user is searching
    if (_isSearching) {
      if (_filteredArticles.isEmpty) {
        return const Center(
          child: Text(
            'No results found.',
            style: TextStyle(fontSize: 16),
          ),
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
    return PrimaryScrollController(
      controller: _scrollController,
      child: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(scrollbars: true),
        child: Focus(
          autofocus: true,
          child: SingleChildScrollView(
            controller: _scrollController, // ✅ attach controller here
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
                          // Black section
                          Container(
                            color: Colors.black,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: SizedBox(
                                    height: 300,
                                    child: _buildTrendingNews(),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 0),
                                  child: _buildEnglishArticle(),
                                ),
                              ],
                            ),
                          ),
                          // Light section
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                        color: const Color(0xFFF2F2F2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              color: Colors.black,
                              width: double.infinity,
                              child: _buildTechnologyArticles(),
                            ),
                            const SizedBox(height: 24),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildSportsNewsHeader(),
                                  const SizedBox(height: 8),
                                  _buildSportsArticles(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                _buildFooter(context),
              ],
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






  Widget _buildEnglishArticle() {
    return FutureBuilder<List<English>>(
      future: _englishNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Error loading English article: ${snapshot.error}'),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No English article available.'),
          );
        }

        final article = snapshot.data!.first;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 8.0),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailWebTechPage(articleId: article.id),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Text Column
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Bricolage_Grotesque",
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              article.content,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                                fontFamily: "Bricolage_Grotesque",
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      /// Thumbnail
                      ClipRRect(
                        child: CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          width: 80,
                          height: 60,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const SizedBox(
                            width: 120,
                            height: 80,
                            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (context, url, error) =>
                              Image.asset('assets/images/default_image.png', width: 120, height: 80, fit: BoxFit.cover),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendingNews() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          height: constraints.maxHeight,
          child: FutureBuilder<List<Trending>>(
            future: _trendingNewsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text('Error loading trending news: ${snapshot.error}'),
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No trending news available.'),
                );
              }

              final news = snapshot.data!;

              return PageView.builder(
                controller: _trendingPageController,
                itemCount: news.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentTrendingPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  final article = news[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailWebTechPage(articleId: article.id),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Stack(
                        children: [
                          // Background Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              errorWidget: (context, url, error) =>
                                  Image.asset('assets/images/entertain.png'),
                            ),
                          ), Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.black.withOpacity(0.4),
                            ),
                          ),

                          // Trending badge
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.local_fire_department,
                                      color: Colors.orange, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Trending #${index + 1}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Page Indicator
                          Positioned(
                            top: 12,
                            right: 12,
                            child: SmoothPageIndicator(
                              controller: _trendingPageController,
                              count: news.length,
                              effect: const WormEffect(
                                dotColor: Colors.white54,
                                activeDotColor: Colors.white,
                                dotHeight: 8,
                                dotWidth: 8,
                                spacing: 6,
                              ),
                            ),
                          ),

                          // Article Info (bottom content)
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Spacer(),
                                Text(
                                  article.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    fontFamily: "Bricolage_Grotesque",
                                  ),
                                ),
                                const SizedBox(height: 2),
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
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'By ${article.author}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
                                        fontFamily: "Bricolage_Grotesque",
                                      ),
                                    ),
                                    Text(
                                      DateFormat.yMMMd().format(
                                        DateTime.fromMillisecondsSinceEpoch(article.createdAt),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white70,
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
                  );
                },
              );
            },
          ),
        );
      },
    );
  }



  Widget _buildTechnologyArticles() {
    return FutureBuilder<List<Technology>>(
      future: _technologyNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text(
            'Error loading technology articles: ${snapshot.error}',
            style: const TextStyle(color: Colors.black),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text(
            'No technology articles available.',
            style: TextStyle(color: Colors.black),
          );
        }

        final articles = snapshot.data!.take(2).toList();

        return Column(
          children: List.generate(articles.length, (index) {
            final article = articles[index];
            final isFirst = index == 0;

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailWebTechPage(articleId: article.id),
                  ),
                );
              },
              child: Container(
                height: 216,
                padding: const EdgeInsets.all(12),
                color: isFirst ? const Color(0xFF1A1A1A) : Colors.white,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: isFirst
                      ? [
                    // First article — content on left
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              article.content,
                              maxLines: 12,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                height: 1.5,
                                fontFamily: "Bricolage_Grotesque",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // First article — image with title overlay on right
                    Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CachedNetworkImage(
                            imageUrl: article.imageUrl,
                            width: 300,
                            height: 400,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const SizedBox(
                              width: 300,
                              height: 400,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            errorWidget: (context, url, error) => Image.asset(
                              'assets/images/default_image.png',
                              width: 300,
                              height: 400,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          width: 200,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            article.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Bricolage_Grotesque",
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]
                      : [
                    // Second article — image with author overlay
                    Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: CachedNetworkImage(
                            imageUrl: article.imageUrl,
                            width: 180,
                            height: 170,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => const SizedBox(
                              width: 180,
                              height: 170,
                              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                            ),
                            errorWidget: (context, url, error) => Image.asset(
                              'assets/images/default_image.png',
                              width: 180,
                              height: 170,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Container(
                          width: 180,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "By ${article.author}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: "Bricolage_Grotesque",
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Second article — title and content on right
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Bricolage_Grotesque",
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: Text(
                              article.content,
                              maxLines: 12,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                                fontFamily: "Bricolage_Grotesque",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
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
              style: TextStyle(color: Colors.black),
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

        final articles = snapshot.data!;

        return Column(
          children: articles.map((article) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailWebTechPage(articleId: article.id),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: article.imageUrl,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const SizedBox(
                          width: 100,
                          height: 100,
                          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/entertain.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Texts
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Bricolage_Grotesque",
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            article.content,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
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
                                  fontSize: 10,
                                  color: Colors.grey,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const Spacer(),
                              Text(
                                DateFormat("MMM d, yyyy").format(article.createdAt),
                                style: const TextStyle(
                                  fontSize: 10,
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
            );
          }).toList(),
        );
      },
    );
  }


  Widget _buildLatestNewsHeader() {
    return Row(
      children: [
        const Text(
          'Latest News',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(
          child: Divider(
            thickness: 1,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }


  Widget _buildSportsNewsHeader() {
    return Row(
      children: [
        const Text(
          'Sports Headlines',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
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
          return Text('Error loading latest articles: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No latest articles available.');
        }

        final articles        = snapshot.data!;
        final limitedArticles = articles.length > 6
            ? articles.sublist(0, 6)
            : articles;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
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
              final article         = limitedArticles[index];
              final showImageLayout = (index ~/ 2) % 2 == 0;

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailWebTechPage(articleId: article.id),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: showImageLayout
                  // ───────────── IMAGE CARD ─────────────
                      ? Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.bottomLeft,
                    children: [
                      CachedNetworkImage(
                        imageUrl: article.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) =>
                        const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        errorWidget: (_, __, ___) =>
                            Image.asset('assets/images/default_image.png', fit: BoxFit.cover),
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
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        )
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
                            color: Colors.black,
                            fontFamily: 'Bricolage_Grotesque',
                          ),
                        ),
                        const SizedBox(height: 8),
                        // now shows up to 9 lines instead of 6
                        Expanded(
                          child: Text(
                            article.content,
                            maxLines: 9,               // ← three extra lines
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.grey,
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

  Widget _buildFooter(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            alignment: WrapAlignment.center,
            spacing: 40,
            runSpacing: 24,
            children: [
              // LEFT COLUMN
              SizedBox(
                width: screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
                child: Padding(
                  padding: const EdgeInsets.only(left: 30),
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
                            children: [
                              const Icon(Icons.water_drop,
                                  color: Colors.white54, size: 16),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, '/copyright'),
                                child: const Text(
                                  'Copyright © 2025 - crescendo',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  const url = 'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                  } else {
                                    throw 'Could not launch $url';
                                  }
                                },
                                child: SvgPicture.asset('assets/images/insta.svg',
                                    height: 20, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  const url = 'https://x.com/asim_awan955194';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                  } else {
                                    throw 'Could not launch $url';
                                  }
                                },
                                child: SvgPicture.asset('assets/images/x.svg',
                                    height: 16, color: Colors.white),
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
                      onTap: () => Navigator.pushNamed(context, '/home'),
                    ),
                    FooterCategory(
                      text: 'World',
                      onTap: () => Navigator.pushNamed(context, '/world'),
                    ),
                    FooterCategory(
                      text: 'Economy',
                      onTap: () => Navigator.pushNamed(context, '/economy'),
                    ),
                    FooterCategory(
                      text: 'Science & Tech',
                      onTap: () => Navigator.pushNamed(context, '/science'),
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
                      onTap: () => Navigator.pushNamed(context, '/travel'),
                    ),
                    FooterCategory(
                      text: 'Sports',
                      onTap: () => Navigator.pushNamed(context, '/sports'),
                    ),
                    FooterCategory(
                      text: 'Privacy Policy',
                      onTap: () => Navigator.pushNamed(context, '/privacy'),
                    ),
                    FooterCategory(
                      text: 'Contact Us',
                      onTap: () => Navigator.pushNamed(context, '/contact'),
                    ),
                  ],
                ),
              ),

              // RIGHT COLUMN
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.email, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'lumencluster@gmail.com',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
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


