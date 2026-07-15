import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../core/theme/ThemeProvider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../data/models/base_article.dart';
import 'base_article_list.dart';
import 'error_placeholder.dart';

class BaseNewsScreen extends StatefulWidget {
  final String title;
  final Future<List<BaseArticle>> Function() fetchArticles;
  final String searchHint;
  final String noResultsMessage;

  const BaseNewsScreen({
    super.key,
    required this.title,
    required this.fetchArticles,
    this.searchHint = 'topic, media, or journalist',
    this.noResultsMessage = 'No matching articles found.',
  });

  @override
  State<BaseNewsScreen> createState() => _BaseNewsScreenState();
}

class _BaseNewsScreenState extends State<BaseNewsScreen> {
  late Future<List<BaseArticle>> _articlesFuture;
  List<BaseArticle> _allArticles = [];
  List<BaseArticle> _filteredArticles = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _articlesFuture = _fetchInitialData();
    _searchController.addListener(_onSearchChanged);
  }

  Future<List<BaseArticle>> _fetchInitialData() async {
    final articles = await widget.fetchArticles();
    _allArticles = articles;
    _filteredArticles = articles;
    return articles;
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredArticles = _allArticles.where((article) {
        return article.title.toLowerCase().contains(query) ||
            article.author.toLowerCase().contains(query) ||
            article.name.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final Color bgColor = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final Color textColor = isDark ? AppColors.lightText : AppColors.darkText;
    final Color iconColor = isDark ? AppColors.lightText : Colors.black87;
    final Color searchBarBg = isDark ? AppColors.darkCard : AppColors.lightGreyBg;
    final Color searchHintColor = isDark ? Colors.grey[400]! : AppColors.greyText;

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
                    onPressed: () => Navigator.pop(context),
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
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              child: Icon(Icons.search, color: searchHintColor),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: TextStyle(
                                  fontSize: textProvider.textSize,
                                  color: textColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: widget.searchHint,
                                  hintStyle: TextStyle(
                                    color: searchHintColor,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: textProvider.textSize + 2,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: FutureBuilder<List<BaseArticle>>(
                  future: _articlesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return ErrorPlaceholder(
                        isDark: isDark,
                        textSize: textProvider.textSize,
                        onActionPressed: () => Navigator.pushNamed(context, '/downloads'),
                      );
                    } else if (_filteredArticles.isEmpty) {
                      return Center(
                        child: Text(
                          widget.noResultsMessage,
                          style: TextStyle(
                            fontSize: textProvider.textSize,
                            color: textColor,
                          ),
                        ),
                      );
                    } else {
                      return BaseArticleList(
                        articles: _filteredArticles,
                        textSize: textProvider.textSize,
                        isDarkMode: isDark,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
