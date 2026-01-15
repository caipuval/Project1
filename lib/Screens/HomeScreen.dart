import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../Features/codia/codia_page.dart';
import '../NewScreens/LogRunning.dart';
import 'WorkoutHistoryScreen.dart';
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flip_card/flip_card.dart';
import 'dart:async';
import '../core/utils/device_size_adapter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Health data
  int _steps = 0;
  double _calories = 0;
  bool _isAuthorized = false;
  bool _isLoading = true;

  // Health plugin
  final Health health = Health();
  StreamSubscription<HealthDataPoint>? _subscription;

  @override
  void initState() {
    super.initState();
    _fetchHealthData();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _fetchHealthData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get permissions
      final types = [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ];

      bool? hasPermissions = await health.hasPermissions(types);

      if (hasPermissions != true) {
        // Request permissions
        hasPermissions = await health.requestAuthorization(types);
      }

      if (hasPermissions == true) {
        setState(() {
          _isAuthorized = true;
        });

        // Get step count for today
        final now = DateTime.now();
        final midnight = DateTime(now.year, now.month, now.day);

        final steps = await health.getTotalStepsInInterval(midnight, now);

        if (steps != null) {
          setState(() {
            _steps = steps;
          });
        }

        // Get calories burned
        final caloriesData = await health.getHealthDataFromTypes(
          startTime: midnight,
          endTime: now,
          types: [HealthDataType.ACTIVE_ENERGY_BURNED],
        );

        double totalCalories = 0;
        for (var data in caloriesData) {
          totalCalories += (data.value as NumericHealthValue).numericValue;
        }

        setState(() {
          _calories = totalCalories;
        });
      } else {
        setState(() {
          _isAuthorized = false;
          // Use default placeholder data
          _steps = 5634;
          _calories = 253.7;
        });
      }
    } catch (e) {
      debugPrint('Error fetching health data: $e');
      setState(() {
        _isAuthorized = false;
        // Use default placeholder data
        _steps = 5634;
        _calories = 253.7;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });

      // Cache the data
      _cacheHealthData();
    }
  }

  Future<void> _cacheHealthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('health_steps', _steps);
      await prefs.setDouble('health_calories', _calories);
      await prefs.setString(
          'health_last_updated', DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error caching health data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: DeviceSizeAdapter.getResponsiveHorizontalPadding(context),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Fitness App',
                      style: TextStyle(
                        fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 24),
                        fontWeight: FontWeight.bold,
                        fontFamily: 'SF Pro Display',
                      ),
                    ),
                    CircleAvatar(
                      radius: DeviceSizeAdapter.getScaledSize(context, 20),
                      backgroundColor: Colors.grey[200],
                      child: Icon(
                        Icons.person,
                        color: Colors.black,
                        size: DeviceSizeAdapter.getResponsiveIconSize(context, 24),
                      ),
                    ),
                  ],
                ),
              ),

              // Health stats card
              Padding(
                padding: DeviceSizeAdapter.getResponsiveHorizontalPadding(context),
                child: FlipCard(
                  direction: FlipDirection.HORIZONTAL,
                  front: _buildStepsCard(),
                  back: _buildCaloriesCard(),
                ),
              ),

              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 24)),

              // Section title
              Padding(
                padding: DeviceSizeAdapter.getResponsiveHorizontalPadding(context),
                child: Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 18),
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
              ),

              // Workout history card
              Padding(
                padding: DeviceSizeAdapter.getResponsivePadding(context),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => WorkoutHistoryScreen()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 16)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: DeviceSizeAdapter.getResponsivePadding(context),
                      child: Row(
                        children: [
                          Container(
                            width: DeviceSizeAdapter.getScaledSize(context, 50),
                            height: DeviceSizeAdapter.getScaledSize(context, 50),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 12)),
                            ),
                            child: Icon(
                              Icons.history,
                              color: Colors.black,
                              size: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                            ),
                          ),
                          SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Workout History',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                                SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 4)),
                                Text(
                                  'View your workout records',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                    color: Colors.grey[600],
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey[400],
                            size: DeviceSizeAdapter.getResponsiveIconSize(context, 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Track running card
              Padding(
                padding: DeviceSizeAdapter.getResponsivePadding(context),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LogRunning()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 16)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: DeviceSizeAdapter.getResponsivePadding(context),
                      child: Row(
                        children: [
                          Container(
                            width: DeviceSizeAdapter.getScaledSize(context, 50),
                            height: DeviceSizeAdapter.getScaledSize(context, 50),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 12)),
                            ),
                            child: Icon(
                              Icons.directions_run,
                              color: Colors.black,
                              size: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                            ),
                          ),
                          SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Track Running',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                                SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 4)),
                                Text(
                                  'Log your running workouts',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                    color: Colors.grey[600],
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey[400],
                            size: DeviceSizeAdapter.getResponsiveIconSize(context, 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Food analysis card
              Padding(
                padding: DeviceSizeAdapter.getResponsivePadding(context),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CodiaPage()),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 16)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: DeviceSizeAdapter.getResponsivePadding(context),
                      child: Row(
                        children: [
                          Container(
                            width: DeviceSizeAdapter.getScaledSize(context, 50),
                            height: DeviceSizeAdapter.getScaledSize(context, 50),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 12)),
                            ),
                            child: Icon(
                              Icons.food_bank,
                              color: Colors.black,
                              size: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                            ),
                          ),
                          SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Food Analysis',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                                SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 4)),
                                Text(
                                  'Track your meals and nutrition',
                                  style: TextStyle(
                                    fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                    color: Colors.grey[600],
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.grey[400],
                            size: DeviceSizeAdapter.getResponsiveIconSize(context, 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepsCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
    return Container(
          height: DeviceSizeAdapter.getScaledHeight(context, 180),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[400]!, Colors.blue[800]!],
        ),
            borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 16)),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
                right: DeviceSizeAdapter.getScaledWidth(context, -20),
                bottom: DeviceSizeAdapter.getScaledHeight(context, -20),
            child: Icon(
              Icons.directions_walk,
                  size: DeviceSizeAdapter.getResponsiveIconSize(context, 150),
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Padding(
                padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.all(20)),
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Steps',
                            style: TextStyle(
                              color: Colors.white,
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 8)),
                          Text(
                            _steps.toString(),
                            style: TextStyle(
                              color: Colors.white,
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 32),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            _isAuthorized ? 'From Health App' : 'Estimated',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                            ),
                          ),
                          Spacer(),
                          Text(
                            'Tap to flip',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 12),
                            ),
                          ),
                          Icon(
                            Icons.swap_horiz,
                            color: Colors.white.withValues(alpha: 0.8),
                                size: DeviceSizeAdapter.getResponsiveIconSize(context, 16),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
        );
      },
    );
  }

  Widget _buildCaloriesCard() {
    return LayoutBuilder(
      builder: (context, constraints) {
    return Container(
          height: DeviceSizeAdapter.getScaledHeight(context, 180),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.orange[400]!, Colors.red[600]!],
        ),
            borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 16)),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
                right: DeviceSizeAdapter.getScaledWidth(context, -20),
                bottom: DeviceSizeAdapter.getScaledHeight(context, -20),
            child: Icon(
              Icons.local_fire_department,
                  size: DeviceSizeAdapter.getResponsiveIconSize(context, 150),
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Padding(
                padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.all(20)),
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Calories',
                            style: TextStyle(
                              color: Colors.white,
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 8)),
                          Text(
                            '${_calories.toStringAsFixed(1)} kcal',
                            style: TextStyle(
                              color: Colors.white,
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 32),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            _isAuthorized ? 'From Health App' : 'Estimated',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                            ),
                          ),
                          Spacer(),
                          Text(
                            'Tap to flip',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 12),
                            ),
                          ),
                          Icon(
                            Icons.swap_horiz,
                            color: Colors.white.withValues(alpha: 0.8),
                                size: DeviceSizeAdapter.getResponsiveIconSize(context, 16),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
        ],
      ),
        );
      },
    );
  }
}
