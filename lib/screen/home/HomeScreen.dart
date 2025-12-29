import 'package:article_news/model/technology.dart';
import 'package:article_news/repository/LatestRepository.dart';
import 'package:article_news/repository/TechnologyRepository.dart';
import 'package:article_news/screen/search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../repository/trending_news_repository.dart';
import '../../../model/trending.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../main.dart';
import '../../model/SportsModel.dart';
import '../../model/detail_technology.dart';
import '../../model/latest.dart';
import '../../model/politics.dart';
import '../../provider/TextSizeProvider.dart';
import '../../provider/ThemeProvider.dart';
import '../../repository/SportsRepository.dart';
import '../../repository/politics_repository.dart';
import '../DownloadScreen.dart';
import '../ForYouScreen.dart';
import '../settings_screen.dart';
import '../world/TrendingScreen.dart';
import '../bookmark.dart';
import '../detail/detailScreen.dart';
import '../English/englishScreen.dart';
import '../notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart'; // ✅ ADDED

import '../catagory_screen.dart'; // Ensure this import exists if CategorySelector is in a separate file

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _selectedIndex = 0;
  final PageController _trendingPageController = PageController(
    viewportFraction: 0.85,
  );
  final PageController _mainPageController = PageController();
  int _currentTrendingPage = 0;
  bool showSports = false;
  late Future<List<Sports>> _sportsFuture;
  String selectedCategory = '';
  bool _widgetUpdated = false; // prevents multiple widget updates
  late Future<List<Trending>> _trendingNewsFuture;

  final List<String> _labels = ['Home', 'Search', 'Download', 'Settings'];

  final List<String> _iconPaths = [
    'assets/images/home.svg',
    'assets/images/explore.svg',
    'assets/images/foryou.svg',
    'assets/images/set.svg',
  ];
  bool personalizedAlerts = false;
  List<String> selectedCategories = [];

  @override
  void initState() {
    super.initState();

    _trendingNewsFuture = TrendingNewsRepository().getTrendingNews();
    _sportsFuture = SportsRepository().getSports();

    _loadUserPreferences(); // ✅ LOAD SETTINGS
  }
  // ================== ✅ ADDED FUNCTION ==================
  Future<void> _sendTrendingToWidget(Trending article) async {
    await HomeWidget.saveWidgetData<String>(
      'widget_title',
      article.title,
    );

    await HomeWidget.saveWidgetData<String>(
      'widget_author',
      article.author,
    );

    await HomeWidget.updateWidget(
      iOSName: 'HomeWidget',
    );
  }

  Future<void> _loadUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      personalizedAlerts = prefs.getBool('personalizedAlerts') ?? false;
      selectedCategories = prefs.getStringList('selectedCategories') ?? [];

      // ✅ Auto-select first chosen category for CategorySelector
      if (personalizedAlerts && selectedCategories.isNotEmpty) {
        selectedCategory = selectedCategories.first;
      }
    });
  }

  bool get isDark =>
      Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
  Color get bgColor => isDark ? const Color(0xFF121212) : Colors.white;
  Color get textColor => isDark ? Colors.white : Colors.black;
  Color get cardColor => isDark ? const Color(0xFF1E1E1E) : Colors.white;
  Color get iconColor => isDark ? Colors.white : Colors.black;

  Future<bool> _onWillPop() async {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
      return false;
    }

    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
        _mainPageController.jumpToPage(0);
      });
      return false;
    }

    // Access current theme state for the dialog
    final isDarkMode =
        Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
    final dialogBg = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final dialogText = isDarkMode ? Colors.white : Colors.black;

    bool shouldExit = await showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: dialogBg,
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
                      color: dialogText,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Image.asset('assets/images/exit.png', height: 150),
                  const SizedBox(height: 16),
                  Text(
                    "Are You Sure You Want To Exit App?",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Bricolage_Grotesque",
                      color: dialogText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Column(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDarkMode
                                  ? const Color(0xFF333333)
                                  : const Color(0xFFF5F5F5),
                          foregroundColor: const Color(0xFF0075FF),
                          minimumSize: const Size(210, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: SvgPicture.asset(
                          'assets/images/exit_app.svg',
                          color: Colors.blue,
                          width: 20,
                          height: 20,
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
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          "Cancel",
                          style: TextStyle(fontSize: 14, color: dialogText),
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

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    // Define colors based on theme
    final Color backgroundColor =
        isDarkMode ? const Color(0xFF121212) : Colors.white;
    final Color navBarColor =
        isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    final List<Widget> pages = [
      _buildHomePageContent(textProvider, isDarkMode),
      SearchPage(),
      ForYouScreen(),
      SettingsScreen(), // Settings screen handles its own dark mode via provider
    ];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: backgroundColor,
        drawer: _buildCustomDrawer(context, isDarkMode),
        body: PageView(
          controller: _mainPageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _selectedIndex = index),
          children: pages,
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(
            bottom: 16.0 + MediaQuery.of(context).padding.bottom,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: navBarColor,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: isDarkMode ? Colors.black54 : Colors.black12,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    _iconPaths.length,
                    (index) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: _buildNavItem(index, isDarkMode),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomePageContent(TextSizeProvider textProvider, bool isDarkMode) {
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final iconColor = isDarkMode ? Colors.white : Colors.black;
    // Define the fixed color for the notification ring icon
    const Color ringIconColor = Color(
      0xFFFFA44F,
    ); // The requested color (#FFA44F)

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AppBar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                  builder:
                      (context) => IconButton(
                        icon: SvgPicture.asset(
                          'assets/images/menu.svg',
                          height: 20,
                          width: 20,
                          color: iconColor, // Dynamic color (white/black)
                        ),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                ),
                Text(
                  'CRESCENDO NEWS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                    // letterSpacing: 1.5,
                    fontSize: textProvider.textSize + 5,
                    color: textColor, // Dynamic color (white/black)
                  ),
                ),
                GestureDetector(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationScreen(),
                        ),
                      ),
                  child: SvgPicture.asset(
                    'assets/images/ring.svg',
                    height: 20,
                    width: 20,
                    color: ringIconColor, // Fixed color: #FFA44F for both modes
                  ),
                ),
              ],
            ),
          ),

          // Body
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trending section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Top Trending News',
                            style: TextStyle(
                              fontSize: textProvider.textSize,
                              fontWeight: FontWeight.bold,
                              fontFamily: "Bricolage_Grotesque",
                              color: textColor, // Dynamic color (white/black)
                            ),
                          ),
                          GestureDetector(
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => const TrendingScreen(),
                                  ),
                                ),
                            child: Text(
                              'View All',
                              style: TextStyle(
                                fontSize: textProvider.textSize,
                                color:
                                    Colors
                                        .grey, // Note: This remains grey in both modes
                                fontFamily: "Bricolage_Grotesque",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // NOTE: _buildTrendingNews and other custom widgets need to handle isDarkMode internally
                    _buildTrendingNews(isDarkMode),
                    const SizedBox(height: 10),
                    _buildLiteratureCard(),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Text(
                        'Recommended Articles',
                        style: TextStyle(
                          fontSize: textProvider.textSize,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Bricolage_Grotesque",
                          color: textColor, // Dynamic color (white/black)
                        ),
                      ),
                    ),
                    // Ensure CategorySelector handles theme internally or via inherited Theme
                    const CategorySelector(),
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
// After Changes
  Widget _buildTrendingNews(bool isDarkMode) {
    final tagBgColor = isDarkMode ? Colors.grey[800] : Colors.white;
    final tagTextColor = isDarkMode ? Colors.white : Colors.black;
    final textProvider = Provider.of<TextSizeProvider>(context);

    return FutureBuilder<List<Trending>>(
      future: _trendingNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return const SizedBox(height: 220);
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No trending news available.'),
          );
        }

        final news = snapshot.data!;

        // ================== ✅ ADDED (LOGIC ONLY) ==================
        if (!_widgetUpdated && news.isNotEmpty) {
          _widgetUpdated = true;
          _sendTrendingToWidget(news.first);
        }
        // ==========================================================

        return Column(
          children: [
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _trendingPageController,
                itemCount: news.length,
                onPageChanged: (index) {
                  setState(() => _currentTrendingPage = index);
                },
                itemBuilder: (context, index) {
                  final article = news[index];

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailTechPage(articleId: article.id),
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
                              errorWidget: (c, u, e) =>
                                  Image.asset('assets/images/default_image.png'),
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tagBgColor,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.local_fire_department,
                                        color: Colors.orange,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'trending #${index + 1}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: textProvider.textSize,
                                          fontFamily: "Bricolage_Grotesque",
                                          color: tagTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  article.title,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: textProvider.textSize,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat.yMMMd().format(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      article.createdAt,
                                    ),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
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


// real one


//   Widget _buildTrendingNews(bool isDarkMode) {
//     // For the "trending" tag inside the image card
//     final tagBgColor = isDarkMode ? Colors.grey[800] : Colors.white;
//     final tagTextColor = isDarkMode ? Colors.white : Colors.black;
//     final textProvider = Provider.of<TextSizeProvider>(context);
//
//     return FutureBuilder<List<Trending>>(
//       future: _trendingNewsFuture,
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Padding(
//             padding: EdgeInsets.all(16.0),
//             child: Center(child: CircularProgressIndicator()),
//           );
//
//           // ---------------------------------------------------------
//           // UPDATED SECTION: Handle No Internet / Error State
//           // ---------------------------------------------------------
//         } else if (snapshot.hasError) {
//           return Container(
//             height: 220, // Fixed height to match the slider look
//             width: double.infinity,
//             margin: const EdgeInsets.all(16.0),
//             decoration: BoxDecoration(
//               color: isDarkMode ? Colors.grey[900] : Colors.grey[200],
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(
//                 color: isDarkMode ? Colors.white10 : Colors.black12,
//               ),
//             ),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.wifi_off_rounded,
//                   size: 40,
//                   color: isDarkMode ? Colors.white60 : Colors.grey[600],
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   "No Internet Connection",
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: textProvider.textSize,
//                     color: isDarkMode ? Colors.white : Colors.black,
//                     fontFamily: "Bricolage_Grotesque",
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Text(
//                     "Go to download screen to see your downloaded articles",
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: textProvider.textSize * 0.9,
//                       color: isDarkMode ? Colors.white70 : Colors.black54,
//                       fontFamily: "Bricolage_Grotesque",
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 // Optional: Add a button to navigate directly
//                 OutlinedButton(
//                   onPressed: () {
//                     // Navigate to your Download Screen here
//                     Navigator.pushNamed(context, '/downloads');
//
//                     // Navigator.push(context, MaterialPageRoute(builder: (c) => YourDownloadPage()));
//                   },
//                   style: OutlinedButton.styleFrom(
//                     side: BorderSide(
//                       color: isDarkMode ? Colors.white30 : Colors.black26,
//                     ),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   child: Text(
//                     "Go to Downloads",
//                     style: TextStyle(
//                       color: isDarkMode ? Colors.white : Colors.black,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//           // ---------------------------------------------------------
//           // END UPDATED SECTION
//           // ---------------------------------------------------------
//         } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//           return const Padding(
//             padding: EdgeInsets.all(16.0),
//             child: Text('No trending news available.'),
//           );
//         }
//
//         final news = snapshot.data!;
//
//         return Column(
//           children: [
//             SizedBox(
//               height: 220,
//               child: PageView.builder(
//                 controller: _trendingPageController,
//                 itemCount: news.length,
//                 onPageChanged: (index) {
//                   setState(() {
//                     _currentTrendingPage = index;
//                   });
//                 },
//                 itemBuilder: (context, index) {
//                   final article = news[index];
//
//                   return GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder:
//                               (context) =>
//                               DetailTechPage(articleId: article.id),
//                         ),
//                       );
//                     },
//                     child: Container(
//                       margin: const EdgeInsets.only(right: 12),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Stack(
//                         children: [
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(20),
//                             child: CachedNetworkImage(
//                               imageUrl: article.imageUrl,
//                               width: double.infinity,
//                               height: double.infinity,
//                               fit: BoxFit.cover,
//                               placeholder:
//                                   (context, url) => const Center(
//                                 child: CircularProgressIndicator(),
//                               ),
//                               errorWidget:
//                                   (context, url, error) => Image.asset(
//                                 'assets/images/default_image.png',
//                               ),
//                             ),
//                           ),
//                           Container(
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(20),
//                               color: Colors.black.withOpacity(0.4),
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 10,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: tagBgColor,
//                                     borderRadius: BorderRadius.circular(30),
//                                   ),
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       const Icon(
//                                         Icons.local_fire_department,
//                                         color: Colors.orange,
//                                         size: 16,
//                                       ),
//                                       const SizedBox(width: 4),
//                                       Text(
//                                         'trending #${index + 1}',
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: textProvider.textSize,
//                                           fontFamily: "Bricolage_Grotesque",
//                                           color: tagTextColor,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const Spacer(),
//                                 Text(
//                                   article.name,
//                                   style: TextStyle(
//                                     fontSize: textProvider.textSize,
//                                     color: Colors.white70,
//                                     fontFamily: "Bricolage_Grotesque",
//                                   ),
//                                 ),
//                                 Text(
//                                   article.title,
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: textProvider.textSize,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 const SizedBox(height: 6),
//                                 Row(
//                                   mainAxisAlignment:
//                                   MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     Text(
//                                       'By ${article.author}',
//                                       style: TextStyle(
//                                         fontSize: textProvider.textSize,
//                                         color: Colors.white70,
//                                         fontFamily: "Bricolage_Grotesque",
//                                       ),
//                                     ),
//                                     Text(
//                                       DateFormat.yMMMd().format(
//                                         DateTime.fromMillisecondsSinceEpoch(
//                                           article.createdAt,
//                                         ),
//                                       ),
//                                       style: const TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.white70,
//                                         fontFamily: "Bricolage_Grotesque",
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//             const SizedBox(height: 10),
//             SmoothPageIndicator(
//               controller: _trendingPageController,
//               count: news.length,
//               effect: const WormEffect(
//                 dotColor: Colors.grey,
//                 activeDotColor: Colors.blue,
//                 dotHeight: 8,
//                 dotWidth: 8,
//                 spacing: 6,
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

  Widget _buildNavItem(int index, bool isDarkMode) {
    final bool isSelected = _selectedIndex == index;
    // If selected, keep white icon (on blue bg). If not, grey.
    final Color itemColor = isSelected ? Colors.white : Colors.grey;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        _mainPageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding:
            isSelected
                ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                : const EdgeInsets.all(8),
        decoration:
            isSelected
                ? BoxDecoration(
                  color: const Color(0xFF0075FF),
                  borderRadius: BorderRadius.circular(30),
                )
                : const BoxDecoration(),
        child: Row(
          children: [
            SvgPicture.asset(
              _iconPaths[index],
              color: itemColor,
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

  Widget _buildCustomDrawer(BuildContext context, bool isDarkMode) {
    final bgColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : const Color(0xFF000000);
    final iconColor = isDarkMode ? Colors.white : const Color(0xFF000000);

    return Drawer(
      backgroundColor: bgColor,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 26.0,
              vertical: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CRESCENDO NEWS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                    letterSpacing: 1.5,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 32),

                _buildDrawerItem(
                  context,
                  'assets/images/trend.svg',
                  'Download Article',
                  () {
                    Navigator.pushNamed(context, '/trending');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/saved_articles.svg',
                  'Saved Articles',
                  () {
                    Navigator.pushNamed(context, '/saved');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/world.svg',
                  'World',
                  () {
                    Navigator.pushNamed(context, '/world');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/entertain.svg',
                  'Entertainment',
                  () {
                    Navigator.pushNamed(context, '/entertainment');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/economy.svg',
                  'Economy',
                  () {
                    Navigator.pushNamed(context, '/economy');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/science.svg',
                  'Science & Tech',
                  () {
                    Navigator.pushNamed(context, '/science');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/edt.svg',
                  'Editorial',
                  () {
                    Navigator.pushNamed(context, '/travel');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/english.svg',
                  'English Literature',
                  () {
                    Navigator.pushNamed(context, '/english');
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  () {
                    _launchPrivacyPolicy();
                  },
                  textColor: textColor,
                  iconColor: iconColor,
                ),

                const SizedBox(height: 7),

                // Note: _buildContactUsExpansionTile wasn't provided in the snippet.
                // Assuming it handles its own theme or needs similar parameters passed.
                // _buildContactUsExpansionTile(context),
                // If needed, wrap it or pass colors to it.
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchPrivacyPolicy() async {
    final Uri url = Uri.parse(
      'https://sites.google.com/view/crescendo-news/home',
    );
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
    Color iconColor = const Color(0xFF000000),
    Color textColor = const Color(0xFF000000),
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
              child:
                  icon is String
                      ? (icon.endsWith(".svg")
                          ? SvgPicture.asset(
                            icon,
                            height: 20,
                            width: 20,
                            color: iconColor,
                          )
                          : Image.asset(
                            icon,
                            height: 20,
                            width: 20,
                            fit: BoxFit.contain,
                            color: iconColor,
                          ))
                      : Icon(icon, size: 20, color: iconColor),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontFamily: "Bricolage_Grotesque",
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildLiteratureCard() {
    final textProvider = Provider.of<TextSizeProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 120), // ← FIXED OVERFLOW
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
                mainAxisSize: MainAxisSize.min, // ← FIX OVERFLOW
                children: [
                  Text(
                    'CLASSICS OF LITERATURE',
                    style: TextStyle(
                      fontSize: textProvider.textSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                      fontFamily: "Bricolage_Grotesque",
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          '"Epic Tales, Iconic Authors: The World Of Classic Literature"',
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: Colors.white,
                          ),
                          maxLines: 3, // ← increased line limit
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EnglishScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF0075FF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Articles',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: textProvider.textSize,
                                  fontFamily: "Bricolage_Grotesque",
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(width: 6),
                              const Icon(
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
  const CategorySelector({super.key});

  @override
  _CategorySelectorState createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  int selectedIndex = 0;
  final List<String> categories = [
    'For You',
    'Sports',
    'Politics',
    'Technology',
  ];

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

  // --- REUSABLE ERROR WIDGET FOR NO INTERNET ---
  Widget _buildErrorPlaceholder(
    bool isDark,
    double textSize,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 20.0),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            size: 40,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
          const SizedBox(height: 12),
          Text(
            "Connection Error",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: textSize,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Please check your network. Go to download screen to see your downloaded articles.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: textSize * 0.9,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              // TODO: Add navigation logic to your download screen here
              Navigator.pushNamed(context, '/downloads');

              // Example: Navigator.of(context).push(MaterialPageRoute(builder: (_) => DownloadPage()));
            },
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              "View Downloads",
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
          ),
        ],
      ),
    );
  }
  // ---------------------------------------------

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    // Access ThemeProvider
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    // Define dynamic colors
    final Color unselectedBgColor =
        isDark ? const Color(0xFF333333) : const Color(0xFFF6F5F8);
    final Color unselectedTextColor =
        isDark ? Colors.grey[400]! : const Color(0xFF929290);
    final Color infoTextColor = isDark ? Colors.white : Colors.black;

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
                        if (categories[index] == 'Sports' &&
                            _sportsFuture == null) {
                          _sportsFuture = SportsRepository().getSports();
                        } else if (categories[index] == 'For You' &&
                            _latestFuture == null) {
                          _latestFuture = LatestRepository().getAllLatest();
                        } else if (categories[index] == 'Technology' &&
                            _technologyFuture == null) {
                          _technologyFuture =
                              TechnologyRepository().getTechnologies();
                        } else if (categories[index] == 'Politics' &&
                            _politicsFuture == null) {
                          _politicsFuture = PoliticsRepository().getPolitics();
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 10.0,
                      ),
                      decoration: BoxDecoration(
                        // Blue if selected, otherwise dynamic grey based on theme
                        color:
                            isSelected
                                ? const Color(0xFF0075FF)
                                : unselectedBgColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          // White if selected, otherwise dynamic grey
                          color:
                              isSelected ? Colors.white : unselectedTextColor,
                          fontFamily: "Bricolage_Grotesque",
                          fontWeight: FontWeight.w500,
                          fontSize: textProvider.textSize,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),

        // --- FutureBuilder for Sports ---
        if (selectedIndex == categories.indexOf('Sports')) ...[
          const SizedBox(height: 16),
          FutureBuilder<List<Sports>>(
            future: _sportsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                // MODIFIED: Show custom error placeholder
                return _buildErrorPlaceholder(
                  isDark,
                  textProvider.textSize,
                  context,
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'No sports news found.',
                    style: TextStyle(color: infoTextColor),
                  ),
                );
              } else {
                return SportsList(
                  articles: snapshot.data!,
                  textSize: textProvider.textSize,
                );
              }
            },
          ),
        ],

        // --- FutureBuilder for For You (Latest) ---
        if (selectedIndex == categories.indexOf('For You')) ...[
          const SizedBox(height: 16),
          FutureBuilder<List<Latest>>(
            future: _latestFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                // MODIFIED: Show custom error placeholder
                return _buildErrorPlaceholder(
                  isDark,
                  textProvider.textSize,
                  context,
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'No latest news found.',
                    style: TextStyle(color: infoTextColor),
                  ),
                );
              } else {
                return LatestList(
                  articles: snapshot.data!,
                  textSize: textProvider.textSize,
                );
              }
            },
          ),
        ],

        // --- FutureBuilder for Technology ---
        if (selectedIndex == categories.indexOf('Technology')) ...[
          const SizedBox(height: 16),
          FutureBuilder<List<Technology>>(
            future: _technologyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                // MODIFIED: Show custom error placeholder
                return _buildErrorPlaceholder(
                  isDark,
                  textProvider.textSize,
                  context,
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'No technology news found.',
                    style: TextStyle(color: infoTextColor),
                  ),
                );
              } else {
                return TechnologyList(
                  articles: snapshot.data!,
                  textSize: textProvider.textSize,
                );
              }
            },
          ),
        ],

        // --- FutureBuilder for Politics ---
        if (selectedIndex == categories.indexOf('Politics')) ...[
          const SizedBox(height: 16),
          FutureBuilder<List<Politics>>(
            future: _politicsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                // MODIFIED: Show custom error placeholder
                return _buildErrorPlaceholder(
                  isDark,
                  textProvider.textSize,
                  context,
                );
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Text(
                    'No politics articles found.',
                    style: TextStyle(color: infoTextColor),
                  ),
                );
              } else {
                return PoliticsList(
                  articles: snapshot.data!,
                  textSize: textProvider.textSize,
                );
              }
            },
          ),
        ],
      ],
    );
  }
}

class SportsList extends StatelessWidget {
  final List<Sports> articles;
  final double? textSize; // global text size

  const SportsList({super.key, required this.articles, this.textSize});

  @override
  Widget build(BuildContext context) {
    final double defaultTextSize = textSize ?? 14; // fallback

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Article Image with error fallback
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          article.imageUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Article Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category with dot
                            Row(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(right: 4.0),
                                  child: Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: Colors.grey,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    article.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // Title
                            Text(
                              article.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: defaultTextSize + 2,
                                fontFamily: "Bricolage_Grotesque",
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Author and Date
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'By ${article.author}',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(article.createdAt),
                                  style: TextStyle(
                                    fontSize: defaultTextSize - 2,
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
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

class PoliticsList extends StatelessWidget {
  final List<Politics> articles;
  final double? textSize; // Global text size

  const PoliticsList({super.key, required this.articles, this.textSize});

  @override
  Widget build(BuildContext context) {
    final double defaultTextSize = textSize ?? 14;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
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
                            // Category row
                            Row(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(right: 4.0),
                                  child: Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: Colors.grey,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    article.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            // Title
                            Text(
                              article.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: defaultTextSize + 2,
                                fontWeight: FontWeight.bold,
                                fontFamily: "Bricolage_Grotesque",
                                decoration: TextDecoration.underline,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Author + Date
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    "By ${article.author}",
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      article.createdAt,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: defaultTextSize - 2,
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
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  // Format Date
  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

class LatestList extends StatelessWidget {
  final List<Latest> articles;
  final double? textSize; // Global text size

  const LatestList({super.key, required this.articles, this.textSize});

  @override
  Widget build(BuildContext context) {
    final double defaultTextSize = textSize ?? 14;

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Thumbnail Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          article.imageUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.broken_image,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Article Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Category Row
                            Row(
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(right: 4.0),
                                  child: Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: Colors.grey,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    article.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            // Title
                            Text(
                              article.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: defaultTextSize + 2,
                                fontFamily: "Bricolage_Grotesque",
                                decoration: TextDecoration.underline,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Author + Date
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'By ${article.author}',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(
                                    article.createdAt,
                                  ), // ⬅️ CORRECT NOW
                                  style: TextStyle(
                                    fontSize: defaultTextSize - 2,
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

              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  // Format Date
  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

class TechnologyList extends StatelessWidget {
  final List<Technology> articles;
  final double? textSize; // add global text size

  const TechnologyList({super.key, required this.articles, this.textSize});

  @override
  Widget build(BuildContext context) {
    final double defaultTextSize = textSize ?? 14; // fallback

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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          placeholder:
                              (context, url) => Container(
                                width: 90,
                                height: 90,
                                color: Colors.grey.shade200,
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                          errorWidget:
                              (context, url, error) => Image.asset(
                                'assets/images/entertain.png',
                                width: 90,
                                height: 90,
                                fit: BoxFit.cover,
                              ),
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
                                  child: Icon(
                                    Icons.circle,
                                    size: 6,
                                    color: Colors.grey,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    article.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontWeight: FontWeight.w500,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              article.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: defaultTextSize + 2,
                                fontFamily: "Bricolage_Grotesque",
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'By ${article.author}',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: defaultTextSize - 2,
                                      color: Colors.grey,
                                      fontFamily: "Bricolage_Grotesque",
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatDate(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      article.createdAt,
                                    ),
                                  ),
                                  style: TextStyle(
                                    fontSize: defaultTextSize - 2,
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
              const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16),
            ],
          ),
        );
      },
    );
  }

  static String _formatDate(DateTime date) =>
      "${_monthName(date.month)} ${date.day}, ${date.year}";

  static String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}

class ExpandedSection extends StatelessWidget {
  final Widget child;
  final bool expand;

  const ExpandedSection({super.key, required this.child, this.expand = false});

  @override
  Widget build(BuildContext context) {
    return expand
        ? SizedBox(
          height: MediaQuery.of(context).size.height * 0.5,
          child: child,
        )
        : child;
  }
}
