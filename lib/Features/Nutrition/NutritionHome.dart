import 'package:flutter/material.dart';
import '../../NewScreens/SnapFood.dart';
// import '../codia/Nutrition.dart' as nutrition; // no longer used here
import 'Nutrients.dart';
import '../codia/codia_page.dart' show CodiaPage;
import '../../NewScreens/ChooseWorkout.dart';

class NutritionHome extends StatelessWidget {
  const NutritionHome({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/images/background4.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Foreground content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header (centered, no back button)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'Nutrition',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SF Pro Display',
                        color: Colors.black,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
                // Divider
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 0.5,
                  color: const Color(0xFFBDBDBD),
                ),
                const SizedBox(height: 16),
                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.black54),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'Search Food',
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                  color: Colors.black.withValues(alpha: 0.4)),
                            ),
                            onSubmitted: (q) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Search coming soon')),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 111),
                // Action cards grid (tighter, white boxes, accurate spacing)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 18,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.54,
                        children: [
                          _ActionCard(
                            assetPath: 'assets/images/camera.png',
                            title: 'Snap Meal',
                            subtitle: 'Scan, Snap & Upload',
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (c, a, s) => const SnapFood(),
                                  transitionDuration:
                                      const Duration(milliseconds: 300),
                                ),
                              );
                            },
                          ),
                          _ActionCard(
                            assetPath: 'assets/images/logfood.png',
                            title: 'Log Food',
                            subtitle: 'Log meal manually',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Log Food coming soon')),
                              );
                            },
                          ),
                          _ActionCard(
                            assetPath: 'assets/images/nutrition.png',
                            title: 'Nutrients',
                            subtitle: 'Macros & Micronutrients',
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (c, a, s) =>
                                      const NutrientsScreen(),
                                  transitionDuration:
                                      const Duration(milliseconds: 300),
                                ),
                              );
                            },
                          ),
                          _ActionCard(
                            assetPath: 'assets/images/Meal.png',
                            title: 'Meal History',
                            subtitle: 'Review your past meals',
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Meal History coming soon')),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 0),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Match outer edges of grid/search: use full container width inside 24px padding
                          final double cardWidth = constraints.maxWidth;
                          return Align(
                            alignment: Alignment.center,
                            child: Transform.translate(
                              offset: const Offset(0, -13.5),
                              child: SizedBox(
                                width: cardWidth,
                                child: _ActionCard(
                                  assetPath: 'assets/images/analytics.png',
                                  title: 'Analytics',
                                  subtitle: 'View your progress',
                                  showIcon: false,
                                  height: 52,
                                  titleFontSize: 15.5,
                                  subtitleFontSize: 11.5,
                                  centerPair: true,
                                  verticalPadding: 4,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content:
                                              Text('Analytics coming soon')),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
          // Bottom navigation (replicates home)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 90,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 0),
                child: Transform.translate(
                  offset: const Offset(0, -5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                          context, 'Home', 'assets/images/home.png', false),
                      _buildNavItem(context, 'Social',
                          'assets/images/socialicon.png', false),
                      _buildNavItem(context, 'Nutrition',
                          'assets/images/nutrition.png', true),
                      _buildNavItem(context, 'Workout',
                          'assets/images/dumbbell.png', false),
                      _buildNavItem(context, 'Profile',
                          'assets/images/profile.png', false),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, String label, String iconPath, bool isSelected) {
    return GestureDetector(
      onTap: () {
        if (label == 'Workout') {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, a, s) => ChooseWorkout(),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
          );
        } else if (label == 'Home') {
          Navigator.pushReplacement(
            context,
            PageRouteBuilder(
              pageBuilder: (context, a, s) => CodiaPage(),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            iconPath,
            width: 27.6,
            height: 27.6,
            color: isSelected ? Colors.black : Colors.grey,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.grey,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String assetPath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showIcon;
  final double? height;
  final double? titleFontSize;
  final double? subtitleFontSize;
  final bool centerPair;
  final double? verticalPadding;

  const _ActionCard({
    Key? key,
    required this.assetPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showIcon = true,
    this.height,
    this.titleFontSize,
    this.subtitleFontSize,
    this.centerPair = false,
    this.verticalPadding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: height ?? 92,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 0,
        shadowColor: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: verticalPadding ?? 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showIcon)
                  Image.asset(
                    assetPath,
                    width: 32,
                    height: 32,
                    color: Colors.black,
                    fit: BoxFit.contain,
                  ),
                if (showIcon) const SizedBox(height: 8),
                if (centerPair)
                  Column(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: titleFontSize ?? 15.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                          fontFamily: 'SF Pro Display',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 1.2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: subtitleFontSize ?? 11.5,
                          color: Colors.black.withValues(alpha: 0.65),
                          fontFamily: 'SF Pro Display',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                else ...[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: titleFontSize ?? 15.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      fontFamily: 'SF Pro Display',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 1.2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: subtitleFontSize ?? 11.5,
                      color: Colors.black.withValues(alpha: 0.65),
                      fontFamily: 'SF Pro Display',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
