import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:linkify/linkify.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../model/detail_technology.dart';
import '../../repository/detail_technology_repository.dart';
import '../../provider/bookmark_provider.dart';

class DetailWebTechPage extends StatelessWidget {
  final int articleId;

  const DetailWebTechPage({Key? key, required this.articleId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<DetailTech>(
        future: DetailTechnologyRepository().getTechnologyById(articleId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No article found'));
          }

          final article = snapshot.data!;
          final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(article.id);

          return SafeArea(
            child: Stack(
              children: [
                ScrollConfiguration(
                  behavior: const ScrollBehavior().copyWith(scrollbars: true),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Focus(
                      autofocus: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 18),

                          // Image
                          Center(
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              height: 300,
                              width: 320,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Image.asset(
                                'assets/images/entertain.png',
                                height: 300,
                                width: 320,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Title
                          Text(
                            article.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Author row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const CircleAvatar(
                                radius: 10,
                                backgroundColor: Colors.black,
                                child: Icon(Icons.person, size: 12, color: Colors.white),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "By ${article.author}",
                                style: const TextStyle(color: Colors.black87, fontSize: 12),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt)),
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                '• 2 min read',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Content with links
                          _buildLinkifiedText(article.content),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),

                // Close button
                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, size: 20, color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  Widget _buildLinkifiedText(String text) {
    final elements = linkify(
      text,
      options: const LinkifyOptions(humanize: true),
    );

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        children: elements.map((element) {
          if (element is LinkableElement) {
            return TextSpan(
              text: element.text,
              style: const TextStyle(
                color: Colors.blue,
                fontSize: 16,
                height: 1.5,
                fontFamily: 'Georgia',
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () async {
                  final Uri url = Uri.parse(element.url);
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
            );
          } else {
            return TextSpan(
              text: element.text,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                height: 1.5,
                fontFamily: 'Georgia',
              ),
            );
          }
        }).toList(),
      ),
    );
  }
}
