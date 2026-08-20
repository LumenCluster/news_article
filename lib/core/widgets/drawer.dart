import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomDrawer extends StatelessWidget {
  final bool isDarkMode;

  const CustomDrawer({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final bgColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDarkMode ? Colors.white : const Color(0xFF000000);
    final iconColor = isDarkMode ? Colors.white : const Color(0xFF000000);

    return Drawer(
      backgroundColor: bgColor,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 26.0,
              vertical: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CRESCENDO NEWS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    fontFamily: "OrelegaOne",
                    letterSpacing: 1.5,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 32),

                _buildDrawerItem(
                  context,
                  'assets/images/trend.svg',
                  'Download Article',
                  () => Navigator.pushNamed(context, '/downloads'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/saved_articles.svg',
                  'Saved Articles',
                  () => Navigator.pushNamed(context, '/saved'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/world.svg',
                  'World',
                  () => Navigator.pushNamed(context, '/trending'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/entertain.svg',
                  'Entertainment',
                  () => Navigator.pushNamed(context, '/entertainment'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/economy.svg',
                  'Economy',
                  () => Navigator.pushNamed(context, '/economy'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/science.svg',
                  'Science & Tech',
                  () => Navigator.pushNamed(context, '/science'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/edt.svg',
                  'Editorial',
                  () => Navigator.pushNamed(context, '/travel'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/english.svg',
                  'English Literature',
                  () => Navigator.pushNamed(context, '/english'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/mind.svg',
                  'Mind Powers',
                  () => Navigator.pushNamed(context, '/mind_power'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/insp.svg',
                  'Inspiration',
                  () => Navigator.pushNamed(context, '/inspiration'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  'assets/images/world.svg',
                  'Success Stories',
                  () => Navigator.pushNamed(context, '/success_stories'),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
                const SizedBox(height: 20),

                _buildDrawerItem(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  () => _launchPrivacyPolicy(),
                  textColor: textColor,
                  iconColor: iconColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _launchPrivacyPolicy() async {
    final Uri url = Uri.parse('https://sites.google.com/view/crescendo-news/home');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  Widget _buildDrawerItem(
    BuildContext context,
    dynamic icon,
    String title,
    VoidCallback onTap, {
    required Color iconColor,
    required Color textColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 24,
            width: 24,
            child: Center(
              child: icon is String
                  ? (icon.endsWith(".svg")
                      ? SvgPicture.asset(icon, height: 20, width: 20, color: iconColor)
                      : Image.asset(icon, height: 20, width: 20, fit: BoxFit.contain, color: iconColor))
                  : Icon(icon, size: 20, color: iconColor),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: textColor,
                fontFamily: "Bricolage_Grotesque",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
