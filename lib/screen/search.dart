import 'package:article_news/model/entertainment.dart';
import 'package:article_news/repository/entertainment_repository.dart';
import 'package:article_news/screen/catagory_screen.dart';
import 'package:article_news/screen/politicsScreen.dart';
import 'package:article_news/screen/sportsWebScreen/sportsScreen.dart';
import 'package:article_news/screen/technology/technologyScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../model/SportsModel.dart';
import '../model/latest.dart';
import '../model/politics.dart';
import '../model/technology.dart';
import '../repository/LatestRepository.dart';
import '../repository/SportsRepository.dart';
import '../repository/TechnologyRepository.dart';
import '../repository/politics_repository.dart';
import 'home/HomeScreen.dart';
import 'detail/detailScreen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  List<dynamic> _allArticles = [];

  final List<Map<String, String>> categories = [
    {"title": "POLITICS", "image": "assets/images/politics.png"},
    {"title": "SPORTS", "image": "assets/images/sports.png"},
    {"title": "TECHNOLOGY", "image": "assets/images/technology.png"},
  ];

  @override
  void initState() {
    super.initState();
    _loadArticles();
    _searchController.addListener(() {
      _performSearch(_searchController.text);
    });
  }

  Future<void> _loadArticles() async {
    final politics = await PoliticsRepository().getPolitics();
    final sports = await SportsRepository().getSports();
    final tech = await TechnologyRepository().getTechnologies();

    setState(() {
      _allArticles = [...politics, ...sports, ...tech];
    });
  }

  void _performSearch(String query) {
    final results = _allArticles.where((article) {
      final title = (article as dynamic).title?.toLowerCase() ?? '';
      final author = (article as dynamic).author?.toLowerCase() ?? '';
      return title.contains(query.toLowerCase()) || author.contains(query.toLowerCase());
    }).toList();

    setState(() {
      _searchResults = results;
    });
  }

  void navigateToCategory(BuildContext context, String title) {
    if (title == "POLITICS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => PoliticsScreen()));
    } else if (title == "SPORTS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => SportsScreen()));
    } else if (title == "TECHNOLOGY") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => TechnologyScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
                      color: Colors.black87,
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => HomeScreen()),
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
                          color: const Color(0xFFF6F5F8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: Colors.grey),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: const InputDecoration(
                                  hintText: 'topic, media, or journalist',
                                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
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
                child: _searchController.text.isNotEmpty
                    ? _buildSearchResults()
                    : _buildDefaultContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return _searchResults.isEmpty
        ? const Center(child: Text("No results found"))
        : ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final article = _searchResults[index] as dynamic;
        return ListTile(
          leading: Image.network(article.imageUrl, width: 60, fit: BoxFit.cover),
          title: Text(article.title ?? ''),
          subtitle: Text(article.author ?? ''),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DetailTechPage(articleId: article.id)),
            );
          },
        );
      },
    );
  }

  Widget _buildDefaultContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategorySelector(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Explore By Category',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CatagoryScreen()));
                  },
                  child: const Text(
                    'View All',
                    style: TextStyle(fontSize: 14, color: Colors.blue),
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
                  onTap: () => navigateToCategory(context, category["title"]!),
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
                          Text(
                            category["title"]!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "100+ Articles",
                            style: TextStyle(color: Colors.white70, fontSize: 12),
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



class CategorySelector extends StatefulWidget {
  @override
  _CategorySelectorState createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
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
    return Column(
      children: [
        Container(
          height: 45,
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F5F8),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(categories.length, (index) {
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    categories[index],
                    style: TextStyle(
                      color: isSelected ? Colors.black87 : const Color(0xFF929290),
                      fontWeight: FontWeight.w500,
                      fontFamily: "Bricolage_Grotesque",
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Trending Picks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 16),

        if (selectedIndex == 0)
          FutureBuilder<List<Politics>>(
            future: _politicsFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(snapshot);
            },
          ),
        if (selectedIndex == 1)
          FutureBuilder<List<Entertainment>>(
            future: _entertainmentFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(snapshot);
            },
          ),
        if (selectedIndex == 2)
          FutureBuilder<List<Sports>>(
            future: _sportsFuture,
            builder: (context, snapshot) {
              return buildBubbleLayout(snapshot);
            },
          ),
      ],
    );
  }

  Widget buildBubbleLayout<T>(AsyncSnapshot<List<T>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    } else if (snapshot.hasError) {
      return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: Colors.red)));
    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return const Center(child: Text('No articles found.'));
    } else {
      return Center(
        child: TrendingBubbleLayout<T>(
          articles: snapshot.data!,
          getTitle: (item) => (item as dynamic).author,
          getImageUrl: (item) => (item as dynamic).imageUrl,
          getViews: (item) => formatViews((item as dynamic).views),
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


class TrendingBubbleLayout<T> extends StatelessWidget {
  final List<T> articles;
  final String Function(T) getTitle;
  final String Function(T) getImageUrl;
  final String Function(T) getViews;
  final void Function(T)? onTap;

  const TrendingBubbleLayout({
    super.key,
    required this.articles,
    required this.getTitle,
    required this.getImageUrl,
    required this.getViews,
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

    // Ensure we have exactly 6 items (real + placeholders)
    final filledArticles = List.generate(6, (index) {
      if (index < articles.length) {
        return articles[index];
      } else {
        return null; // Placeholder
      }
    });

    return Center(
      child: SizedBox(
        width: double.infinity,
        height: 300,
        child: Stack(
          children: List.generate(6, (index) {
            final item = filledArticles[index];
            final position = positions[index % positions.length];
            final size = sizes[index % sizes.length];

            final isPlaceholder = item == null;

            final title = isPlaceholder ? 'Coming Soon' : getTitle(item);
            final views = isPlaceholder ? '0' : getViews(item);
            final imageUrl = isPlaceholder ? '' : getImageUrl(item);

            return Positioned(
              left: position.dx,
              top: position.dy,
              child: GestureDetector(
                onTap: isPlaceholder ? null : () => onTap?.call(item),
                child: BubbleCircleItem(
                  name: title,
                  views: views,
                  imageUrl: imageUrl,
                  size: size,
                  isPlaceholder: isPlaceholder,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class BubbleCircleItem extends StatelessWidget {
  final String name;
  final String views;
  final String imageUrl;
  final double size;
  final bool isPlaceholder;

  const BubbleCircleItem({
    super.key,
    required this.name,
    required this.views,
    required this.imageUrl,
    required this.size,
    required this.isPlaceholder,
  });

  @override
  Widget build(BuildContext context) {
    final nameFontSize = size * 0.14;
    final viewsFontSize = size * 0.1;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: isPlaceholder || imageUrl.isEmpty
              ? const AssetImage('assets/images/entertain.png')
              : NetworkImage(imageUrl) as ImageProvider,
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.center,
                colors: [
                  Colors.black.withOpacity(0.6),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: nameFontSize,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 2),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: size * 0.01),
                  Text(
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



// Format views like: 1.2k, 3.4M etc.
String formatViews(int views) {
  if (views >= 1000000) {
    return '${(views / 1000000).toStringAsFixed(1)}M';
  } else if (views >= 1000) {
    return '${(views / 1000).toStringAsFixed(1)}k';
  }
  return views.toString();
}




