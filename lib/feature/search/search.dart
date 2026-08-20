import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../data/models/politics.dart';
import '../../data/models/Entertainment.dart';
import '../../data/models/SportsModel.dart';
import '../../data/models/technology.dart';
import '../../data/repository/SportsRepository.dart';
import '../../data/repository/TechnologyRepository.dart';
import '../../data/repository/entertainment_repository.dart';
import '../../data/repository/politics_repository.dart';
import '../../data/serices/ads/SmallNativeAdWidget.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../feature/detail/detailScreen.dart';
import '../../feature/home/HomeScreen.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../catagory/catagory_screen.dart';
import '../politics/politicsScreen.dart';
import '../sports/sportsScreen.dart';
import '../technology/technologyScreen.dart';
import '../mind_power/mind_power_screen.dart';
import '../inspiration/inspiration_screen.dart';
import '../success_stories/success_stories_screen.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  List<dynamic> _allArticles = [];
  bool _isLoading = true;
  bool _isAdLoaded = false;

  bool _hasError = false;
  Timer? _debounce;
  final List<Map<String, String>> categories = [
    {"title": "POLITICS", "image": "assets/images/politics.png"},
    {"title": "SPORTS", "image": "assets/images/sports.png"},
    {"title": "TECHNOLOGY", "image": "assets/images/technology.png"},
    {"title": "MIND POWER", "image": "assets/images/world.png"},
    {"title": "INSPIRATION", "image": "assets/images/world.png"},
    {"title": "SUCCESS STORIES", "image": "assets/images/world.png"},
  ];

  @override
  void initState() {
    super.initState();
    _loadArticles();

    _searchController.addListener(() {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        _performSearch(_searchController.text);
      });
    });
  }

  Future<void> _loadArticles() async {
    try {
      final politics = await PoliticsRepository().getPolitics();
      final sports = await SportsRepository().getSports();
      final tech = await TechnologyRepository().getTechnologies();

      if (!mounted) return;
      setState(() {
        _allArticles = [...politics, ...sports, ...tech];
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _performSearch(String query) {
    final results =
        _allArticles.where((article) {
          final title = (article as dynamic).title?.toLowerCase() ?? '';
          final author = (article as dynamic).author?.toLowerCase() ?? '';
          return title.contains(query.toLowerCase()) ||
              author.contains(query.toLowerCase());
        }).toList();

    if (!mounted) return;
    setState(() {
      _searchResults = results;
    });
  }

  void navigateToCategory(BuildContext context, String title) {
    if (title == "POLITICS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const PoliticsScreen()));
    } else if (title == "SPORTS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SportsScreen()));
    } else if (title == "TECHNOLOGY") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const TechnologyScreen()));
    } else if (title == "MIND POWER") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MindPowerScreen()));
    } else if (title == "INSPIRATION") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const InspirationScreen()));
    } else if (title == "SUCCESS STORIES") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SuccessStoriesScreen()));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Widget _buildErrorPlaceholder(
    bool isDark,
    double textSize,
    BuildContext context,
  ) {
    final Color errorBgColor = isDark ? Colors.grey[900]! : Colors.grey[200]!;
    final Color errorIconColor = isDark ? Colors.white60 : Colors.grey[600]!;
    final Color errorTextColor = isDark ? Colors.white : Colors.black;
    final Color errorSubtextColor = isDark ? Colors.white70 : Colors.black54;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
        decoration: BoxDecoration(
          color: errorBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.wifi_off_rounded, size: 40, color: errorIconColor),
            const SizedBox(height: 12),
            Text(
              "Connection Error",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: textSize,
                color: errorTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Please check your network. Go to download screen to see your downloaded articles.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: textSize * 0.9,
                color: errorSubtextColor,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/downloads');
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isDark ? Colors.white30 : Colors.black26,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "View Downloads",
                style: TextStyle(color: errorTextColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color iconColor = isDark ? Colors.white : Colors.black87;
    final Color searchBarBg =
        isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color searchHintColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color searchInputColor = isDark ? Colors.white : Colors.black;
    final Color listTileBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/back.svg',
                      width: 24,
                      height: 24,
                      color: iconColor,
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      );
                    },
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
                                controller: _searchController,
                                style: TextStyle(
                                  fontSize: textProvider.textSize,
                                  color: searchInputColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(
                                    color:
                                        searchHintColor,
                                    fontSize: textProvider.textSize,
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
              Expanded(
                child:
                    _isLoading
                        ? Center(
                          child: CircularProgressIndicator(color: textColor),
                        )
                        : _hasError
                        ? _buildErrorPlaceholder(
                          isDark,
                          textProvider.textSize,
                          context,
                        )
                        : _searchController.text.isNotEmpty
                        ? _buildSearchResults(
                          textProvider,
                          textColor,
                          listTileBg,
                        )
                        : _buildDefaultContent(
                          textProvider,
                          textColor,
                          isDark,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(
    TextSizeProvider textProvider,
    Color textColor,
    Color listTileBg,
  ) {
    return _searchResults.isEmpty
        ? Center(
          child: Text(
            "No results found",
            style: TextStyle(
              fontSize: textProvider.textSize,
              color: textColor,
            ),
          ),
        )
        : ListView.builder(
          itemCount: _searchResults.length,
          itemBuilder: (context, index) {
            final article = _searchResults[index] as dynamic;
            return Container(
              color: listTileBg,
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    article.imageUrl,
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(
                          width: 60,
                          height: 60,
                          color: listTileBg,
                          child: Icon(
                            Icons.broken_image,
                            color: textColor.withOpacity(0.7),
                          ),
                        ),
                  ),
                ),
                title: Text(
                  article.title ?? '',
                  style: TextStyle(
                    fontSize: textProvider.textSize,
                    color: textColor,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  article.author ?? '',
                  style: TextStyle(
                    fontSize: textProvider.textSize - 2,
                    color: textColor.withOpacity(0.7),
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailTechPage(articleId: article.id),
                    ),
                  );
                },
              ),
            );
          },
        );
  }

  Widget _buildDefaultContent(
      TextSizeProvider textProvider,
      Color textColor,
      bool isDark,
      ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SearchCategorySelector(
            globalTextSize: textProvider.textSize,
            isDarkMode: isDark,
          ),

          _isAdLoaded
              ? Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1E1E1E)
                  : const Color(0xFFE3E3E3),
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
              top: 12,
              left: 8,
              right: 8,
              bottom: MediaQuery.of(context).padding.bottom > 0
                  ? MediaQuery.of(context).padding.bottom + 8
                  : 12,
            ),
            child: SmallNativeAdWidget(
              onAdLoaded: (loaded) {
                setState(() {
                  _isAdLoaded = loaded;
                });
              },
            ),
          )
              : SmallNativeAdWidget(
            onAdLoaded: (loaded) {
              setState(() {
                _isAdLoaded = loaded;
              });
            },
          ),

          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Explore By Category',
                    style: TextStyle(
                      fontSize: textProvider.textSize + 2,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CatagoryScreen()),
                    );
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      fontSize: textProvider.textSize,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            height: 160,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return GestureDetector(
                  onTap: () =>
                      navigateToCategory(context, category["title"]!),
                  child: Container(
                    width: 130,
                    margin: EdgeInsets.only(
                      left: 10,
                      right: index == categories.length - 1 ? 10 : 0,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      image: DecorationImage(
                        image: AssetImage(category["image"]!),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.6),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              category["title"]!,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: textProvider.textSize,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Flexible(
                            child: Text(
                              "Articles",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: textProvider.textSize - 4,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}


class SearchCategorySelector extends StatefulWidget {
  final double globalTextSize;
  final bool isDarkMode;

  const SearchCategorySelector({
    super.key,
    required this.globalTextSize,
    required this.isDarkMode,
  });

  @override
  _SearchCategorySelectorState createState() => _SearchCategorySelectorState();
}

class _SearchCategorySelectorState extends State<SearchCategorySelector> {
  int selectedIndex = 0;
  final List<String> categories = ['Politics', 'Entertainment', 'Sports'];

  Future<List<Politics>>? _politicsFuture;
  Future<List<Entertainment>>? _entertainmentFuture;
  Future<List<Sports>>? _sportsFuture;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    _politicsFuture = PoliticsRepository().getPolitics();
    _entertainmentFuture = EntertainmentRepository().getEntertainment();
    _sportsFuture = SportsRepository().getSports();
  }

  @override
  Widget build(BuildContext context) {
    final Color categoryBg =
        widget.isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8);
    final Color selectedTabBg =
        widget.isDarkMode ? const Color(0xFF333333) : Colors.white;
    final Color unselectedTextColor =
        widget.isDarkMode ? Colors.grey[400]! : const Color(0xFF929290);
    final Color selectedTextColor =
        widget.isDarkMode ? Colors.white : Colors.black87;
    final Color sectionTitleColor =
        widget.isDarkMode ? Colors.white : Colors.black;
    final Color indicatorColor =
        widget.isDarkMode ? Colors.white : Colors.black;

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            height: 55,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: categoryBg,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(categories.length, (index) {
                final isSelected = selectedIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? selectedTabBg
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color:
                              isSelected
                                  ? selectedTextColor
                                  : unselectedTextColor,
                          fontWeight: FontWeight.w500,
                          fontSize: widget.globalTextSize,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Trending Picks',
                  style: TextStyle(
                    fontSize: widget.globalTextSize + 2,
                    fontWeight: FontWeight.bold,
                    color: sectionTitleColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (selectedIndex == 0)
          FutureBuilder<List<Politics>>(
            future: _politicsFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(
                snapshot,
                indicatorColor,
                widget.isDarkMode,
                context,
              );
            },
          ),
        if (selectedIndex == 1)
          FutureBuilder<List<Entertainment>>(
            future: _entertainmentFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(
                snapshot,
                indicatorColor,
                widget.isDarkMode,
                context,
              );
            },
          ),
        if (selectedIndex == 2)
          FutureBuilder<List<Sports>>(
            future: _sportsFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(
                snapshot,
                indicatorColor,
                widget.isDarkMode,
                context,
              );
            },
          ),
      ],
    );
  }

  Widget buildBubbleLayout<T>(
    AsyncSnapshot<List<T>> snapshot,
    Color indicatorColor,
    bool isDark,
    BuildContext context,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator(color: indicatorColor)),
      );
    } else if (snapshot.hasError) {
      final Color errorBgColor = isDark ? Colors.grey[900]! : Colors.grey[200]!;
      final Color errorIconColor = isDark ? Colors.white60 : Colors.grey[600]!;
      final Color errorTextColor = isDark ? Colors.white : Colors.black;
      final double textSize = widget.globalTextSize;

      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
          decoration: BoxDecoration(
            color: errorBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.wifi_off_rounded, size: 40, color: errorIconColor),
              const SizedBox(height: 12),
              Text(
                "Connection Error",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: textSize,
                  color: errorTextColor,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/downloads');
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: isDark ? Colors.white30 : Colors.black26,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "View Downloads",
                  style: TextStyle(color: errorTextColor),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return Center(
        child: Text(
          'No articles found.',
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
      );
    } else {
      return Center(
        child: SearchTrendingBubbleLayout<T>(
          articles: snapshot.data!,
          getTitle: (item) => (item as dynamic).author,
          getImageUrl: (item) => (item as dynamic).imageUrl,
          getViews: (item) => formatViews((item as dynamic).views),
          globalTextSize: widget.globalTextSize,
          isDarkMode: isDark,
          onTap: (item) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailTechPage(articleId: (item as dynamic).id),
              ),
            );
          },
        ),
      );
    }
  }
}


class SearchTrendingBubbleLayout<T> extends StatelessWidget {
  final List<T> articles;
  final String Function(T) getTitle;
  final String Function(T) getImageUrl;
  final String Function(T) getViews;
  final void Function(T)? onTap;
  final double globalTextSize;
  final bool isDarkMode;

  const SearchTrendingBubbleLayout({
    super.key,
    required this.articles,
    required this.getTitle,
    required this.getImageUrl,
    required this.getViews,
    required this.globalTextSize,
    required this.isDarkMode,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final positions = [
      const Offset(100, 105),
      const Offset(0, 10),
      const Offset(240, 10),
      const Offset(130, 0),
      const Offset(20, 145),
      const Offset(260, 150),
    ];

    final sizes = [155.0, 120.0, 120.0, 90.0, 70.0, 90.0];

    final filledArticles = List.generate(6, (index) {
      if (index < articles.length) return articles[index];
      return null;
    });

    return SizedBox(
      width: double.infinity,
      height: 300,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(6, (index) {
          final item = filledArticles[index];
          final position = positions[index % positions.length];
          final size = sizes[index % sizes.length];
          final isPlaceholder = item == null;
          final title = isPlaceholder ? '' : getTitle(item);
          final views = isPlaceholder ? '0' : getViews(item);
          final imageUrl = isPlaceholder ? '' : getImageUrl(item);

          return Positioned(
            left: position.dx,
            top: position.dy,
            child: GestureDetector(
              onTap: isPlaceholder ? null : () => onTap?.call(item),
              child: SearchBubbleCircleItem(
                name: title,
                views: views,
                imageUrl: imageUrl,
                size: size,
                isPlaceholder: isPlaceholder,
                globalTextSize: globalTextSize,
                isDarkMode: isDarkMode,
              ),
            ),
          );
        }),
      ),
    );
  }
}

class SearchBubbleCircleItem extends StatelessWidget {
  final String name;
  final String views;
  final String imageUrl;
  final double size;
  final bool isPlaceholder;
  final double globalTextSize;
  final bool isDarkMode;

  const SearchBubbleCircleItem({
    super.key,
    required this.name,
    required this.views,
    required this.imageUrl,
    required this.size,
    required this.isPlaceholder,
    required this.globalTextSize,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final nameFontSize = globalTextSize * 0.9;
    final viewsFontSize = globalTextSize * 0.7;
    final placeholderColor =
        isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image:
              isPlaceholder || imageUrl.isEmpty
                  ? AssetImage(
                    'assets/images/placeholder.png',
                  )
                  : NetworkImage(imageUrl) as ImageProvider,
          fit: BoxFit.cover,
          onError:
              (exception, stackTrace) =>
                  {},
        ),
        color:
            (isPlaceholder || imageUrl.isEmpty)
                ? placeholderColor
                : null,
      ),
      child: Stack(
        children: [
          if (isPlaceholder || imageUrl.isEmpty)
            Center(
              child: Icon(
                Icons.broken_image,
                size: size * 0.4,
                color: isDarkMode ? Colors.grey.shade600 : Colors.grey.shade500,
              ),
            ),

          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
          ),

          Center(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Spacer(),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text("By $name"
                        ,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: nameFontSize,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 2),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ),
                  ),
                  SizedBox(height: size * 0.02),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$views Views',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: viewsFontSize,
                          shadows: const [
                            Shadow(color: Colors.black54, blurRadius: 2),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: size * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String formatViews(int views) {
  if (views >= 1000000) return '${(views / 1000000).toStringAsFixed(1)}M';
  if (views >= 1000) return '${(views / 1000).toStringAsFixed(1)}k';
  return views.toString();
}
