import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../data/models/Entertainment.dart';
import '../../data/models/SportsModel.dart';
import '../../data/models/politics.dart';
import '../../data/repository/SportsRepository.dart';
import '../../data/repository/TechnologyRepository.dart';
import '../../data/repository/entertainment_repository.dart';
import '../../data/repository/politics_repository.dart';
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

class Searchtabscreen extends StatefulWidget {
  const Searchtabscreen({super.key});

  @override
  State<Searchtabscreen> createState() => _SearchtabscreenState();
}

class _SearchtabscreenState extends State<Searchtabscreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  List<dynamic> _allArticles = [];
  bool _isLoading = true;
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
      _debounce?.cancel();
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  void _performSearch(String query) {
    final results = _allArticles.where((article) {
      final title = (article as dynamic).title?.toLowerCase() ?? '';
      final author = (article as dynamic).author?.toLowerCase() ?? '';
      return title.contains(query.toLowerCase()) ||
          author.contains(query.toLowerCase());
    }).toList();

    if (!mounted) return;
    setState(() => _searchResults = results);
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

  @override
  Widget build(BuildContext context) {
    final textProvider = context.watch<TextSizeProvider>();
    final isDark = context.watch<ThemeProvider>().isDarkMode;
    final Color textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: _buildSearchBar(context, isDark, textProvider),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _hasError
                  ? _buildError(context, isDark, textProvider.textSize)
                  : _searchController.text.isNotEmpty
                  ? _buildSearchResults(textProvider.textSize, isDark)
                  : _buildDefaultContent(textProvider, textColor, isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark, TextSizeProvider textProvider) {
    return Row(
      children: [
        IconButton(
          icon: SvgPicture.asset(
            'assets/images/back.svg',
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
                (_) => false,
          ),
        ),
        Expanded(
          child: Container(
            height: 55,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: textProvider.textSize),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey : Colors.black54),
                hintText: 'topic, media, or journalist',
                hintStyle: TextStyle(fontSize: textProvider.textSize),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults(double textSize, bool isDark) {
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (_, i) {
        final article = _searchResults[i];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(article.imageUrl, width: 60, height: 60, fit: BoxFit.cover),
          ),
          title: Text(article.title, style: TextStyle(fontSize: textSize)),
          subtitle: Text(article.author ?? '', style: TextStyle(fontSize: textSize - 2)),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailTechPage(articleId: article.id)),
          ),
        );
      },
    );
  }

  Widget _buildDefaultContent(TextSizeProvider textProvider, Color textColor, bool isDark) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchTabCategorySelector(
            globalTextSize: textProvider.textSize,
            isDarkMode: isDark,
          ),
          const SizedBox(height: 30),
          _contentWrapper(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Explore By Category',
                    style: TextStyle(
                      fontSize: textProvider.textSize + 4,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CatagoryScreen())),
                    child: Text('View All', style: TextStyle(fontSize: textProvider.textSize, color: Colors.blue)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _buildCategoryCards(isDark, textProvider.textSize),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildCategoryCards(bool isDark, double textSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isTablet = screenWidth >= 600;
    return SizedBox(
      height: isTablet ? 320 : 210,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: isTablet ? screenWidth * 0.1 : 12),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return GestureDetector(
            onTap: () => navigateToCategory(context, category["title"]!),
            child: Container(
              width: isTablet ? 260 : 170,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                image: DecorationImage(image: AssetImage(category["image"]!), fit: BoxFit.cover),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      category["title"]!,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: textSize + 2),
                    ),
                    Text("Articles", style: TextStyle(color: Colors.white70, fontSize: textSize - 2)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _contentWrapper({required Widget child}) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: child,
      ),
    );
  }

  Widget _buildError(BuildContext context, bool isDark, double size) {
    return Center(
      child: OutlinedButton(
        onPressed: () => Navigator.pushNamed(context, '/downloads'),
        child: const Text('View Downloads'),
      ),
    );
  }
}

class SearchTabCategorySelector extends StatefulWidget {
  final double globalTextSize;
  final bool isDarkMode;

  const SearchTabCategorySelector({super.key, required this.globalTextSize, required this.isDarkMode});

  @override
  _SearchTabCategorySelectorState createState() => _SearchTabCategorySelectorState();
}

class _SearchTabCategorySelectorState extends State<SearchTabCategorySelector> {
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
    final isDark = widget.isDarkMode;
    return Column(
      children: [
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF6F5F8),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: List.generate(categories.length, (index) {
                bool isSelected = selectedIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => selectedIndex = index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? (isDark ? const Color(0xFF333333) : Colors.white) : Colors.transparent,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      categories[index],
                      style: TextStyle(
                        color: isSelected ? (isDark ? Colors.white : Colors.black) : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: widget.globalTextSize,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 30),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Trending Picks',
              style: TextStyle(fontSize: widget.globalTextSize + 6, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _buildFutureContent(),
      ],
    );
  }

  Widget _buildFutureContent() {
    if (selectedIndex == 0) return _buildBubbleFuture(_politicsFuture);
    if (selectedIndex == 1) return _buildBubbleFuture(_entertainmentFuture);
    return _buildBubbleFuture(_sportsFuture);
  }

  Widget _buildBubbleFuture<T>(Future<List<T>>? future) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 350, child: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No Data Available"));
        }
        return SearchTabTrendingBubbleLayout<T>(
          articles: snapshot.data!,
          getTitle: (item) => (item as dynamic).author ?? 'Unknown',
          getImageUrl: (item) => (item as dynamic).imageUrl ?? '',
          getViews: (item) => formatViews((item as dynamic).views ?? 0),
          globalTextSize: widget.globalTextSize,
          isDarkMode: widget.isDarkMode,
          onTap: (item) => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailTechPage(articleId: (item as dynamic).id))),
        );
      },
    );
  }
}

class SearchTabTrendingBubbleLayout<T> extends StatelessWidget {
  final List<T> articles;
  final String Function(T) getTitle;
  final String Function(T) getImageUrl;
  final String Function(T) getViews;
  final void Function(T)? onTap;
  final double globalTextSize;
  final bool isDarkMode;

  const SearchTabTrendingBubbleLayout({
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final centerX = width / 2;
        final bool isTablet = width >= 600;
        final double scale = isTablet ? 1.4 : 1.0;

        // BUBBLE SIZES (Fixed Diameters)
        final sizes = [
          140.0 * scale, // 0: Main large
          110.0 * scale, // 1: Secondary
          110.0 * scale, // 2: Secondary
          85.0 * scale,  // 3: Small
          85.0 * scale,  // 4: Small
          100.0 * scale, // 5: Medium
        ];

        // COORDINATES RECALCULATED (Center Anchor)
        // (centerX + offset.dx, centerY + offset.dy) - (bubbleSize / 2)
        // offsets are distances from the dead center of the cluster
        final offsets = [
          const Offset(0, 0),       // Bubble 0 (Center)
          const Offset(-120, -60),  // Bubble 1 (Top Left)
          const Offset(120, -60),   // Bubble 2 (Top Right)
          const Offset(0, -130),    // Bubble 3 (Top Center)
          const Offset(-110, 100),  // Bubble 4 (Bottom Left)
          const Offset(110, 100),   // Bubble 5 (Bottom Right)
        ];

        return SizedBox(
          height: 420 * scale, // Increased height for iPad spacing
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: List.generate(6, (index) {
              final item = index < articles.length ? articles[index] : null;
              final size = sizes[index];
              final offset = offsets[index];

              // MATH: Calculate position to keep bubble centered on its specific offset
              final double left = centerX + (offset.dx * scale) - (size / 2);
              final double top = (180 * scale) + (offset.dy * scale) - (size / 2);

              return Positioned(
                left: left,
                top: top,
                child: GestureDetector(
                  onTap: item == null ? null : () => onTap?.call(item),
                  child: SearchTabBubbleCircleItem(
                    name: item == null ? '' : getTitle(item),
                    views: item == null ? '0' : getViews(item),
                    imageUrl: item == null ? '' : getImageUrl(item),
                    size: size,
                    isPlaceholder: item == null,
                    globalTextSize: globalTextSize,
                    isDarkMode: isDarkMode,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class SearchTabBubbleCircleItem extends StatelessWidget {
  final String name;
  final String views;
  final String imageUrl;
  final double size;
  final bool isPlaceholder;
  final double globalTextSize;
  final bool isDarkMode;

  const SearchTabBubbleCircleItem({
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDarkMode ? Colors.grey[850] : Colors.grey[200],
        image: (!isPlaceholder && imageUrl.isNotEmpty)
            ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
            : const DecorationImage(image: AssetImage('assets/images/placeholder.png'), fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                begin: Alignment.bottomCenter,
                end: Alignment.center,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!isPlaceholder) ...[
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: size * 0.11,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$views Views',
                    style: TextStyle(color: Colors.white70, fontSize: size * 0.085),
                  ),
                  SizedBox(height: size * 0.08),
                ]
              ],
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
