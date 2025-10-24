import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../Footer.dart';

class ContactUsPage extends StatefulWidget {
  const ContactUsPage({super.key});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  Future<void> sendEmail() async {
    const serviceId = 'service_odgndiv';
    const templateId = 'template_52o4v34';
    const userId = 'RVl6q0sAMCqp8DqL3';

    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    final response = await http.post(
      url,
      headers: {
        'origin': 'http://localhost',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': userId,
        'template_params': {
          'user_name': _nameController.text,
          'user_email': _emailController.text,
          'user_message': _messageController.text,
        },
      }),
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent successfully!')),
      );
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: ${response.body}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Black Header Background
            Container(
              height: screenHeight * 0.175,
              width: double.infinity,
              color: Colors.black,
            ),

            // Background Image on Left
            Positioned(
              top: 0,
              bottom: 100,
              left: 0,
              child: SizedBox(
                width: 500,
                child: Image.asset(
                  'assets/images/background.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Main Content + Footer
            Column(
              children: [
                const SizedBox(height: 100), // space below black header

                Center(
                  child: Container(
                    width: screenWidth * 0.65,
                    height: 550,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 12),
                      ],
                    ),
                    child: Center(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "CONTACT US",
                                  style: TextStyle(
                                    fontFamily: 'Bricolage_Grotesque',
                                    letterSpacing: 1.5,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                RichText(
                                  text: const TextSpan(
                                    text: "Get ",
                                    style: TextStyle(
                                      fontFamily: 'Bricolage_Grotesque',
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: "In ",
                                        style: TextStyle(
                                          fontFamily: 'Bricolage_Grotesque',
                                          color: Color(0xFF00519A),
                                        ),
                                      ),
                                      TextSpan(
                                        text: "Touch.",
                                        style: TextStyle(
                                          fontFamily: 'Bricolage_Grotesque',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  "Have a news tip, story suggestion, or feedback on our coverage? We’d love to hear from you. Reach out and help us make our reporting even better.",
                                  style: TextStyle(
                                    fontFamily: 'Bricolage_Grotesque',
                                    fontSize: 14,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Row(
                                  children: const [
                                    Icon(Icons.call, color: Color(0xFF00519A)),
                                    SizedBox(width: 10),
                                    Text(
                                      "+447940935860",
                                      style: TextStyle(
                                        fontFamily: 'Bricolage_Grotesque',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: const [
                                    Icon(Icons.email, color: Color(0xFF00519A)),
                                    SizedBox(width: 10),
                                    Text(
                                      "lumencuster@gmail.com",
                                      style: TextStyle(
                                        fontFamily: 'Bricolage_Grotesque',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 30),

                          // Right Side (Form)
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.black26),
                              ),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const Text('First Name', style: TextStyle(fontFamily: 'Bricolage_Grotesque', fontSize: 14)),
                                    const SizedBox(height: 4),
                                    TextField(
                                      controller: _nameController,
                                      style: const TextStyle(fontFamily: 'Bricolage_Grotesque'),
                                      decoration: const InputDecoration(
                                        hintText: 'Name',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    const Text('Your Email', style: TextStyle(fontFamily: 'Bricolage_Grotesque', fontSize: 14)),
                                    const SizedBox(height: 4),
                                    TextField(
                                      controller: _emailController,
                                      style: const TextStyle(fontFamily: 'Bricolage_Grotesque'),
                                      decoration: const InputDecoration(
                                        hintText: 'Email',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    const Text('How can we help?', style: TextStyle(fontFamily: 'Bricolage_Grotesque', fontSize: 14)),
                                    const SizedBox(height: 4),
                                    TextField(
                                      controller: _messageController,
                                      maxLines: 5,
                                      style: const TextStyle(fontFamily: 'Bricolage_Grotesque'),
                                      decoration: const InputDecoration(
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    SizedBox(
                                      height: 45,
                                      child: ElevatedButton(
                                        onPressed: sendEmail,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF00519A),
                                          shape: const RoundedRectangleBorder(),
                                        ),
                                        child: const Text(
                                          "SUBMIT",
                                          style: TextStyle(
                                            fontFamily: 'Bricolage_Grotesque',
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 160), // space before footer
                Footer()
              ],
            ),
          ],
        ),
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
                        'CRESCENDO NEWS',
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
                                  'Copyright © 2025 - crescendo news | The Crescendo News app is the official mobile application of Crescendo News',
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
