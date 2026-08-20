import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/Footer.dart';
import '../../data/models/success_stories.dart';
import '../../data/repository/base_repository.dart';
import '../../feature/detail/detailWebScreen.dart';

class SuccessStoriesWebScreen extends StatefulWidget {
  const SuccessStoriesWebScreen({super.key});

  @override
  State<SuccessStoriesWebScreen> createState() => _SuccessStoriesWebScreenState();
}

class _SuccessStoriesWebScreenState extends State<SuccessStoriesWebScreen> {
  late Future<List<SuccessStories>> _articlesFuture;
  final ScrollController _scrollController = ScrollController();

  bool _articlesLoaded = false;

  @override
  void initState() {
    super.initState();
    _articlesFuture = BaseRepository().getArticles<SuccessStories>(
      url: 'https://news-backend-88pj.onrender.com/Success%20Stories/articles',
      categoryKey: 'SUCCESS STORIES',
      fromJson: SuccessStories.fromJson,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PrimaryScrollController(
        controller: _scrollController,
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: true),
          child: Focus(
            autofocus: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 40, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Success Stories',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Divider(
                          color: Colors.black,
                          thickness: 1,
                        ),
                      ],
                    ),
                  ),

                  // Articles
                  _buildArticlesGrid(),

                  const SizedBox(height: 24),
                  Footer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArticlesGrid() {
    return FutureBuilder<List<SuccessStories>>(
      future: _articlesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(30.0),
            child: Text('Error loading articles: ${snapshot.error}'),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(30.0),
            child: Text('No articles available.'),
          );
        }

        if (!_articlesLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _articlesLoaded = true);
          });
        }

        final articles = snapshot.data!;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: articles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 5 / 3.5,
            ),
            itemBuilder: (context, index) {
              final article = articles[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailWebTechPage(articleId: article.id),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDFDFD),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                          fontFamily: 'Bricolage_Grotesque',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'By ${article.author}    ${DateFormat.yMMMd().format(article.createdAtDate)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.black54,
                          fontFamily: "Bricolage_Grotesque",
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          article.content,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            fontFamily: 'Bricolage_Grotesque',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
