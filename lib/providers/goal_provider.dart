import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/goal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

final goalProvider = StateNotifierProvider<GoalNotifier, Goal?>((ref) {
  return GoalNotifier();
});

class GoalNotifier extends StateNotifier<Goal?> {
  GoalNotifier() : super(null) {
    _loadGoal();
  }

  Future<void> _loadGoal() async {
    final prefs = await SharedPreferences.getInstance();
    final goalString = prefs.getString('user_goal');
    if (goalString != null) {
      state = Goal.fromMap(json.decode(goalString));
    }
  }

  Future<void> setGoal(String title, double targetAmount) async {
    final newGoal = Goal(title: title, targetAmount: targetAmount);
    state = newGoal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_goal', json.encode(newGoal.toMap()));
  }

  Future<void> clearGoal() async {
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_goal');
  }
}
