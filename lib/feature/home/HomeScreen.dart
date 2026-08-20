import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../core/utils/MethodChannel.dart';
import '../../core/utils/ResponsiveLayout.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../core/widgets/drawer.dart';
import '../../core/widgets/base_button.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../data/serices/ads/BannerAdHelper.dart';
import '../../data/models/trending.dart';
import '../../data/repository/trending_news_repository.dart';

import '../settings/settings_screen.dart';
import '../English/englishScreen.dart';
import '../foryou/ForYouScreen.dart';
import '../search/search.dart';
import '../search/searchTabScreen.dart';
import '../trending/trending.dart';
import '../trending/TrendingScreen.dart';
import '../../core/utils/analytics_helper.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

import 'widgets/trending_news_section.dart';
import 'widgets/category_selector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  final PageController _trendingPageController = PageController(viewportFraction: 0.85);
  final PageController _mainPageController = PageController();
  
  late Future<List<Trending>> _trendingNewsFuture;
  late BannerAd _bannerAd;
  bool _isBannerLoaded = false;

  final List<String> _labels = ['Home', 'Search', 'ForYou', 'Settings'];
  final List<String> _iconPaths = [
    'assets/images/home.svg',
    'assets/images/explore.svg',
    'assets/images/foryou.svg',
    'assets/images/set.svg',
  ];

  @override
  void initState() {
    super.initState();
    _trendingNewsFuture = TrendingNewsRepository().getTrendingNews();
    _initBannerAd();
    AnalyticsHelper.logScreenView('Home');
  }

  void _initBannerAd() {
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: BannerAdHelper.bannerAdUnitId,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _isBannerLoaded = true),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint("Banner failed: $error");
        },
      ),
    )..load();
  }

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
    return await _showExitDialog() ?? false;
  }

  Future<bool?> _showExitDialog() {
    final isDark = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
    final dialogBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final dialogText = isDark ? Colors.white : Colors.black;

    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: dialogBg,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("CRESCENDO NEWS", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: "OrelegaOne", color: dialogText)),
              const SizedBox(height: 18),
              Image.asset('assets/images/exit.png', height: 150),
              const SizedBox(height: 16),
              Text("Are You Sure You Want To Exit App?", textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, fontFamily: "Bricolage_Grotesque", color: dialogText)),
              const SizedBox(height: 24),
              BaseButton(
                text: "Exit",
                onPressed: () => Navigator.of(context).pop(true),
                backgroundColor: isDark ? const Color(0xFF333333) : const Color(0xFFF5F5F5),
                textColor: const Color(0xFF0075FF),
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("Cancel", style: TextStyle(fontSize: 14, color: dialogText)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final List<Widget> pages = [
      _buildHomePageContent(textProvider, isDark),
      ResponsiveLayout(mobileBody: const SearchPage(), tabletBody: const Searchtabscreen(), desktopBody: const Searchtabscreen()),
      const ForYouScreen(),
      const SettingsScreen(),
    ];

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        drawer: CustomDrawer(isDarkMode: isDark),
        body: PageView(
          controller: _mainPageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _selectedIndex = index),
          children: pages,
        ),
        bottomNavigationBar: _buildBottomNavBar(isDark),
      ),
    );
  }

  Widget _buildBottomNavBar(bool isDark) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.0 + MediaQuery.of(context).padding.bottom),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: isDark ? Colors.black54 : Colors.black12, blurRadius: 10, spreadRadius: 2)],
            ),
            child: Row(
              children: List.generate(_iconPaths.length, (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _buildNavItem(index),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index) {
    final bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        _mainPageController.animateToPage(index,
            duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
        AnalyticsHelper.logScreenView(_labels[index]);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: isSelected ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8) : const EdgeInsets.all(8),
        decoration: isSelected ? BoxDecoration(color: const Color(0xFF0075FF), borderRadius: BorderRadius.circular(30)) : null,
        child: Row(
          children: [
            SvgPicture.asset(_iconPaths[index], color: isSelected ? Colors.white : Colors.grey, width: 20, height: 20),
            if (isSelected) Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(_labels[index].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomePageContent(TextSizeProvider textProvider, bool isDark) {
    final textColor = isDark ? Colors.white : Colors.black;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(textColor, textProvider.textSize),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Top Trending News', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TrendingScreen())), textProvider.textSize, textColor),
                    TrendingNewsSection(
                      trendingNewsFuture: _trendingNewsFuture,
                      trendingPageController: _trendingPageController,
                      isDark: isDark,
                      textSize: textProvider.textSize,
                      onUpdateWidget: _updateTrendingWidget,
                    ),
                    const SizedBox(height: 10),
                    _buildLiteratureCard(textProvider.textSize),
                    const SizedBox(height: 10),
                    if (_isBannerLoaded) Center(child: SizedBox(height: _bannerAd.size.height.toDouble(), width: _bannerAd.size.width.toDouble(), child: AdWidget(ad: _bannerAd))),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Recommended Articles', style: TextStyle(fontSize: textProvider.textSize, fontWeight: FontWeight.bold, fontFamily: "Bricolage_Grotesque", color: textColor)),
                    ),
                    const HomeCategorySelector(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Color textColor, double textSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: SvgPicture.asset('assets/images/menu.svg', height: 20, width: 20, color: textColor),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          Text('CRESCENDO NEWS', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: "OrelegaOne", fontSize: textSize + 5, color: textColor)),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen())),
            child: SvgPicture.asset('assets/images/ring.svg', height: 20, width: 20, color: const Color(0xFFFFA44F)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, VoidCallback onTap, double textSize, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: textSize, fontWeight: FontWeight.bold, fontFamily: "Bricolage_Grotesque", color: textColor)),
          GestureDetector(
            onTap: onTap,
            child: const Text('View All', style: TextStyle(fontSize: 14, color: Colors.grey, fontFamily: "Bricolage_Grotesque")),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTrendingWidget(List<Trending> news) async {
    if (news.length < 2) return;
    final widgetArticles = news.take(2).map((a) => {"id": a.id, "title": a.title, "author": a.author}).toList();
    try {
      await widgetChannel.invokeMethod('updateTrendingWidget', widgetArticles);
    } catch (e) {
      debugPrint("Widget update failed: $e");
    }
  }

  Widget _buildLiteratureCard(double textSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EnglishScreen())),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), image: const DecorationImage(image: AssetImage('assets/images/back.png'), fit: BoxFit.cover)),
          child: Stack(
            children: [
              Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), color: Colors.black.withOpacity(0.3))),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CLASSICS OF LITERATURE', style: TextStyle(fontSize: textSize, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1, fontFamily: "Bricolage_Grotesque")),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: Text('"Epic Tales, Iconic Authors: The World Of Classic Literature"', style: TextStyle(fontSize: textSize, color: Colors.white), maxLines: 2, overflow: TextOverflow.ellipsis)),
                        BaseButton(
                          text: "View",
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const EnglishScreen())),
                          icon: Icons.arrow_forward_ios,
                          fontSize: textSize,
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
