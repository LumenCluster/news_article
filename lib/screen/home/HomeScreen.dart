import 'package:article_news/model/technology.dart';
import 'package:article_news/repository/LatestRepository.dart';
import 'package:article_news/repository/TechnologyRepository.dart';
import 'package:article_news/screen/search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../repository/trending_news_repository.dart';
import '../../../model/trending.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../model/SportsModel.dart';
import '../../model/detail_technology.dart';
import '../../model/latest.dart';
import '../../model/politics.dart';
import '../../repository/SportsRepository.dart';
import '../../repository/politics_repository.dart';
import '../DownloadScreen.dart';
import '../settings_screen.dart';
import '../world/TrendingScreen.dart';
import '../bookmark.dart';
import '../detail/detailScreen.dart';
import '../English/englishScreen.dart';
import '../notification.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';


void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;
  final PageController _trendingPageController = PageController(viewportFraction: 0.85);
  final PageController _mainPageController = PageController();
  int _currentTrendingPage = 0;
  bool showSports = false;
  late Future<List<Sports>> _sportsFuture;
  String selectedCategory = '';

  late Future<List<Trending>> _trendingNewsFuture;

  final List<String> _labels = ['Home', 'Search', 'Trending', 'Saved'];
  final List<String> _iconPaths = [
    'assets/images/home.svg',
    'assets/images/explore.svg',
    'assets/images/ttrending.svg',
    'assets/images/ring.svg',
  ];

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _trendingNewsFuture = TrendingNewsRepository().getTrendingNews();
    _sportsFuture = SportsRepository().getSports();
    _pages = [
      _buildHomePageContent(context),
      SearchPage(),
      DownloadScreen(),
      SettingsScreen(),
    ];
  }

  Future<bool> _onWillPop() async {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop(); // Close drawer
      return false;
    }

    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
        _mainPageController.jumpToPage(0);
      });
      return false;
    } else {
      bool shouldExit = await showDialog(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "CRESCENDO NEWS",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                  ),
                ),
                SizedBox(height: 18),
                Image.asset(
                  'assets/images/exit.png',
                  height: 150,
                ),
                SizedBox(height: 16),
                Text(
                  "Are You Sure You Want To Exit App?",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    fontFamily: "Bricolage_Grotesque",
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                Column(
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFF5F5F5),
                        foregroundColor: Color(0xFF0075FF),
                        minimumSize: const Size(210, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: SvgPicture.asset(
                        'assets/images/exit_app.svg',
                        color: Colors.blue,
                        width: 20.0,
                        height: 20.0,
                      ),
                      label: const Text(
                        "Exit",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF0075FF),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                    SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      return shouldExit ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: Colors.white,
        drawer: _buildCustomDrawer(context),
        body: PageView(
          controller: _mainPageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          children: _pages,
        ),
        bottomNavigationBar: Padding(
          // Use 'bottom' from MediaQuery to account for system navigation bar (safe area)
          // We add an extra 16.0 for a visual gap, plus the system's bottom padding.
          // Using context here assumes this widget is inside a Scaffold.
          padding: EdgeInsets.only(
            bottom: 16.0 + MediaQuery.of(context).padding.bottom,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_iconPaths.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: _buildNavItem(index),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),      ),
    );
  }

  Widget _buildHomePageContent(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Custom App Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                  builder: (context) => IconButton(
                    icon: SvgPicture.asset(
                      'assets/images/menu.svg',
                      height: 20,
                      width: 20,
                    ),
                    onPressed: () {
                      Scaffold.of(context).openDrawer();
                    },
                  ),
                ),
                const Text(
                  'CRESCENDO NEWS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                    letterSpacing: 1.5,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => NotificationScreen()),
                    );
                  },
                  child: SvgPicture.asset(
                    'assets/images/ring.svg',
                    height: 20,
                    width: 20,
                  ),
                ),
              ],
            ),
          ),

          // Expanded body content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Top Trending News',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Bricolage_Grotesque",
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => TrendingScreen()),
                              );
                            },
                            child: const Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                fontFamily: "Bricolage_Grotesque",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildTrendingNews(),
                    const SizedBox(height: 10),
                    _buildLiteratureCard(),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text(
                        'Recommended Articles',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Bricolage_Grotesque",
                        ),
                      ),
                    ),
                    CategorySelector(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _mainPageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildNavItem(int index) {
    bool isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
            : const EdgeInsets.all(8),
        decoration: isSelected
            ? BoxDecoration(
          color: Color(0xFF0075FF),
          borderRadius: BorderRadius.circular(30),
        )
            : const BoxDecoration(),
        child: Row(
          children: [
            SvgPicture.asset(
              _iconPaths[index],
              color: isSelected ? Colors.white : Colors.grey,
              width: 20,
              height: 20,
            ),
            if (isSelected)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Text(
                  _labels[index].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }


  Widget _buildCustomDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CRESCENDO NEWS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 32),

                // Drawer items manually placed with same vertical distance
                _buildDrawerItem(context, 'assets/images/trend.svg', 'Download Article', () {
                  Navigator.pushNamed(context, '/trending');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/saved_articles.svg', 'Saved Articles', () {
                  Navigator.pushNamed(context, '/saved');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/world.svg', 'World', () {
                  Navigator.pushNamed(context, '/world');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/entertain.svg', 'Entertainment', () {
                  Navigator.pushNamed(context, '/entertainment');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/economy.svg', 'Economy', () {
                  Navigator.pushNamed(context, '/economy');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/science.svg', 'Science & Tech', () {
                  Navigator.pushNamed(context, '/science');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/edt.svg', 'Editorial', () {
                  Navigator.pushNamed(context, '/travel');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, 'assets/images/english.svg', 'English Literature', () {
                  Navigator.pushNamed(context, '/english');
                }),
                const SizedBox(height: 20),

                _buildDrawerItem(context, Icons.privacy_tip_outlined, 'Privacy Policy', () {
                  _launchPrivacyPolicy();
                }),

                const SizedBox(height: 7),

                // Contact Us — same spacing manually set
                _buildContactUsExpansionTile(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchPrivacyPolicy() async {
    final Uri url = Uri.parse('https://sites.google.com/view/crescendo-privacy-policy/home');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch $url');
    }
  }

  Widget _buildDrawerItem(
      BuildContext context,
      dynamic icon,
      String title,
      VoidCallback onTap, {
        Color iconColor = const Color(0xFF000000), // 👈 default color
      }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 24,
            width: 24,
            child: Center(
              child: icon is String
                  ? (icon.endsWith(".svg")
                  ? SvgPicture.asset(
                icon,
                height: 20,
                width: 20,
                color: iconColor, // 👈 apply here
              )
                  : Image.asset(
                icon,
                height: 20,
                width: 20,
                fit: BoxFit.contain,
                color: iconColor, // 👈 tint image
              ))
                  : Icon(
                icon,
                size: 20,
                color: iconColor, // 👈 apply here
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF000000),
                fontFamily: "Bricolage_Grotesque",
              ),
            ),
          ),
        ],
      ),
    );
  }



// Contact Us section with consistent spacing
  Widget _buildContactUsExpansionTile(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        listTileTheme: const ListTileThemeData(
          dense: true, // Make the tile dense (less vertical space)
          contentPadding: EdgeInsets.zero, // Remove extra padding from ListTile
        ),
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        leading: const Icon(Icons.phone, size: 20, color: Color(0xFF000000)),
        title: const Text(
          'Contact Us',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF000000),
            fontFamily: "Bricolage_Grotesque",
          ),
        ),
        iconColor: const Color(0xFF000000),
        collapsedIconColor: const Color(0xFF000000),
        childrenPadding: const EdgeInsets.only(left: 40, top: 0, bottom: 8),
        children: const [
          Row(
            children: [
              Icon(Icons.email, size: 16, color: Color(0xFF000000)),
              SizedBox(width: 8),
              Text('lumencluster@gmail.com', style: TextStyle(fontSize: 13, color: Color(0xFF000000))),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.phone, size: 16, color: Color(0xFF000000)),
              SizedBox(width: 8),
              Text('+447940935860', style: TextStyle(fontSize: 13, color: Color(0xFF000000))),
            ],
          ),
        ],
      ),
    );
  }





  Widget _buildTrendingNews() {
    return FutureBuilder<List<Trending>>(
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

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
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
                      // Navigate to the detail screen with the article ID
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailTechPage(articleId: article.id),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                              errorWidget: (context, url, error) => Image.asset('assets/images/default_image.png'),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: Colors.black.withOpacity(0.4),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.local_fire_department, color: Colors.orange, size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        'trending #${index + 1}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          fontFamily: "Bricolage_Grotesque",
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  article.name,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    fontFamily: "Bricolage_Grotesque",
                                  ),
                                ),
                                Text(
                                  article.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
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
              ),
            ),
            const SizedBox(height: 10),
            SmoothPageIndicator(
              controller: _trendingPageController,
              count: news.length,
              effect: const WormEffect(
                dotColor: Colors.grey,
                activeDotColor: Colors.blue,
                dotHeight: 8,
                dotWidth: 8,
                spacing: 6,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLiteratureCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          image: const DecorationImage(
            image: AssetImage('assets/images/back.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.black.withOpacity(0.3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'CLASSICS OF LITERATURE',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                      fontFamily: "Bricolage_Grotesque",
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Expanded(
                        child: Text(
                          '"Epic Tales, Iconic Authors: The World Of Classic Literature"',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => EnglishScreen()),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Color(0xFF0075FF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Articles',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                                size: 14,
                              ),
                            ],
                          ),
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
  }





}

class CategorySelector extends StatefulWidget {
  const CategorySelector({Key? key}) : super(key: key);

  @override
  _CategorySelectorState createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  int selectedIndex = 0;
  final List<String> categories = ['For You', 'Sports', 'Politics', 'Technology'];

  Future<List<Sports>>? _sportsFuture;
  Future<List<Latest>>? _latestFuture;
  Future<List<Technology>>? _technologyFuture;
  Future<List<Politics>>? _politicsFuture;

  @override
  void initState() {
    super.initState();
    _latestFuture = LatestRepository().getAllLatest();
    _sportsFuture = SportsRepository().getSports();
    _politicsFuture = PoliticsRepository().getPolitics();
    _technologyFuture = TechnologyRepository().getTechnologies();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(categories.length, (index) {
                bool isSelected = selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedIndex = index;
                        // Avoid redundant fetching
                        if (categories[index] == 'Sports' && _sportsFuture == null) {
                          _sportsFuture = SportsRepository().getSports();
                        } else if (categories[index] == 'For You' && _latestFuture == null) {
                          _latestFuture = LatestRepository().getAllLatest();
                        } else if (categories[index] == 'Technology' && _technologyFuture == null) {
                          _technologyFuture = TechnologyRepository().getTechnologies();
                        } else if (categories[index] == 'Politics' && _politicsFuture == null) {
                          _politicsFuture = PoliticsRepository().getPolitics();
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF0075FF) : const Color(0xFFF6F5F8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : const Color(0xFF929290),
                          fontFamily: "Bricolage_Grotesque",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),

        if (selectedIndex == categories.indexOf('Sports')) ...[
          const SizedBox(height: 16),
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
                return SportsList(articles: snapshot.data!);
              }
            },
          ),
        ],

        if (selectedIndex == categories.indexOf('For You')) ...[
          const SizedBox(height: 16),
          FutureBuilder<List<Latest>>(
            future: _latestFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return const Center(child: Text('Error loading latest news.'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No latest news found.'));
              } else {
                return LatestList(articles: snapshot.data!);
              }
            },
          ),
        ],

        if (selectedIndex == categories.indexOf('Technology')) ...[
          const SizedBox(height: 16),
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
                return TechnologyList(articles: snapshot.data!);
              }
            },
          ),
        ],

        if (selectedIndex == categories.indexOf('Politics')) ...[
          const SizedBox(height: 16),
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
                return PoliticsList(articles: snapshot.data!);
              }
            },
          ),
        ],
      ],
    );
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id),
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
                    // Rounded image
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
                    // Article details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category with dot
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
                          // Title
                          Text(
                            article.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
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
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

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


class SportsList extends StatelessWidget {
  final List<Sports> articles;

  const SportsList({Key? key, required this.articles}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id),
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
                    // Article image with errorBuilder
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Article details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category with dot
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
                          // Title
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
                          // Author and date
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
                builder: (context) => DetailTechPage(articleId: article.id),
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
                    // Rounded Article Image with error handling
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                          );
                        },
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTechPage(articleId: article.id),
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
                    // Rounded Article Image with fallback
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: article.imageUrl,
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 90,
                          height: 90,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Image.asset(
                          'assets/images/entertain.png',
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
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

class ExpandedSection extends StatelessWidget {
  final Widget child;
  final bool expand;

  const ExpandedSection({Key? key, required this.child, this.expand = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return expand
        ? SizedBox(height: MediaQuery.of(context).size.height * 0.5, child: child)
        : child;
  }
}



