import 'package:article_news/repository/EconomyRepository.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../Footer.dart';
import '../../model/economy.dart'; // Your Economy model
import '../detail/detailWebScreen.dart';
import 'package:url_launcher/url_launcher.dart';

class EconomyWebScreen extends StatefulWidget {
  const EconomyWebScreen({super.key});

  @override
  State<EconomyWebScreen> createState() => _EconomyScreenState();
}

class _EconomyScreenState extends State<EconomyWebScreen> {
  late Future<List<Economy>> _economyNewsFuture;
  final ScrollController _scrollController = ScrollController();

  bool _economyNewsLoaded = false; // ✅ Track when articles are loaded

  @override
  void initState() {
    super.initState();
    _economyNewsFuture = EconomyRepository().getEconomyArticles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PrimaryScrollController(
        controller: _scrollController,
        child: ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(scrollbars: true),
          child: Focus(
            autofocus: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white],
                    stops: [0.22, 0.22],
                  ),
                ),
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
                            'Economy News',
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
                            endIndent: 0,
                          ),
                        ],
                      ),
                    ),

                    // Articles
                    _buildEconomyArticles(),

                    const SizedBox(height: 24),

                    // ✅ Show footer only when loaded
                    Footer()
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEconomyArticles() {
    return FutureBuilder<List<Economy>>(
      future: _economyNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error loading economy articles: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No economy articles available.');
        }

        // ✅ Mark as loaded when data arrives
        if (!_economyNewsLoaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _economyNewsLoaded = true;
            });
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
                      builder: (context) =>
                          DetailWebTechPage(articleId: article.id),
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
                        'By ${article.author}    ${DateFormat.yMMMd().format(DateTime.fromMillisecondsSinceEpoch(article.createdAt))}',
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

  // Widget _buildFooter(BuildContext context) {
  //   final screenWidth = MediaQuery.of(context).size.width;
  //
  //   return Container(
  //     width: double.infinity,
  //     color: Colors.black,
  //     padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
  //     child: Center(
  //       child: ConstrainedBox(
  //         constraints: const BoxConstraints(maxWidth: 1200),
  //         child: Wrap(
  //           crossAxisAlignment: WrapCrossAlignment.start,
  //           alignment: WrapAlignment.center,
  //           spacing: 40,
  //           runSpacing: 24,
  //           children: [
  //             // LEFT COLUMN
  //             SizedBox(
  //               width: screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
  //               child: Padding(
  //                 padding: const EdgeInsets.only(left: 20),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     const Text(
  //                       'CRESCENDO',
  //                       style: TextStyle(
  //                         color: Colors.white,
  //                         fontSize: 24,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 24),
  //                     Container(
  //                       width: double.infinity,
  //                       height: 0.5,
  //                       color: Colors.white54,
  //                     ),
  //                     const SizedBox(height: 24),
  //                     Row(
  //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                       children: [
  //                         Row(
  //                           children: [
  //                             const Icon(Icons.water_drop,
  //                                 color: Colors.white54, size: 16),
  //                             const SizedBox(width: 8),
  //                             GestureDetector(
  //                               onTap: () =>
  //                                   Navigator.pushNamed(context, '/copyright'),
  //                               child: const Text(
  //                                 'Copyright © 2025 - crescendo | The Crescendo News app is the official mobile application of Crescendo News',
  //                                 style: TextStyle(
  //                                   color: Colors.white70,
  //                                   fontSize: 11,
  //                                   decoration: TextDecoration.underline,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ),
  //                         Row(
  //                           children: [
  //                             GestureDetector(
  //                               onTap: () async {
  //                                 const url = 'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
  //                                 if (await canLaunchUrl(Uri.parse(url))) {
  //                                   await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  //                                 } else {
  //                                   throw 'Could not launch $url';
  //                                 }
  //                               },
  //                               child: SvgPicture.asset('assets/images/insta.svg',
  //                                   height: 20, color: Colors.white),
  //                             ),
  //                             const SizedBox(width: 8),
  //                             GestureDetector(
  //                               onTap: () async {
  //                                 const url = 'https://x.com/asim_awan955194';
  //                                 if (await canLaunchUrl(Uri.parse(url))) {
  //                                   await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  //                                 } else {
  //                                   throw 'Could not launch $url';
  //                                 }
  //                               },
  //                               child: SvgPicture.asset('assets/images/x.svg',
  //                                   height: 16, color: Colors.white),
  //                             ),
  //                           ],
  //                         ),
  //                       ],
  //                     ),
  //                     const SizedBox(height: 16),
  //                     Container(
  //                       width: double.infinity,
  //                       height: 0.5,
  //                       color: Colors.white38,
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //
  //             // CENTER COLUMN 1
  //             Padding(
  //               padding: const EdgeInsets.only(top: 30),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   FooterCategory(
  //                     text: 'Home',
  //                     onTap: () => Navigator.pushNamed(context, '/home'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'World',
  //                     onTap: () => Navigator.pushNamed(context, '/world'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Economy',
  //                     onTap: () => Navigator.pushNamed(context, '/economy'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Science & Tech',
  //                     onTap: () => Navigator.pushNamed(context, '/science'),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             // CENTER COLUMN 2
  //             Padding(
  //               padding: const EdgeInsets.only(top: 30),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   FooterCategory(
  //                     text: 'Travel',
  //                     onTap: () => Navigator.pushNamed(context, '/travel'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Sports',
  //                     onTap: () => Navigator.pushNamed(context, '/sports'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Privacy Policy',
  //                     onTap: () => Navigator.pushNamed(context, '/privacy'),
  //                   ),
  //                   FooterCategory(
  //                     text: 'Contact Us',
  //                     onTap: () => Navigator.pushNamed(context, '/contact'),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //
  //             // RIGHT COLUMN
  //             Padding(
  //               padding: const EdgeInsets.only(top: 40),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: const [
  //                       Icon(Icons.email, color: Colors.white70, size: 16),
  //                       SizedBox(width: 8),
  //                       Text(
  //                         'lumencluster@gmail.com',
  //                         style: TextStyle(color: Colors.white70, fontSize: 13),
  //                       ),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 8),
  //                   Row(
  //                     mainAxisSize: MainAxisSize.min,
  //                     children: const [
  //                       Icon(Icons.phone, color: Colors.white70, size: 16),
  //                       SizedBox(width: 8),
  //                       Text(
  //                         '+447940935860',
  //                         style: TextStyle(color: Colors.white70, fontSize: 13),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
}

class FooterCategory extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const FooterCategory({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 13),
        ),
      ),
    );
  }
}
