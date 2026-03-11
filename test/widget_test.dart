import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/habit.dart';

void main() {
  test('Habit toJson and fromJson round-trip', () {
    final habit = Habit(
      id: 'test-id',
      name: '運動',
      emoji: '🏃',
      isDone: true,
      createdAt: DateTime(2026, 1, 1),
    );

    final json = habit.toJson();
    final restored = Habit.fromJson(json);

    expect(restored.id, habit.id);
    expect(restored.name, habit.name);
    expect(restored.emoji, habit.emoji);
    expect(restored.isDone, habit.isDone);
    expect(restored.createdAt, habit.createdAt);
  });
}
