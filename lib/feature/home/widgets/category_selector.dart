import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/base_article.dart';
import '../../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../../core/theme/ThemeProvider.dart';
import '../../../core/widgets/error_placeholder.dart';
import '../../../core/widgets/base_article_list.dart';
import '../../../data/repository/base_repository.dart';
import '../../../data/models/mind_power.dart';
import '../../../data/models/inspiration.dart';
import '../../../data/models/success_stories.dart';
import '../../../data/models/SportsModel.dart';
import '../../../data/models/politics.dart';
import '../../../data/models/technology.dart';
import '../../../data/models/latest.dart';
import '../../../../core/utils/analytics_helper.dart';

class HomeCategorySelector extends StatefulWidget {
  const HomeCategorySelector({super.key});

  @override
  _HomeCategorySelectorState createState() => _HomeCategorySelectorState();
}

class _HomeCategorySelectorState extends State<HomeCategorySelector> {
  int selectedIndex = 0;
  final List<String> categories = [
    'For You',
    'Sports',
    'Politics',
    'Technology',
    'Mind Power',
    'Inspiration',
    'Success Stories'
  ];
  
  final Map<String, Future<List<BaseArticle>>> _futures = {};
  final BaseRepository _repository = BaseRepository();

  @override
  void initState() {
    super.initState();
    _loadCategory(0);
  }

  void _loadCategory(int index) {
    final cat = categories[index];
    if (_futures.containsKey(cat)) return;

    _futures[cat] = _fetchData(cat);
  }

  Future<List<BaseArticle>> _fetchData(String category) async {
    switch (category) {
      case 'Sports':
        return await _repository.getArticles<Sports>(
          url: 'https://news-backend-88pj.onrender.com/category/Sports/articles',
          categoryKey: 'SPORTS',
          fromJson: Sports.fromJson,
        );
      case 'Politics':
        return await _repository.getArticles<Politics>(
          url: 'https://news-backend-88pj.onrender.com/Politics/articles',
          categoryKey: 'POLITICS',
          fromJson: Politics.fromJson,
        );
      case 'Technology':
        return await _repository.getArticles<Technology>(
          url: 'https://news-backend-88pj.onrender.com/Technology/articles',
          categoryKey: 'TECHNOLOGY',
          fromJson: Technology.fromJson,
        );
      case 'Mind Power':
        return await _repository.getArticles<MindPower>(
          url: 'https://news-backend-88pj.onrender.com/MindPower/articles',
          categoryKey: 'MIND POWER',
          fromJson: MindPower.fromJson,
        );
      case 'Inspiration':
        return await _repository.getArticles<Inspiration>(
          url: 'https://news-backend-88pj.onrender.com/Inspiration/articles',
          categoryKey: 'INSPIRATION',
          fromJson: Inspiration.fromJson,
        );
      case 'Success Stories':
        return await _repository.getArticles<SuccessStories>(
          url: 'https://news-backend-88pj.onrender.com/SuccessStories/articles',
          categoryKey: 'SUCCESS STORIES',
          fromJson: SuccessStories.fromJson,
        );
      default:
        return await _repository.getArticles<Latest>(
          url: 'https://news-backend-88pj.onrender.com/articles',
          categoryKey: 'LATEST',
          fromJson: Latest.fromJson,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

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
                        _loadCategory(index);
                      });
                      AnalyticsHelper.logCategorySelection(categories[index]);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF0075FF) : (isDark ? const Color(0xFF333333) : const Color(0xFFF6F5F8)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        categories[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : (isDark ? Colors.grey[400] : const Color(0xFF929290)),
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
        const SizedBox(height: 16),
        FutureBuilder<List<BaseArticle>>(
          future: _futures[categories[selectedIndex]],
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return ErrorPlaceholder(isDark: isDark, textSize: textProvider.textSize, onActionPressed: () => Navigator.pushNamed(context, '/downloads'));
            if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No articles found.'));

            return BaseArticleList(
              articles: snapshot.data!,
              textSize: textProvider.textSize,
              isDarkMode: isDark,
              physics: const NeverScrollableScrollPhysics(),
            );
          },
        ),
      ],
    );
  }
}
