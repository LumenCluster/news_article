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
import 'detailScreen.dart';

class SearchPage extends StatelessWidget {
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
              // Top bar with back + search field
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
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: Colors.grey),
                            ),
                            const Expanded(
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
              Expanded(
                child: CategorySelector(), // your previously built widget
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
  final List<String> categories = ['Politics', 'Technology', 'Sports'];

  // Future<List<Politics>>? _politicsFuture;
  Future<List<Technology>>? _technologyFuture;
  Future<List<Sports>>? _sportsFuture;
  Future<List<Latest>>? _latestFuture;


  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    // _politicsFuture = PoliticsRepository().getPolitics();
    _technologyFuture = TechnologyRepository().getTechnologies();
    _sportsFuture = SportsRepository().getSports();
    _latestFuture = LatestRepository().getAllLatest();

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
                      } else if (categories[index] == 'Technology') {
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
            FutureBuilder<List<Latest>>(
              future: _latestFuture,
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
                    child: TrendingBubbleLayout<Latest>(
                      articles: snapshot.data!,
                      getTitle: (item) => item.author,
                      getImageUrl: (item) => item.imageUrl,
                      getViews: (item) => formatViews(item.views),
                    ),
                  );
                }
              },
            ),

          if (selectedIndex == categories.indexOf('Technology'))
            FutureBuilder<List<Technology>>(
              future: _technologyFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error loading technology news.'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No technology news found.'));
                } else {
                  return Center(
                    child: TrendingBubbleLayout<Technology>(
                      articles: snapshot.data!,
                      getTitle: (item) => item.title,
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
                      getTitle: (item) => item.title,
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
      const Offset(0, 15),
      const Offset(180, 20),
      const Offset(90, 140),
      const Offset(250, 130),
      const Offset(60, 220),
      const Offset(200, 230),
    ];



    final sizes = [120.0, 80.0, 80.0, 70.0, 70.0, 70.0];

    return Center(
      child: SizedBox(
        width: 300, // Smaller area
        height: 240,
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 2),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$views Views',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      shadows: [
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




