import 'package:article_news/model/entertainment.dart';
import 'package:article_news/repository/entertainment_repository.dart';
import 'package:article_news/screen/catagory_screen.dart';
import 'package:article_news/screen/politicsScreen.dart';
import 'package:article_news/screen/sportsScreen.dart';
import 'package:article_news/screen/technologyScreen.dart';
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
import 'HomeScreen.dart';
import 'detailScreen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class SearchPage extends StatelessWidget {
  final List<Map<String, String>> categories = [
    {
      "title": "POLITICS",
      "image": "assets/images/politics.png",
    },
    {
      "title": "SPORTS",
      "image": "assets/images/sports.png"
    },
    {
      "title": "TECHNOLOGY",
      "image": "assets/images/technology.png"
    },
    // Add more if needed
  ];

  void navigateToCategory(BuildContext context, String title) {
    if (title == "POLITICS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => PoliticsScreen()));
    } else if (title == "SPORTS") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => SportsScreen()));
    } else if (title == "TECHNOLOGY") {
      Navigator.push(context, MaterialPageRoute(builder: (_) => TechnologyScreen()));
    }
    // Add more conditions as needed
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
              // Top bar: back button + search field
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
                        MaterialPageRoute(builder: (context) => HomeScreen()), // Replace with your home screen widget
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

              // Scrollable main content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category selector section
                      CategorySelector(),

                      // Explore by category title
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Explore By Category',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => CatagoryScreen()),
                                );
                              },
                              child: const Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Horizontal scroll of categories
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
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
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
                ),
              ),
            ],
          ),
        ),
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
  final List<String> categories = ['Politics', 'Entertaiment', 'Sports'];

  Future<List<Politics>>? _politicsFuture;
  Future<List<Technology>>? _technologyFuture;
  Future<List<Sports>>? _sportsFuture;
  Future<List<Latest>>? _latestFuture;
  Future<List<Entertainment>>? _entertainmentFuture;



  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    _politicsFuture = PoliticsRepository().getPolitics();
    _technologyFuture = TechnologyRepository().getTechnologies();
    _sportsFuture = SportsRepository().getSports();
    _latestFuture = LatestRepository().getAllLatest();
    _entertainmentFuture = EntertainmentRepository().getEntertainment();

  }

  @override
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Selector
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
                      if (categories[index] == 'Sports') {
                        _sportsFuture = SportsRepository().getSports();
                      } else if (categories[index] == 'Entertaiment') {
                        _technologyFuture = TechnologyRepository().getTechnologies();
                      } else if (categories[index] == 'Politics') {
                        _latestFuture = LatestRepository().getAllLatest();
                      }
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

          // Conditionally render bubble layout
          if (selectedIndex == categories.indexOf('Politics'))
            FutureBuilder<List<Politics>>(
              future: _politicsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading politics articles: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No politics articles found.'));
                } else {
                  return Center(
                    child: TrendingBubbleLayout<Politics>(
                      articles: snapshot.data!,
                      getTitle: (item) => item.author,
                      getImageUrl: (item) => item.imageUrl,
                      getViews: (item) => formatViews(item.views),
                    ),
                  );
                }
              },
            ),

          if (selectedIndex == categories.indexOf('Entertaiment'))
            FutureBuilder<List<Entertainment>>(
              future: _entertainmentFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error loading technology news.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No technology news found.'));
                } else {
                  return Center(
                    child: TrendingBubbleLayout<Entertainment>(
                      articles: snapshot.data!,
                      getTitle: (item) => item.author,
                      getImageUrl: (item) => item.imageUrl,
                      getViews: (item) => formatViews(item.views),
                    ),
                  );
                }
              },
            ),

          if (selectedIndex == categories.indexOf('Sports'))
            FutureBuilder<List<Sports>>(
              future: _sportsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error loading sports.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No sports news found.'));
                } else {
                  return Center(
                    child: TrendingBubbleLayout<Sports>(
                      articles: snapshot.data!,
                      getTitle: (item) => item.author,
                      getImageUrl: (item) => item.imageUrl,
                      getViews: (item) => formatViews(item.views),
                    ),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}

class TrendingBubbleLayout<T> extends StatelessWidget {
  final List<T> articles;
  final String Function(T) getTitle;
  final String Function(T) getImageUrl;
  final String Function(T) getViews;

  const TrendingBubbleLayout({
    super.key,
    required this.articles,
    required this.getTitle,
    required this.getImageUrl,
    required this.getViews,
  });

  @override
  Widget build(BuildContext context) {
    // Tighter, more centered positions
    final positions = [
      // const Offset(0, 10),
      // const Offset(130, 0),
      // const Offset(240, 10),
      // const Offset(100, 95),
      // const Offset(20, 145),
      // const Offset(260, 150),

      const Offset(100, 105),
      const Offset(0, 10),
      const Offset(240, 10),
      const Offset(130, 0),
      const Offset(20, 145),
      const Offset(260, 150),
    ];




    final sizes = [155.0, 120.0, 120.0, 90.0, 70.0, 90.0];

    return Center(
      child: SizedBox(
        width: double.infinity, // Match parent
        height: 300,
        child: Stack(
          children: List.generate(articles.length, (index) {
            final article = articles[index];
            final position = positions[index % positions.length];
            final size = sizes[index % sizes.length];

            return Positioned(
              left: position.dx,
              top: position.dy,
              child: BubbleCircleItem(
                name: getTitle(article),
                imageUrl: getImageUrl(article),
                views: getViews(article),
                size: size,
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
  final String imageUrl;
  final String views;
  final double size;

  const BubbleCircleItem({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.views,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final nameFontSize = size * 0.14; // 14% of the circle size
    final viewsFontSize = size * 0.1; // 10% of the circle size

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // Optional: dark gradient for readability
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

class SportsList extends StatelessWidget {
  final List<Sports> articles;

  const SportsList({Key? key, required this.articles}) : super(key: key);

  Widget build(BuildContext context) {
    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            // Navigate to the detail screen with the article ID
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id), // Updated class name
              ),
            );
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Rounded Article Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 4.0),
                                child: Icon(Icons.circle, size: 6, color: Colors.grey),
                              ),
                              Text(
                                article.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Title with underline
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: "Bricolage_Grotesque",
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // Author and Date
                          Row(
                            children: [
                              Text(
                                'By ${article.author}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(article.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey,                                 fontFamily: "Bricolage_Grotesque",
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
              // Divider
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }



  // Helper function to format date as "March 4, 2025"
  static String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }

  static String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}

class LatestList extends StatelessWidget {
  final List<Latest> articles;

  const LatestList({Key? key, required this.articles}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            // Navigate to the detail screen with the article ID
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id), // Updated class name
              ),
            );
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Rounded Article Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Article Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Label with dot
                          Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 4.0),
                                child: Icon(Icons.circle, size: 6, color: Colors.grey),
                              ),
                              Text(
                                article.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Title with underline
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: "Bricolage_Grotesque",
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // Author and Date
                          Row(
                            children: [
                              Text(
                                'By ${article.author}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(article.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey,                                 fontFamily: "Bricolage_Grotesque",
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
              // Divider
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  // Helper function to format date as "March 4, 2025"
  static String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }

  static String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}



class PoliticsList extends StatelessWidget {
  final List<Politics> articles;

  const PoliticsList({Key? key, required this.articles}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            // Navigate to the detail screen with the article ID
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id), // Updated class name
              ),
            );
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Rounded Article Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Article Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Label with dot
                          Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 4.0),
                                child: Icon(Icons.circle, size: 6, color: Colors.grey),
                              ),
                              Text(
                                article.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Title with underline
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: "Bricolage_Grotesque",
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // Author and Date
                          Row(
                            children: [
                              Text(
                                'By ${article.author}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt)),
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
              // Divider
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  // Helper function to format date as "March 4, 2025"
  static String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }

  static String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}

class TechnologyList extends StatelessWidget {
  final List<Technology> articles;

  const TechnologyList({Key? key, required this.articles}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            // Navigate to the detail screen with the article ID
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id), // Updated class name
              ),
            );
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Rounded Article Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Article Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Label with dot
                          Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(right: 4.0),
                                child: Icon(Icons.circle, size: 6, color: Colors.grey),
                              ),
                              Text(
                                article.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Title with underline
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              fontFamily: "Bricolage_Grotesque",
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          // Author and Date
                          Row(
                            children: [
                              Text(
                                'By ${article.author}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              const Spacer(),
                              Text(
                                _formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt)),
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
              // Divider
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  // Helper function to format date as "March 4, 2025"
  static String _formatDate(DateTime date) {
    return "${_monthName(date.month)} ${date.day}, ${date.year}";
  }

  static String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}




