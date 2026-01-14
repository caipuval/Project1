import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GoalOption { maintain, lose, gain }

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  GoalOption? _selectedGoal;

  // Save goal to SharedPreferences
  Future<void> _saveGoal() async {
    if (_selectedGoal != null) {
      try {
        final prefs = await SharedPreferences.getInstance();

        // DEBUG: Show all current keys
        debugPrint("\n===== BEFORE SAVING GOAL =====");
        debugPrint("All SharedPreferences keys: ${prefs.getKeys()}");

        // Save data - log the exact keys being used
        debugPrint("\n===== SAVING GOAL TO THESE KEYS =====");
        String goalValue = _selectedGoal == GoalOption.maintain
            ? 'maintain'
            : _selectedGoal == GoalOption.lose
                ? 'lose'
                : 'gain';
        debugPrint("Goal key: 'goal', Value: $goalValue");

        // Convert enum to string
        String goal = _selectedGoal == GoalOption.maintain
            ? 'maintain'
            : _selectedGoal == GoalOption.lose
                ? 'lose'
                : 'gain';

        await prefs.setString('goal', goal);

        // DEBUG: Also save as isGaining flag for compatibility
        bool isGaining = _selectedGoal == GoalOption.gain;
        await prefs.setBool('isGaining', isGaining);
        debugPrint("Also saving as isGaining key: Value: $isGaining");

        // DEBUG: Verify data was saved correctly
        debugPrint("\n===== AFTER SAVING GOAL =====");
        debugPrint("All SharedPreferences keys: ${prefs.getKeys()}");
        String? savedGoal = prefs.getString('goal');
        bool? savedIsGaining = prefs.getBool('isGaining');
        debugPrint("Saved goal: $savedGoal");
        debugPrint("Saved isGaining: $savedIsGaining");
      } catch (e) {
        debugPrint('Error saving goal: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Goal')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildGoalOption('Maintain Weight', GoalOption.maintain),
            const SizedBox(height: 16),
            _buildGoalOption('Lose Weight', GoalOption.lose),
            const SizedBox(height: 16),
            _buildGoalOption('Gain Weight', GoalOption.gain),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _selectedGoal != null
                  ? () async {
                      await _saveGoal();
                      if (mounted) Navigator.pop(context);
                    }
                  : null,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalOption(String label, GoalOption option) {
    final isSelected = _selectedGoal == option;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGoal = option;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
