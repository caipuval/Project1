import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../codia/codia_page.dart' show NutritionTracker; // reuse tracker values
import 'dart:convert'; // Added for jsonDecode

// ---------- Top-level helper types for Micros ----------
class _RDA {
  final String display; // e.g., Vitamin C
  final double mg; // target in mg
  final String unit; // 'mg' or 'mcg'
  const _RDA(this.display, this.mg, this.unit);
}

class NutrientInfo {
  final String name;
  final String value;
  final String percent;
  final double progress;
  final Color progressColor;

  NutrientInfo({
    required this.name,
    required this.value,
    required this.percent,
    required this.progress,
    required this.progressColor,
  });
}

// RDAs (simplified targets)
const Map<String, _RDA> kVitaminRDA = {
  'vitamin a': _RDA('Vitamin A', 700, 'mcg'), // 700 mcg (from Nutrition.dart)
  'vitamin c': _RDA('Vitamin C', 75, 'mg'), // 75 mg (from Nutrition.dart)
  'vitamin d': _RDA('Vitamin D', 15, 'mcg'), // 15 mcg (from Nutrition.dart)
  'vitamin e': _RDA('Vitamin E', 15, 'mg'),
  'vitamin k': _RDA('Vitamin K', 90, 'mcg'), // 90 mcg (from Nutrition.dart)
  'vitamin b1': _RDA('Vitamin B1', 1.1, 'mg'), // 1.1 mg (from Nutrition.dart)
  'vitamin b2': _RDA('Vitamin B2', 1.1, 'mg'), // 1.1 mg (from Nutrition.dart)
  'vitamin b3': _RDA('Vitamin B3', 14, 'mg'), // 14 mg (from Nutrition.dart)
  'vitamin b5': _RDA('Vitamin B5', 5, 'mg'),
  'vitamin b6': _RDA('Vitamin B6', 1.3, 'mg'),
  'vitamin b7': _RDA('Vitamin B7', 30, 'mcg'), // 30 mcg (from Nutrition.dart)
  'vitamin b9': _RDA('Vitamin B9', 400, 'mcg'), // 400 mcg (from Nutrition.dart)
  'vitamin b12':
      _RDA('Vitamin B12', 2.4, 'mcg'), // 2.4 mcg (from Nutrition.dart)
};

const Map<String, _RDA> kMineralRDA = {
  'calcium': _RDA('Calcium', 1000, 'mg'), // 1000 mg (from Nutrition.dart)
  'chloride': _RDA('Chloride', 2300, 'mg'), // 2300 mg (from Nutrition.dart)
  'chromium': _RDA('Chromium', 35, 'mcg'), // 35 mcg (from Nutrition.dart)
  'copper': _RDA('Copper', 900, 'mcg'), // 900 mcg (from Nutrition.dart)
  'fluoride': _RDA('Fluoride', 4, 'mg'), // 4 mg (from Nutrition.dart)
  'iodine': _RDA('Iodine', 150, 'mcg'), // 150 mcg (from Nutrition.dart)
  'iron': _RDA('Iron', 18, 'mg'), // 18 mg (from Nutrition.dart)
  'magnesium': _RDA('Magnesium', 400, 'mg'), // 400 mg (from Nutrition.dart)
  'manganese': _RDA('Manganese', 2.3, 'mg'), // 2.3 mg (from Nutrition.dart)
  'molybdenum': _RDA('Molybdenum', 45, 'mcg'), // 45 mcg (from Nutrition.dart)
  'phosphorus': _RDA('Phosphorus', 700, 'mg'), // 700 mg (from Nutrition.dart)
  'potassium': _RDA('Potassium', 4700, 'mg'), // 4700 mg (from Nutrition.dart)
  'selenium': _RDA('Selenium', 55, 'mcg'), // 55 mcg (from Nutrition.dart)
  'sodium': _RDA('Sodium', 2300, 'mg'), // 2300 mg (from Nutrition.dart)
  'zinc': _RDA('Zinc', 11, 'mg'), // 11 mg (from Nutrition.dart)
};

class NutrientsScreen extends StatefulWidget {
  const NutrientsScreen({Key? key}) : super(key: key);

  @override
  State<NutrientsScreen> createState() => _NutrientsScreenState();
}

class _NutrientsScreenState extends State<NutrientsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int totalCalories = 0;
  int goalCalories = 0;
  // Dynamic meal totals and percents
  Map<String, int> _mealTotals = {
    'Breakfast': 0,
    'Lunch': 0,
    'Dinner': 0,
    'Snacks': 0,
  };
  Map<String, int> _mealPercents = {
    'Breakfast': 0,
    'Lunch': 0,
    'Dinner': 0,
    'Snacks': 0,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        if (_tabController.index == 1) {
          // Micros tab selected: sync and load micros
          final t = NutritionTracker();
          setState(() {
            totalCalories = t.consumedCalories;
          });
          _loadDailyMicros();
        } else if (_tabController.index == 0) {
          // Macros tab selected: refresh meals and pie chart
          _refreshMealsFromLogs();
        }
        // Trigger rebuild for tab content changes
        setState(() {});
      }
    });
    _hydrate();
  }

  Future<void> _hydrate() async {
    // Pull totals from NutritionTracker if available
    try {
      final tracker = NutritionTracker();
      setState(() {
        totalCalories = tracker.consumedCalories;
        if (tracker.targetCalories > 0) {
          goalCalories = tracker.targetCalories;
        }
      });
    } catch (_) {}

    // Try to read a saved goal from prefs if it exists
    try {
      final sp = await SharedPreferences.getInstance();
      final g = sp.getInt('targetCalories');
      if (g != null && g > 0) {
        setState(() {
          goalCalories = g;
        });
      }
    } catch (_) {}

    // Reasonable defaults if zero
    if (totalCalories <= 0) {
      setState(() {
        totalCalories = 1840; // fallback to example from mock
      });
    }

    // Also compute meals from today's logs
    await _refreshMealsFromLogs();
  }

  Future<void> _refreshMealsFromLogs() async {
    final sp = await SharedPreferences.getInstance();
    final today = DateTime.now().toString().split(' ')[0];
    final key = 'food_logs_$today';
    final Map<String, int> totals = {
      'Breakfast': 0,
      'Lunch': 0,
      'Dinner': 0,
      'Snacks': 0,
    };

    // Helper to bucket a timestamp and kcal
    void _addToBucket(int kcal, int millis) {
      if (kcal < 150) {
        totals['Snacks'] = totals['Snacks']! + kcal;
        return;
      }
      final date = DateTime.fromMillisecondsSinceEpoch(millis).toLocal();
      final h = date.hour; // 0-23
      if (h >= 5 && h <= 10) {
        totals['Breakfast'] = totals['Breakfast']! + kcal;
      } else if (h >= 11 && h <= 16) {
        totals['Lunch'] = totals['Lunch']! + kcal;
      } else {
        // 17:00 - 04:59
        totals['Dinner'] = totals['Dinner']! + kcal;
      }
    }

    // food_logs_<date>
    try {
      final raw = sp.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final c = item['calories'];
              final int? kcal = _toKcal(c);
              final int ts = (item['timestamp'] is int)
                  ? item['timestamp'] as int
                  : DateTime.now().millisecondsSinceEpoch;
              if (kcal != null) {
                _addToBucket(kcal, ts);
              }
            }
          }
        }
      }
    } catch (_) {}

    // Optionally include items from "food_cards" that have today's date
    try {
      final cardStrings = sp.getStringList('food_cards');
      if (cardStrings != null) {
        for (final s in cardStrings) {
          try {
            final m = jsonDecode(s);
            if (m is Map<String, dynamic>) {
              // Only count if it is today
              final int ts = (m['timestamp'] is int)
                  ? m['timestamp'] as int
                  : DateTime.now().millisecondsSinceEpoch;
              final dt = DateTime.fromMillisecondsSinceEpoch(ts).toLocal();
              final str = dt.toString().split(' ')[0];
              if (str != today) continue;

              final c = m['calories'] ?? m['kcal'];
              final int? kcal = _toKcal(c);
              if (kcal != null) {
                _addToBucket(kcal, ts);
              }
            }
          } catch (_) {}
        }
      }
    } catch (_) {}

    final sum = totals.values.fold<int>(0, (a, b) => a + b);
    setState(() {
      _mealTotals = totals;
      totalCalories = sum; // keep total consistent with meals
      if (sum > 0) {
        _mealPercents =
            totals.map((k, v) => MapEntry(k, ((v * 100) / sum).round()));
      } else {
        _mealPercents = {
          'Breakfast': 0,
          'Lunch': 0,
          'Dinner': 0,
          'Snacks': 0,
        };
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Load today's foods from SharedPreferences and return top 5 by calories (desc)
  Future<List<Map<String, dynamic>>> _loadTopFoodsToday() async {
    final sp = await SharedPreferences.getInstance();
    final today = DateTime.now().toString().split(' ')[0];
    final key = 'food_logs_$today';
    final List<Map<String, dynamic>> foods = [];

    try {
      final raw = sp.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final name = item['name']?.toString() ?? 'Food';
              final c = item['calories'];
              final int? kcals = _toKcal(c);
              if (kcals != null) {
                foods.add({'name': name, 'kcal': kcals});
              }
            }
          }
        }
      }
    } catch (_) {}

    // Also include items from unified feed ('food_cards') if present
    try {
      final cardStrings = sp.getStringList('food_cards');
      if (cardStrings != null) {
        for (final s in cardStrings) {
          try {
            final m = jsonDecode(s);
            if (m is Map<String, dynamic>) {
              final name = (m['name'] ?? m['foodName'] ?? 'Food').toString();
              final c = m['calories'] ?? m['kcal'];
              final int? kcals = _toKcal(c);
              if (kcals != null) {
                foods.add({'name': name, 'kcal': kcals});
              }
            }
          } catch (_) {}
        }
      }
    } catch (_) {}

    foods.sort((a, b) => (b['kcal'] as int).compareTo(a['kcal'] as int));
    if (foods.length > 5) return foods.sublist(0, 5);
    return foods;
  }

  int? _toKcal(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    final s = value.toString();
    final digits = RegExp(r"\d+").allMatches(s).map((m) => m.group(0)).join();
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background4.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Subtle white gradient overlay to avoid dark/black edges
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFFFFF),
                    Color(0xFFF8F8F8),
                    Color(0xFFF3F3F3),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 8),
                  // Header
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.black, size: 24),
                          onPressed: () => Navigator.pop(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Nutrients',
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
                        const SizedBox(width: 24),
                      ],
                    ),
                  ),
                  // Tabs
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(height: 1, color: Colors.black26),
                          ),
                        ),
                        TabBar(
                          controller: _tabController,
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.black54,
                          labelStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'SF Pro Display',
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: const UnderlineTabIndicator(
                            borderSide:
                                BorderSide(width: 1, color: Color(0xFF286AFF)),
                            insets: EdgeInsets.zero,
                          ),
                          tabs: const [
                            Tab(text: 'Macros'),
                            Tab(text: 'Micros'),
                            Tab(text: 'Other'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Today title
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'SF Pro Display',
                        color: Colors.black,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Card with pie and legend
                  if (_tabController.index != 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: _buildTodayCard(context),
                    ),
                  // Micros cards (visible only on Micros tab)
                  if (_tabController.index == 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 8),
                      child: _buildMicrosBoxes(),
                    ),
                  const SizedBox(height: 30),
                  // Top Calorie Foods header
                  if (_tabController.index != 1) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 28),
                      child: Text(
                        'Top Calorie Foods',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'SF Pro Display',
                          color: Colors.black,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: FutureBuilder<List<Map<String, dynamic>>>(
                        future: _loadTopFoodsToday(),
                        builder: (context, snap) {
                          final items = snap.data ?? const [];
                          if (items.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final it = items[index];
                              return Column(
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            it['name'] as String,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400,
                                              fontFamily: 'SF Pro Display',
                                            ),
                                          ),
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Image.asset(
                                                'assets/images/energy.png',
                                                width: 21,
                                                height: 21,
                                                color: Colors.black87),
                                            const SizedBox(width: 8),
                                            Text(
                                              '${it['kcal']}',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w400,
                                                fontFamily: 'SF Pro Display',
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Color(0x1F000000),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayCard(BuildContext context) {
    final nonZeroCount = (_mealPercents.values.where((v) => v > 0)).length;
    final bool singleSlice = nonZeroCount == 1;
    final bool emptyDay = totalCalories == 0 || nonZeroCount == 0;
    final sections = [
      _pieSection(_mealPercents['Breakfast'] ?? 0, const Color(0xFF90CAF9),
          singleSlice),
      _pieSection(
          _mealPercents['Lunch'] ?? 0, const Color(0xFF42A5F4), singleSlice),
      _pieSection(
          _mealPercents['Dinner'] ?? 0, const Color(0xFF1976D2), singleSlice),
      _pieSection(
          _mealPercents['Snacks'] ?? 0, const Color(0xFFC590DB), singleSlice),
    ];

    int kcal(String meal) => _mealTotals[meal] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 8),
          )
        ],
      ),
      // Reduce top extension by 3px, extend bottom by 15px total (additional 6px)
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 33),
      child: Column(
        children: [
          const SizedBox(height: 9),
          // Pie chart on top - no AspectRatio wrapper
          SizedBox(
            height: 196,
            child: emptyDay
                ? Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.black.withValues(alpha: 0.1), width: 2),
                    ),
                  )
                : PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 0,
                      sectionsSpace: 0,
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          // Legend below pie chart, centered as a group with two rows
          LayoutBuilder(builder: (context, constraints) {
            final double gap = 12;
            final double sideMargin = 5; // create equal left/right margins
            final double groupWidth = constraints.maxWidth - sideMargin * 2;
            return Center(
              child: SizedBox(
                width: groupWidth,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: _legendItem(
                              const Color(0xFF90CAF9),
                              'Breakfast',
                              '${_mealPercents['Breakfast']}% (${kcal('Breakfast')} kcal)',
                            ),
                          ),
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: _legendItem(
                              const Color(0xFF42A5F4),
                              'Lunch',
                              '${_mealPercents['Lunch']}% (${kcal('Lunch')} kcal)',
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: gap),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.translate(
                            offset: const Offset(15, 0),
                            child: _legendItem(
                              const Color(0xFF1976D2),
                              'Dinner',
                              '${_mealPercents['Dinner']}% (${kcal('Dinner')} kcal)',
                            ),
                          ),
                          const SizedBox(height: 6),
                          Transform.translate(
                            offset: const Offset(15, 0),
                            child: _legendItem(
                              const Color(0xFFC590DB),
                              'Snacks',
                              '${_mealPercents['Snacks']}% (${kcal('Snacks')} kcal)',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 2),
          // Calorie summary at bottom (moved up earlier; move slightly down now)
          Transform.translate(
            offset: const Offset(0, 14),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/energy.png',
                          width: 18, height: 18, color: Colors.black87),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Calories: $totalCalories',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'SF Pro Display',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/images/trophy.png',
                          width: 18, height: 18, color: Colors.black87),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Goal: ${goalCalories > 0 ? goalCalories : NutritionTracker().targetCalories}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'SF Pro Display',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Dots removed as per design

  PieChartSectionData _pieSection(int percent, Color color,
      [bool centerTitle = false]) {
    return PieChartSectionData(
      color: color,
      value: percent.toDouble(),
      title: '$percent%',
      radius: 97,
      titleStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w400,
        fontSize: 18,
        fontFamily: 'SF Pro Display',
      ),
      titlePositionPercentageOffset: centerTitle ? 0.0 : 0.6,
    );
  }

  Widget _legendItem(Color color, String label, String subtitle) {
    return SizedBox(
      height: 46,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'SF Pro Display',
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.black.withValues(alpha: 0.5),
                  fontFamily: 'SF Pro Display',
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  // Removed old static _buildTopFoodsList (now dynamic)

  // ---------- Micros (vitamins/minerals) ----------
  Map<String, num> _vitamins = {}; // e.g., Vitamin C (mg)
  Map<String, num> _minerals = {}; // e.g., Iron (mg)

  Future<void> _loadDailyMicros() async {
    debugPrint('🔄 Loading daily micros from individual nutrition.dart files...');
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD

    Map<String, num> vitamins = {};
    Map<String, num> minerals = {};

    // Get all food_cards for today
    final List<String>? storedCards = prefs.getStringList('food_cards');
    if (storedCards != null) {
      debugPrint('🔍 Found ${storedCards.length} total food cards');

      for (String cardJson in storedCards) {
        try {
          final Map<String, dynamic> card = jsonDecode(cardJson);
          final ts = (card['timestamp'] is int)
              ? card['timestamp'] as int
              : DateTime.now().millisecondsSinceEpoch;
          final d = DateTime.fromMillisecondsSinceEpoch(ts)
              .toLocal()
              .toString()
              .split(' ')[0];

          // Only process today's cards
          if (d == today && card.containsKey('name')) {
            // Generate scan ID like in codia_page.dart
            String foodName = card['name']
                .toString()
                .toLowerCase()
                .trim()
                .replaceAll(' ', '_');
            String scanId = "food_nutrition_$foodName";

            debugPrint('📊 Processing $scanId for ${card['name']}');

            // Try to load nutrition data from individual nutrition.dart files
            List<String> possibleKeys = [
              'food_nutrition_data_$scanId',
              'nutrition_data_$scanId',
              'fresh_nutrition_data_$scanId',
            ];

            bool foundData = false;
            for (String key in possibleKeys) {
              String? nutritionJson;
              if (key.startsWith('fresh_nutrition_data_')) {
                // Fresh data flag - get actual data
                String? freshFlag = prefs.getString(key);
                if (freshFlag != null) {
                  nutritionJson =
                      prefs.getString('food_nutrition_data_$scanId') ??
                          prefs.getString('nutrition_data_$scanId');
                  debugPrint('🔥 Found fresh data flag for $scanId');
                }
              } else {
                nutritionJson = prefs.getString(key);
              }

              if (nutritionJson != null && nutritionJson.isNotEmpty) {
                try {
                  final Map<String, dynamic> nutritionData =
                      jsonDecode(nutritionJson);

                  // Aggregate vitamins data
                  if (nutritionData.containsKey('vitamins')) {
                    final vitaminData =
                        nutritionData['vitamins'] as Map<String, dynamic>;
                    vitaminData.forEach((vitaminName, vitaminInfo) {
                      if (vitaminInfo is Map<String, dynamic> &&
                          vitaminInfo.containsKey('value')) {
                        // Parse current value from "X.X/Y.Y unit" format
                        final valueStr = vitaminInfo['value'].toString();
                        final parts = valueStr.split('/');
                        if (parts.isNotEmpty) {
                          final currentValueStr = parts[0].trim();
                          final currentValue =
                              double.tryParse(currentValueStr) ?? 0.0;

                          if (currentValue > 0) {
                            // Convert mcg to mg for consistency
                            final normalizedValue = valueStr.contains('mcg')
                                ? currentValue / 1000.0
                                : currentValue;

                            final normalizedKey =
                                vitaminName.toLowerCase().replaceAll(' ', '_');
                            vitamins[normalizedKey] =
                                (vitamins[normalizedKey] ?? 0) +
                                    normalizedValue;
                            debugPrint(
                                '  ✅ Added ${vitaminName}: +${normalizedValue}mg');
                          }
                        }
                      }
                    });
                  }

                  // Aggregate minerals data
                  if (nutritionData.containsKey('minerals')) {
                    final mineralData =
                        nutritionData['minerals'] as Map<String, dynamic>;
                    mineralData.forEach((mineralName, mineralInfo) {
                      if (mineralInfo is Map<String, dynamic> &&
                          mineralInfo.containsKey('value')) {
                        // Parse current value from "X.X/Y.Y unit" format
                        final valueStr = mineralInfo['value'].toString();
                        final parts = valueStr.split('/');
                        if (parts.isNotEmpty) {
                          final currentValueStr = parts[0].trim();
                          final currentValue =
                              double.tryParse(currentValueStr) ?? 0.0;

                          if (currentValue > 0) {
                            // Convert mcg to mg for consistency
                            final normalizedValue = valueStr.contains('mcg')
                                ? currentValue / 1000.0
                                : currentValue;

                            final normalizedKey =
                                mineralName.toLowerCase().replaceAll(' ', '_');
                            minerals[normalizedKey] =
                                (minerals[normalizedKey] ?? 0) +
                                    normalizedValue;
                            debugPrint(
                                '  ✅ Added ${mineralName}: +${normalizedValue}mg');
                          }
                        }
                      }
                    });
                  }

                  foundData = true;
                  debugPrint(
                      '✅ Successfully aggregated nutrition data from $scanId');
                  break; // Found data, stop trying other keys
                } catch (e) {
                  debugPrint('❌ Error parsing nutrition data for $scanId: $e');
                }
              }
            }

            if (!foundData) {
              debugPrint('⚠️ No nutrition data found for $scanId');
            }
          }
        } catch (e) {
          debugPrint('❌ Error processing food card: $e');
        }
      }
    }

    debugPrint('🔄 Final aggregated vitamins: ${vitamins.length} entries');
    debugPrint('🔄 Final aggregated minerals: ${minerals.length} entries');

    // Debug output
    vitamins.forEach((key, value) {
      if (value > 0) debugPrint('  📊 $key: ${value}mg');
    });
    minerals.forEach((key, value) {
      if (value > 0) debugPrint('  📊 $key: ${value}mg');
    });

    setState(() {
      _vitamins = vitamins;
      _minerals = minerals;
    });
  }

  Widget _buildMicrosBoxes() {
    return Column(
      children: [
        // Vitamins Section
        _buildNutrientSection(
          title: "Vitamins",
          count: "${_countNonZeroVitamins()}/13",
          nutrients: _getVitaminsList(),
        ),

        const SizedBox(height: 20),

        // Minerals Section
        _buildNutrientSection(
          title: "Minerals",
          count: "${_countNonZeroMinerals()}/15",
          nutrients: _getMineralsList(),
        ),
      ],
    );
  }

  int _countNonZeroVitamins() {
    return kVitaminRDA.keys
        .where((key) => (_vitamins[_normalizeKey(key)] ?? 0) > 0)
        .length;
  }

  int _countNonZeroMinerals() {
    return kMineralRDA.keys
        .where((key) => (_minerals[_normalizeKey(key)] ?? 0) > 0)
        .length;
  }

  List<NutrientInfo> _getVitaminsList() {
    final List<NutrientInfo> nutrients = [];
    kVitaminRDA.forEach((key, spec) {
      final mg = _vitamins[_normalizeKey(key)] ?? 0;
      final targetMg = spec.mg;
      final progress =
          targetMg > 0 ? (mg.toDouble() / targetMg).clamp(0, 2).toDouble() : 0;
      final percent = (progress * 100).round();

      Color progressColor;
      if (percent > 100) {
        progressColor = Colors.green;
      } else if (percent > 50) {
        progressColor = Colors.orange;
      } else if (percent > 0) {
        progressColor = Colors.red;
      } else {
        progressColor = Colors.grey;
      }

      nutrients.add(NutrientInfo(
        name: spec.display,
        value:
            '${mg.toStringAsFixed(1)}/${targetMg.toStringAsFixed(0)} ${spec.unit}',
        percent: '${percent}%',
        progress: progress.toDouble(),
        progressColor: progressColor,
      ));
    });
    return nutrients;
  }

  List<NutrientInfo> _getMineralsList() {
    final List<NutrientInfo> nutrients = [];
    kMineralRDA.forEach((key, spec) {
      final mg = _minerals[_normalizeKey(key)] ?? 0;
      final targetMg = spec.mg;
      final progress =
          targetMg > 0 ? (mg.toDouble() / targetMg).clamp(0, 2).toDouble() : 0;
      final percent = (progress * 100).round();

      Color progressColor;
      if (percent > 100) {
        progressColor = Colors.green;
      } else if (percent > 50) {
        progressColor = Colors.orange;
      } else if (percent > 0) {
        progressColor = Colors.red;
      } else {
        progressColor = Colors.grey;
      }

      nutrients.add(NutrientInfo(
        name: spec.display,
        value:
            '${mg.toStringAsFixed(1)}/${targetMg.toStringAsFixed(0)} ${spec.unit}',
        percent: '${percent}%',
        progress: progress.toDouble(),
        progressColor: progressColor,
      ));
    });
    return nutrients;
  }

  Widget _buildNutrientSection({
    required String title,
    required String count,
    required List<NutrientInfo> nutrients,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header section with divider
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Title in exact center
                Center(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'SF Pro',
                    ),
                  ),
                ),
                // Row for info icon, spacer, and count
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Info icon on left
                    GestureDetector(
                      onTap: () {
                        // Info dialog implementation
                      },
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black, width: 1),
                        ),
                        child: const Center(
                          child: Text(
                            "i",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'SF Pro',
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Counter on right
                    Text(
                      count,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                        fontFamily: 'SF Pro',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider line under header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.withValues(alpha: 0.3),
            ),
          ),

          // Nutrients list
          Padding(
            padding: const EdgeInsets.all(20), // EXACT from Nutrition.dart
            child: Column(
              children: nutrients.map((nutrient) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nutrient name and values row
                    Row(
                      children: [
                        // Name
                        Expanded(
                          flex: 2,
                          child: Text(
                            nutrient.name,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.black,
                              fontFamily: 'SF Pro',
                            ),
                          ),
                        ),
                        // Value
                        Expanded(
                          flex: 2,
                          child: Text(
                            nutrient.value,
                            style: const TextStyle(
                              fontSize: 13,
                              fontFamily: 'SF Pro',
                              color: Colors.black,
                            ),
                          ),
                        ),
                        // Percentage
                        Text(
                          nutrient.percent,
                          style: const TextStyle(
                            fontSize: 14,
                            fontFamily: 'SF Pro',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6), // EXACT from Nutrition.dart

                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: nutrient.progress.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: Colors.grey.withValues(alpha: 0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            nutrient.progressColor),
                      ),
                    ),

                    const SizedBox(height: 12), // EXACT from Nutrition.dart
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- RDAs and row widgets ----------
  String _normalizeKey(String k) => k.toString().trim().toLowerCase();
}
