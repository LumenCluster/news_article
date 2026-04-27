import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/ThemeProvider.dart';
import '../../data/serices/tts/provider/TextSizeProvider.dart';

class SelectInterestsScreen extends StatefulWidget {
  const SelectInterestsScreen({super.key});

  @override
  State<SelectInterestsScreen> createState() => _SelectInterestsScreenState();
}

class _SelectInterestsScreenState extends State<SelectInterestsScreen> {
  final Color primaryBlue = const Color(0xFF0075FF);

  final List<String> interests = [
    'sports',
    'technology',
    'politics',
    'world',
    'entertainment',
    'economy',
    'editorial',
  ];

  final Set<String> selectedInterests = {};

  Future<void> _saveInterests() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'user_categories',
      selectedInterests.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final textProvider = Provider.of<TextSizeProvider>(context);

    // Dynamic colors
    final Color bgColor = isDark ? const Color(0xFF121212) : Colors.white;
    final Color titleColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.white70 : Colors.black54;
    final Color chipBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final Color borderColor =
    isDark ? Colors.white24 : Colors.grey.shade300;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),

              // Title
              Text(
                'Select Your Interests',
                style: TextStyle(
                  fontSize: textProvider.textSize + 4,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Text(
                'Select your interests to get\narticles of your choice.',
                style: TextStyle(
                  fontSize: textProvider.textSize - 2,
                  color: subTextColor,
                ),
              ),

              const SizedBox(height: 30),

              // Interest Chips
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: interests.map((interest) {
                  final bool isSelected =
                  selectedInterests.contains(interest);

                  return ChoiceChip(
                    label: Text(
                      interest,
                      style: TextStyle(
                        fontSize: textProvider.textSize - 2,
                        color:
                        isSelected ? Colors.white : titleColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: primaryBlue,
                    backgroundColor: chipBg,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? primaryBlue
                            : borderColor,
                      ),
                    ),
                    onSelected: (value) {
                      setState(() {
                        value
                            ? selectedInterests.add(interest)
                            : selectedInterests.remove(interest);
                      });
                    },
                  );
                }).toList(),
              ),

              const Spacer(),

              // Next Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: selectedInterests.isEmpty
                      ? null
                      : () async {
                    await _saveInterests();
                    Navigator.pushReplacementNamed(
                      context,
                      '/home',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    disabledBackgroundColor:
                    primaryBlue.withOpacity(0.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'Next',
                    style: TextStyle(
                      fontSize: textProvider.textSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
