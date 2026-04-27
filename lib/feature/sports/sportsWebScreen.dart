import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/widgets/Footer.dart';
import '../../data/models/SportsModel.dart';
import '../../data/repository/SportsRepository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../feature/detail/detailWebScreen.dart';
import '../travel/travelWebScreen.dart';

class SportsWebScreen extends StatefulWidget {
  const SportsWebScreen({super.key});

  @override
  State<SportsWebScreen> createState() => _SportsWebScreenState();
}

class _SportsWebScreenState extends State<SportsWebScreen> {
  late Future<List<Sports>> _sportsNewsFuture;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _sportsNewsFuture = SportsRepository().getSports();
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
                            'Sports News',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Divider(color: Colors.black, thickness: 1),
                        ],
                      ),
                    ),
                    _buildSportsArticles(),
                    const SizedBox(height: 24),
                    Footer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSportsArticles() {
    return FutureBuilder<List<Sports>>(
      future: _sportsNewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Text('Error loading sports articles: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text('No sports articles available.');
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
              final inGroupIndex = index % 6;
              final showImageLayout = inGroupIndex < 3;

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => DetailWebTechPage(articleId: article.id),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child:
                      showImageLayout
                          ? Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.bottomLeft,
                            children: [
                              CachedNetworkImage(
                                imageUrl: article.imageUrl,
                                fit: BoxFit.cover,
                                placeholder:
                                    (_, __) => const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                errorWidget:
                                    (_, __, ___) => Image.asset(
                                      'assets/images/back.png',
                                      fit: BoxFit.cover,
                                    ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.7),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      article.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        fontFamily: "Bricolage_Grotesque",
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'By ${article.author} • ${DateFormat.yMMMd().format(article.createdAt)}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                        fontFamily: "Bricolage_Grotesque",
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                          : Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDFDFD), // ✅ updated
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
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    fontFamily: 'Bricolage_Grotesque',
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'By ${article.author} • ${DateFormat.yMMMd().format(article.createdAt)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                    fontFamily: "Bricolage_Grotesque",
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Expanded(
                                  child: Text(
                                    article.content,
                                    overflow: TextOverflow.fade,
                                    softWrap: true,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black87,
                                      fontFamily: 'Bricolage_Grotesque',
                                    ),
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
      },
    );
  }

  Widget _buildFooter(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    void navigateSmooth(String route) {
      final currentRoute = ModalRoute.of(context)?.settings.name;
      if (currentRoute != route) {
        Navigator.of(context).pushNamedAndRemoveUntil(route, (r) => false);
      }
    }

    return Container(
      width: double.infinity,
      color: AppColors.footerBackground,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.start,
            alignment: WrapAlignment.center,
            spacing: 40,
            runSpacing: 24,
            children: [
              // LEFT COLUMN
              SizedBox(
                width:
                    screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CRESCENDO NEWS',
                        style: TextStyle(
                          color: AppColors.textFooter,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: AppColors.textFooterMuted,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.water_drop,
                                color: AppColors.textFooterMuted,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => navigateSmooth('/copyright'),
                                child: const Text(
                                  'Copyright © 2025 - crescendo news | The Crescendo News app is the official mobile application of Crescendo News',
                                  style: TextStyle(
                                    color: AppColors.textFooterMuted,
                                    fontSize: 11,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  const url =
                                      'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(
                                      Uri.parse(url),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                                child: SvgPicture.asset(
                                  'assets/images/insta.svg',
                                  height: 20,
                                  color: AppColors.textFooter,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  const url = 'https://x.com/asim_awan955194';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(
                                      Uri.parse(url),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                                child: SvgPicture.asset(
                                  'assets/images/x.svg',
                                  height: 16,
                                  color: AppColors.textFooter,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: AppColors.textFooterMuted,
                      ),
                    ],
                  ),
                ),
              ),

              // CENTER COLUMN 1
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FooterCategory(text: 'Home', route: '/home'),
                    FooterCategory(text: 'World', route: '/world'),
                    FooterCategory(text: 'Economy', route: '/economy'),
                    FooterCategory(text: 'Science & Tech', route: '/science'),
                  ],
                ),
              ),

              // CENTER COLUMN 2
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FooterCategory(text: 'Editorial', route: '/travel'),
                    FooterCategory(text: 'Sports', route: '/sports'),
                    FooterCategory(text: 'Privacy Policy', route: '/privacy'),
                    FooterCategory(text: 'Contact Us', route: '/contact'),
                  ],
                ),
              ),

              // RIGHT COLUMN
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.email,
                          color: AppColors.textFooterMuted,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'lumencluster@gmail.com',
                          style: TextStyle(
                            color: AppColors.textFooterMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.phone,
                          color: AppColors.textFooterMuted,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Text(
                          '+447940935860',
                          style: TextStyle(
                            color: AppColors.textFooterMuted,
                            fontSize: 13,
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
    );
  }
}

class FooterCategory extends StatelessWidget {
  final String text;
  final String route;

  const FooterCategory({super.key, required this.text, required this.route});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          final currentRoute = ModalRoute.of(context)?.settings.name;
          if (currentRoute != route) {
            Navigator.of(context).pushNamedAndRemoveUntil(route, (r) => false);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textFooter,
              fontSize: 13,
              fontFamily: "Bricolage_Grotesque",
            ),
          ),
        ),
      ),
    );
  }
}
