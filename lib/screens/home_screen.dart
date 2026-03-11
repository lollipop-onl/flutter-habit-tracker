import 'package:flutter/material.dart';
import '../services/habit_service.dart';
import '../widgets/add_habit_dialog.dart';
import '../widgets/habit_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _habitService = HabitService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    await _habitService.loadHabits();
    setState(() => _isLoading = false);
  }

  double get _completionRate {
    final habits = _habitService.habits;
    if (habits.isEmpty) return 0.0;
    return habits.where((h) => h.isDone).length / habits.length;
  }

  String get _completionLabel {
    final habits = _habitService.habits;
    final done = habits.where((h) => h.isDone).length;
    return '$done / ${habits.length} 完了';
  }

  Future<void> _addHabit() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const AddHabitDialog(),
    );
    if (result != null) {
      await _habitService.addHabit(result['name']!, result['emoji']!);
      setState(() {});
    }
  }

  Future<void> _toggleHabit(String id) async {
    await _habitService.toggleHabit(id);
    setState(() {});
  }

  Future<void> _deleteHabit(String id) async {
    await _habitService.deleteHabit(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final habits = _habitService.habits;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '今日の達成率',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      _completionLabel,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _completionRate,
                    minHeight: 12,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: habits.isEmpty
                ? const Center(
                    child: Text('習慣を追加しましょう！'),
                  )
                : ListView.builder(
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      return HabitTile(
                        habit: habit,
                        onToggle: () => _toggleHabit(habit.id),
                        onDelete: () => _deleteHabit(habit.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addHabit,
        child: const Icon(Icons.add),
      ),
    );
  }
}
