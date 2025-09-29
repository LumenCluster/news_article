import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class CopyrightScreen extends StatelessWidget {
  const CopyrightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Copyright Notice'),
        backgroundColor: Colors.black,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              // Main scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 30),
                                  child: Text(
                                    'Copyright Notice',
                                    style: TextStyle(
                                      color: Color(0xFF00519A),
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Bricolage_Grotesque',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 60),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Text Section
                                    Expanded(
                                      flex: 2,
                                      child: Text(
                                        "© 2025 Crescendo. All Rights Reserved.\n\n"
                                            "All content published in this app, including articles, images, graphics, logos, and other materials, "
                                            "is the property of Crescendo and is protected by international copyright laws. Unauthorized reproduction, "
                                            "distribution, or transmission of any content without prior written consent is strictly prohibited.\n\n"
                                            "You may not modify, copy, reproduce, republish, upload, post, transmit, or distribute any material from this app "
                                            "in any form or by any means without express written permission from Crescendo.\n\n"
                                            "For permissions, licensing, or other inquiries, please contact: asimcricketer89@gmail.com",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                          color: Colors.black87,
                                          fontFamily: 'Bricolage_Grotesque',
                                        ),
                                        textAlign: TextAlign.justify,
                                      ),
                                    ),

                                    const SizedBox(width: 20),

                                    // Image Section
                                    if (screenWidth > 600)
                                      Expanded(
                                        flex: 1,
                                        child: Image.asset(
                                          'assets/images/copyright.png',
                                          height: 300,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 60),
                                const Text(
                                  'We are committed to maintaining transparency in how your information is collected and used. '
                                      'Our practices are regularly reviewed and updated to align with evolving legal requirements and industry standards. '
                                      'You can access and control your personal data at any time through your account settings. '
                                      'At Crescendo, we believe in building a trustworthy relationship with our users, grounded in integrity and accountability.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black54,
                                    fontFamily: 'Bricolage_Grotesque',
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 40),
                          _buildFooter(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }



  Widget _buildFooter(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      color: Colors.black,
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
                width: screenWidth > 800 ? screenWidth * 0.5 : screenWidth * 0.9,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CRESCENDO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: Colors.white54,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.water_drop,
                                  color: Colors.white54, size: 16),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, '/copyright'),
                                child: const Text(
                                  'Copyright © 2025 - crescendo | The Crescendo News app is the official mobile application of Crescendo News',
                                  style: TextStyle(
                                    color: Colors.white70,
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
                                  const url = 'https://www.instagram.com/crescendo212?igsh=eG13eWw1ODM2d3pp';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                  } else {
                                    throw 'Could not launch $url';
                                  }
                                },
                                child: SvgPicture.asset('assets/images/insta.svg',
                                    height: 20, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () async {
                                  const url = 'https://x.com/asim_awan955194';
                                  if (await canLaunchUrl(Uri.parse(url))) {
                                    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                  } else {
                                    throw 'Could not launch $url';
                                  }
                                },
                                child: SvgPicture.asset('assets/images/x.svg',
                                    height: 16, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 0.5,
                        color: Colors.white38,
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
                    FooterCategory(
                      text: 'Home',
                      onTap: () => Navigator.pushNamed(context, '/home'),
                    ),
                    FooterCategory(
                      text: 'World',
                      onTap: () => Navigator.pushNamed(context, '/world'),
                    ),
                    FooterCategory(
                      text: 'Economy',
                      onTap: () => Navigator.pushNamed(context, '/economy'),
                    ),
                    FooterCategory(
                      text: 'Science & Tech',
                      onTap: () => Navigator.pushNamed(context, '/science'),
                    ),
                  ],
                ),
              ),

              // CENTER COLUMN 2
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FooterCategory(
                      text: 'Travel',
                      onTap: () => Navigator.pushNamed(context, '/travel'),
                    ),
                    FooterCategory(
                      text: 'Sports',
                      onTap: () => Navigator.pushNamed(context, '/sports'),
                    ),
                    FooterCategory(
                      text: 'Privacy Policy',
                      onTap: () => Navigator.pushNamed(context, '/privacy'),
                    ),
                    FooterCategory(
                      text: 'Contact Us',
                      onTap: () => Navigator.pushNamed(context, '/contact'),
                    ),
                  ],
                ),
              ),

              // RIGHT COLUMN
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.email, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'lumencluster@gmail.com',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.phone, color: Colors.white70, size: 16),
                        SizedBox(width: 8),
                        Text(
                          '+447940935860',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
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
