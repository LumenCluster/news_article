import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../model/detail_technology.dart';
import '../repository/detail_technology_repository.dart';

class DetailTechPage extends StatelessWidget {
  final int articleId;

  const DetailTechPage({Key? key, required this.articleId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Set background color to white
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

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Icons Row
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: SvgPicture.asset(
                              'assets/images/back.svg',
                              width: 24,
                              height: 24,
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  // Instead of sharing, show a message on tap
                                  print("Button clicked");
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Button clicked")),
                                  );
                                },
                                child: SvgPicture.asset(
                                  'assets/images/mark.svg',
                                  width: 39,
                                  height: 39,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  // Share the document name when the share button is clicked
                                  final documentName = article.title;
                                  // Share.share('Check out this article: $documentName');
                                },
                                child: SvgPicture.asset(
                                  'assets/images/share.svg',
                                  width: 39,
                                  height: 39,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Text(
                        article.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // Image with tags
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Stack(
                        children: [
                          // Background Image
                          ClipRRect(
                            borderRadius: const BorderRadius.all(Radius.circular(16)),
                            child: CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              height: 260,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Image.asset(
                                'assets/error_image.png',
                                height: 260,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          // Tags on top-left of image
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Column(
                              children: [
                                _tagChip(
                                  label: 'Politics',
                                  color: Colors.white,
                                  textColor: Colors.black,
                                  icon: null,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Article Content
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "By ${article.author}",
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '• ${_formatDate(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
                                style: const TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                '• 10 min read',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Divider(color: Colors.grey.shade300),
                          const SizedBox(height: 20),
                          Text(
                            article.content,
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Georgia',
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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

  Widget _circleIconButton(BuildContext context, {required IconData icon, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        backgroundColor: Colors.white.withOpacity(0.9),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }

  Widget _tagChip({
    required String label,
    Color color = Colors.white,
    Color textColor = Colors.black,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
