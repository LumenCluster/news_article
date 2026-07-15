import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/base_article.dart';
import '../../../data/serices/tts/provider/TextSizeProvider.dart';
import '../../../core/theme/ThemeProvider.dart';
import '../../../core/widgets/error_placeholder.dart';
import '../../../core/widgets/base_article_list.dart';
import '../../../data/repository/SportsRepository.dart';
import '../../../data/repository/politics_repository.dart';
import '../../../data/repository/TechnologyRepository.dart';
import '../../../data/repository/LatestRepository.dart';

class HomeCategorySelector extends StatefulWidget {
  const HomeCategorySelector({super.key});

  @override
  _HomeCategorySelectorState createState() => _HomeCategorySelectorState();
}

class _HomeCategorySelectorState extends State<HomeCategorySelector> {
  int selectedIndex = 0;
  final List<String> categories = ['For You', 'Sports', 'Politics', 'Technology'];
  
  final Map<String, Future<List<BaseArticle>>> _futures = {};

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
      case 'Sports': return await SportsRepository().getSports();
      case 'Politics': return await PoliticsRepository().getPolitics();
      case 'Technology': return await TechnologyRepository().getTechnologies();
      default: return await LatestRepository().getAllLatest();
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
            );
          },
        ),
      ],
    );
  }
}
