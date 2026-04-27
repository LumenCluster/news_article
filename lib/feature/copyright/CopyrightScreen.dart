import 'package:flutter/material.dart';
import '../../core/widgets/Footer.dart';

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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 60,
                              vertical: 20,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                  ),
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
                                        "© 2025 Crescendo News. All Rights Reserved.\n\n"
                                        "All content published in this app, including articles, images, graphics, logos, and other materials, "
                                        "is the property of Crescendo News and is protected by international copyright laws. Unauthorized reproduction, "
                                        "distribution, or transmission of any content without prior written consent is strictly prohibited.\n\n"
                                        "You may not modify, copy, reproduce, republish, upload, post, transmit, or distribute any material from this app "
                                        "in any form or by any means without express written permission from Crescendo News.\n\n"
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
                                  'At Crescendo News, we believe in building a trustworthy relationship with our users, grounded in integrity and accountability.',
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
                          Footer(),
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
