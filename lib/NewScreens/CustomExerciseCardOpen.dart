import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/cupertino.dart';

// Custom scroll physics optimized for mouse wheel
class SlowScrollPhysics extends ScrollPhysics {
  const SlowScrollPhysics({ScrollPhysics? parent}) : super(parent: parent);

  @override
  SlowScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return SlowScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    return offset * 0.4; // Slow down by 60%
  }
}

class CustomExerciseCardOpen extends StatefulWidget {
  final Map<String, dynamic> workoutData;

  const CustomExerciseCardOpen({Key? key, required this.workoutData}) : super(key: key);

  @override
  State<CustomExerciseCardOpen> createState() => _CustomExerciseCardOpenState();
}

class _CustomExerciseCardOpenState extends State<CustomExerciseCardOpen>
    with TickerProviderStateMixin {
  bool _isLiked = false;
  bool _isBookmarked = false;
  int _counter = 1;

  late AnimationController _bookmarkController;
  late Animation<double> _bookmarkScaleAnimation;
  late AnimationController _likeController;
  late Animation<double> _likeScaleAnimation;

  // Initialize with default values
  String _workoutName = 'Custom Exercise';
  String _workoutType = 'Custom';
  String _calories = '0';

  @override
  void initState() {
    super.initState();
    _loadWorkoutData();
    _initializeAnimations();
    _loadSavedState();
  }

  void _loadWorkoutData() {
    _workoutName = widget.workoutData['name'] ?? 
                  widget.workoutData['workoutName'] ?? 
                  'Custom Exercise';
    _workoutType = widget.workoutData['workoutType'] ?? 
                  widget.workoutData['type'] ?? 
                  'Custom';
    _calories = (widget.workoutData['calories'] ?? '0').toString();
    _counter = widget.workoutData['counter'] ?? 1;
  }

  void _initializeAnimations() {
    _bookmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _bookmarkScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _bookmarkController, curve: Curves.easeInOut),
    );

    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _likeScaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _likeController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLiked = prefs.getBool('custom_exercise_${_workoutName}_liked') ?? false;
      _isBookmarked = prefs.getBool('custom_exercise_${_workoutName}_bookmarked') ?? false;
    });
  }

  @override
  void dispose() {
    _bookmarkController.dispose();
    _likeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const SlowScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.white,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: AnimatedBuilder(
                  animation: _likeScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _likeScaleAnimation.value,
                      child: Icon(
                        _isLiked ? Icons.favorite : Icons.favorite_border,
                        color: _isLiked ? Colors.red : Colors.black,
                      ),
                    );
                  },
                ),
                onPressed: () {
                  setState(() {
                    _isLiked = !_isLiked;
                  });
                  _likeController.forward().then((_) => _likeController.reverse());
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool('custom_exercise_${_workoutName}_liked', _isLiked);
                  });
                },
              ),
              IconButton(
                icon: AnimatedBuilder(
                  animation: _bookmarkScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _bookmarkScaleAnimation.value,
                      child: Icon(
                        _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.black,
                      ),
                    );
                  },
                ),
                onPressed: () {
                  setState(() {
                    _isBookmarked = !_isBookmarked;
                  });
                  _bookmarkController.forward().then((_) => _bookmarkController.reverse());
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setBool('custom_exercise_${_workoutName}_bookmarked', _isBookmarked);
                  });
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _workoutName,
                style: const TextStyle(color: Colors.black, fontSize: 18),
              ),
              centerTitle: true,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Type: $_workoutType',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Calories: $_calories',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Counter: $_counter',
                    style: const TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
