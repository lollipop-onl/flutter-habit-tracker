import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';

class HabitService {
  static const _habitsKey = 'habits';
  static const _savedDateKey = 'saved_date';
  static const _historyKey = 'history';
  static const _uuid = Uuid();

  List<Habit> _habits = [];
  List<Habit> get habits => _habits;

  Future<void> loadHabits() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayString();
      final savedDate = prefs.getString(_savedDateKey);
      final habitsJson = prefs.getString(_habitsKey);

      if (habitsJson != null) {
        final List<dynamic> decoded = jsonDecode(habitsJson);
        _habits = decoded.map((e) => Habit.fromJson(e)).toList();
      }

      if (savedDate != null && savedDate != today) {
        // Save yesterday's completion to history before resetting
        await _saveToHistory(savedDate);
        for (final habit in _habits) {
          habit.isDone = false;
        }
        await saveHabits();
      }

      await updateWidget();
    } catch (e) {
      debugPrint('Failed to load habits: $e');
    }
  }

  Future<void> saveHabits() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_habits.map((h) => h.toJson()).toList());
      await prefs.setString(_habitsKey, encoded);
      await prefs.setString(_savedDateKey, _todayString());
    } catch (e) {
      debugPrint('Failed to save habits: $e');
    }
  }

  Future<void> addHabit(String name, String emoji) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      emoji: emoji,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    await saveHabits();
    await updateWidget();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((h) => h.id == id);
    await saveHabits();
    await updateWidget();
  }

  Future<void> toggleHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index != -1) {
      _habits[index].isDone = !_habits[index].isDone;
      await saveHabits();
      await updateWidget();
    }
  }

  Future<void> updateWidget() async {
    try {
      final widgetHabits = _habits.take(5).map((h) {
        return {'name': h.name, 'emoji': h.emoji, 'done': h.isDone};
      }).toList();

      final total = _habits.length;
      final done = _habits.where((h) => h.isDone).length;
      final rate = total > 0 ? done / total : 0.0;
      final label = '$done / $total 完了';

      await HomeWidget.saveWidgetData<String>('hw_habits_json', jsonEncode(widgetHabits));
      await HomeWidget.saveWidgetData<String>('hw_completion_rate', rate.toString());
      await HomeWidget.saveWidgetData<String>('hw_today_label', label);
      await HomeWidget.updateWidget(androidName: 'HabitWidgetProvider');
    } catch (e) {
      debugPrint('Failed to update widget: $e');
    }
  }

  Future<void> _saveToHistory(String date) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);
      Map<String, dynamic> history = {};
      if (historyJson != null) {
        history = jsonDecode(historyJson);
      }

      history[date] = _habits.map((h) {
        return {'id': h.id, 'name': h.name, 'emoji': h.emoji, 'isDone': h.isDone};
      }).toList();

      // Keep only 7 days of history
      final keys = history.keys.toList()..sort();
      while (keys.length > 7) {
        history.remove(keys.removeAt(0));
      }

      await prefs.setString(_historyKey, jsonEncode(history));
    } catch (e) {
      debugPrint('Failed to save history: $e');
    }
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
