import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../provider/TextSizeProvider.dart';
import '../../model/detail_technology.dart';
import '../provider/ThemeProvider.dart';
import '../../DownloadHelper.dart';
import '../../provider/bookmark_provider.dart';
import 'package:share_plus/share_plus.dart';

class OfflineArticleDetailScreen extends StatelessWidget {
  final DetailTech article;

  const OfflineArticleDetailScreen({super.key, required this.article});

  static String _formatDate(DateTime date) {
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
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final textProvider = Provider.of<TextSizeProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final isBookmarked = context.watch<BookmarkProvider>().isBookmarked(
      article.id,
    );

    // Colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color contentTextColor = isDark ? Colors.white70 : Colors.black87;
    final Color subTextColor = isDark ? Colors.grey[400]! : Colors.grey;
    final Color iconColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ⭐⭐⭐ SAME HEADER AS DetailTechPage ⭐⭐⭐
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back Button
                    IconButton(
                      icon: SvgPicture.asset(
                        'assets/images/back.svg',
                        width: 24,
                        height: 24,
                        color: iconColor,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),

                    Row(
                      children: [
                        // // Download Button (save offline)
                        // GestureDetector(
                        //   onTap: () async {
                        //     await DownloadHelper.saveArticle(article);
                        //
                        //     showDialog(
                        //       context: context,
                        //       builder: (context) {
                        //         final bg = isDark ? Colors.black : Colors.white;
                        //         final txt = isDark ? Colors.white : Colors.black;
                        //
                        //         return Padding(
                        //           padding: const EdgeInsets.all(16.0),
                        //           child: Dialog(
                        //             backgroundColor: bg,
                        //             shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.circular(16),
                        //             ),
                        //             child: Stack(
                        //               children: [
                        //                 Padding(
                        //                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                        //                   child: Column(
                        //                     mainAxisSize: MainAxisSize.min,
                        //                     children: [
                        //                       const SizedBox(height: 16),
                        //                       Image.asset(
                        //                         'assets/images/check.png',
                        //                         width: 100,
                        //                         height: 100,
                        //                       ),
                        //                       const SizedBox(height: 16),
                        //                       Text(
                        //                         "Article Successfully Saved In App\nFor Offline Reading!",
                        //                         textAlign: TextAlign.center,
                        //                         style: TextStyle(
                        //                           fontFamily: 'Bricolage_Grotesque',
                        //                           fontSize: 13,
                        //                           fontWeight: FontWeight.w500,
                        //                           color: txt,
                        //                         ),
                        //                       ),
                        //                       const SizedBox(height: 24),
                        //                       SizedBox(
                        //                         width: double.infinity,
                        //                         child: ElevatedButton(
                        //                           onPressed: () => Navigator.pop(context),
                        //                           style: ElevatedButton.styleFrom(
                        //                             backgroundColor: const Color(0xFF0075FF),
                        //                             foregroundColor: Colors.white,
                        //                             padding: const EdgeInsets.symmetric(vertical: 12),
                        //                             shape: RoundedRectangleBorder(
                        //                               borderRadius: BorderRadius.circular(8),
                        //                             ),
                        //                           ),
                        //                           child: const Text("Okay"),
                        //                         ),
                        //                       ),
                        //                     ],
                        //                   ),
                        //                 ),
                        //                 Positioned(
                        //                   top: 8,
                        //                   right: 8,
                        //                   child: GestureDetector(
                        //                     onTap: () => Navigator.pop(context),
                        //                     child: Icon(Icons.close, color: txt, size: 24),
                        //                   ),
                        //                 ),
                        //               ],
                        //             ),
                        //           ),
                        //         );
                        //       },
                        //     );
                        //   },
                        //   child: SvgPicture.asset(
                        //     'assets/images/down.svg',
                        //     width: 32,
                        //     height: 32,
                        //   ),
                        // ),
                        //
                        // const SizedBox(width: 8),
                        //
                        // // Bookmark
                        // GestureDetector(
                        //   onTap: () {
                        //     context.read<BookmarkProvider>().toggleBookmark(article);
                        //     ScaffoldMessenger.of(context).showSnackBar(
                        //       SnackBar(
                        //         content: Text(
                        //           isBookmarked
                        //               ? 'Removed from bookmarks'
                        //               : 'Added to bookmarks',
                        //         ),
                        //       ),
                        //     );
                        //   },
                        //   child: SvgPicture.asset(
                        //     'assets/images/book.svg',
                        //     width: 32,
                        //     height: 32,
                        //   ),
                        // ),
                        const SizedBox(width: 8),

                        // Share
                        GestureDetector(
                          onTap: () {
                            Share.share(
                              'Check out this article: ${article.title}\n\nDownload the app here: https://play.google.com/store/apps/details?id=com.news.updates.crescendo',
                            );
                          },
                          child: SvgPicture.asset(
                            'assets/images/share.svg',
                            width: 32,
                            height: 32,
                            color: iconColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // IMAGE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: article.imageUrl,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorWidget:
                        (_, __, ___) => Container(
                          height: 200,
                          color:
                              isDark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200,
                          child: Center(
                            child: Icon(
                              Icons.broken_image,
                              size: 100,
                              color: subTextColor,
                            ),
                          ),
                        ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // TITLE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  article.title,
                  style: TextStyle(
                    fontSize: textProvider.textSize + 4,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                    color: textColor,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // AUTHOR + DATE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      "By ${article.author}",
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: textProvider.textSize - 4,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text("•", style: TextStyle(color: subTextColor)),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(DateTime.now()),
                      style: TextStyle(
                        color: subTextColor,
                        fontSize: textProvider.textSize - 4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // CONTENT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  article.content.isNotEmpty
                      ? article.content
                      : "No description available.",
                  style: TextStyle(
                    fontSize: textProvider.textSize,
                    height: 1.5,
                    color: contentTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
