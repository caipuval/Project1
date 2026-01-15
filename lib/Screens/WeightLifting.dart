import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../NewScreens/AddRoutine.dart';
import '../NewScreens/StartWorkout.dart';
import '../NewScreens/ChooseWorkout.dart';
import '../Widgets/WorkoutSessionBanner.dart';
import '../WorkoutSession/WorkoutSessionProvider.dart';
import 'package:provider/provider.dart';
import '../core/utils/device_size_adapter.dart';

class WeightLifting extends StatefulWidget {
  const WeightLifting({Key? key}) : super(key: key);

  @override
  State<WeightLifting> createState() => _WeightLiftingState();
}

class _WeightLiftingState extends State<WeightLifting> {
  bool _isRoutineExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              // Background Image
              Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/background4.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Main Content
              Scaffold(
                backgroundColor: Colors.transparent,
                appBar: PreferredSize(
                  preferredSize: Size.fromHeight(kToolbarHeight),
                  child: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    automaticallyImplyLeading: false,
                    flexibleSpace: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 29).copyWith(top: 16, bottom: 8.5)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: Icon(Icons.arrow_back, color: Colors.black, size: DeviceSizeAdapter.getResponsiveIconSize(context, 24)),
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                    PageRouteBuilder(
                                      opaque: false,
                                      pageBuilder: (context, animation, secondaryAnimation) => ChooseWorkout(),
                                      transitionsBuilder: (context, animation, secondaryAnimation, child) {
                                        return Stack(
                                          children: [
                                            child,
                                            SlideTransition(
                                              position: Tween<Offset>(
                                                begin: Offset.zero,
                                                end: const Offset(1.0, 0.0),
                                              ).animate(CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeInOut,
                                              )),
                                              child: Container(
                                                color: Colors.transparent,
                                                child: this.widget,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  );
                                },
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints(),
                              ),
                              Text(
                                'Weight Lifting',
                                style: TextStyle(
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 24),
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'SF Pro Display',
                                  color: Colors.black,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 24)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                body: Column(
                  children: [
                    // Divider line
                    Container(
                      margin: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 29)),
                      height: DeviceSizeAdapter.getScaledHeight(context, 0.5),
                      color: Color(0xFFBDBDBD),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 29)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 20)),
                              // Quick Start Section
                              Text(
                                'Quick Start',
                                style: TextStyle(
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 22),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontFamily: 'SF Pro Display',
                                ),
                              ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 15)),
                              // Start Workout Button
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () {
                                      debugPrint('Start Workout tapped');
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const StartWorkoutScreen(),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                    child: Padding(
                                      padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.all(16)),
                                      child: Row(
                                        children: [
                                          Image.asset(
                                            'assets/images/add.png',
                                            width: DeviceSizeAdapter.getResponsiveIconSize(context, 20),
                                            height: DeviceSizeAdapter.getResponsiveIconSize(context, 20),
                                          ),
                                          SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 12)),
                                          Text(
                                            'Start Workout',
                                            style: TextStyle(
                                              fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                              fontFamily: 'SF Pro Display',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 29)),
                              // Routines Section
                              Text(
                                'Routines',
                                style: TextStyle(
                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 22),
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  fontFamily: 'SF Pro Display',
                                ),
                              ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 15)),
                              // Routines Row
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: DeviceSizeAdapter.getScaledHeight(context, 90),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.05),
                                            blurRadius: 10,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    const AddRoutine(),
                                              ),
                                            );
                                          },
                                          borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                'assets/images/clipboard.png',
                                                width: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                                                height: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                                                fit: BoxFit.contain,
                                              ),
                                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 8)),
                                              Text(
                                                'Add Routine',
                                                style: TextStyle(
                                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                  fontFamily: 'SF Pro Display',
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 15)),
                                  Expanded(
                                    child: Container(
                                      height: DeviceSizeAdapter.getScaledHeight(context, 90),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.05),
                                            blurRadius: 10,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () {
                                            // Handle routines for you
                                          },
                                          borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Image.asset(
                                                'assets/images/profile.png',
                                                width: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                                                height: DeviceSizeAdapter.getResponsiveIconSize(context, 28),
                                                fit: BoxFit.contain,
                                              ),
                                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 8)),
                                              Text(
                                                'Routines For You',
                                                style: TextStyle(
                                                  fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                                  fontWeight: FontWeight.w500,
                                                  color: Colors.black,
                                                  fontFamily: 'SF Pro Display',
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 15)),
                              // My Routines Button
                              Align(
                                alignment: Alignment.centerLeft,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isRoutineExpanded = !_isRoutineExpanded;
                                    });
                                  },
                                  child: Container(
                                    height: DeviceSizeAdapter.getScaledHeight(context, 36),
                                    decoration: BoxDecoration(
                                      color: Color(0xFFEEEEEE),
                                      borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 20)),
                                    ),
                                    child: Padding(
                                      padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.symmetric(horizontal: 14, vertical: 6)),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'My Routines (1)',
                                            style: TextStyle(
                                              fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 13),
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                              fontFamily: 'SF Pro Display',
                                            ),
                                          ),
                                          SizedBox(width: DeviceSizeAdapter.getResponsiveSpacing(context, 4)),
                                          Icon(
                                            _isRoutineExpanded
                                                ? Icons.keyboard_arrow_up_rounded
                                                : Icons.keyboard_arrow_down_rounded,
                                            size: DeviceSizeAdapter.getResponsiveIconSize(context, 18),
                                            color: Colors.black,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (_isRoutineExpanded) ...[
                                SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 20)),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 15)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 10,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: DeviceSizeAdapter.getScaledPadding(context, EdgeInsets.all(16)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Push',
                                          style: TextStyle(
                                            fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 16),
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black,
                                            fontFamily: 'SF Pro Display',
                                          ),
                                        ),
                                        SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 8)),
                                        Text(
                                          'Bench Press (Barbell), Incline Chest Press (Machine), Triceps Pushdown...',
                                          style: TextStyle(
                                            fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 13),
                                            fontWeight: FontWeight.normal,
                                            color: Colors.grey[600],
                                            fontFamily: 'SF Pro Display',
                                          ),
                                        ),
                                        SizedBox(height: DeviceSizeAdapter.getResponsiveSpacing(context, 16)),
                                        SizedBox(
                                          width: double.infinity,
                                          height: DeviceSizeAdapter.getScaledHeight(context, 48),
                                          child: ElevatedButton(
                                            onPressed: () {
                                              // Handle start routine
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(DeviceSizeAdapter.getResponsiveRadius(context, 24)),
                                              ),
                                            ),
                                            child: Text(
                                              'Start Routine',
                                              style: TextStyle(
                                                fontSize: DeviceSizeAdapter.getResponsiveFontSize(context, 14),
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white,
                                                fontFamily: 'SF Pro Display',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Add a white background container to fill the bottom 20px gap
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: DeviceSizeAdapter.getScaledHeight(context, 20.0),
          child: Container(color: Colors.white),
        ),
        Consumer<WorkoutSessionProvider>(
          builder: (context, session, child) {
            if (!session.isActive) return SizedBox.shrink();
            return Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: WorkoutSessionBanner(extendToBottom: true),
            );
          },
        ),
      ],
    );
  }
}
