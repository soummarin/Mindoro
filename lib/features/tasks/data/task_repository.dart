import 'dart:async';

import 'package:mindoro/features/tasks/data/models/task_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class TaskRepository {
  Future<List<TaskItem>> fetchTasks(String userId);

  Stream<List<TaskItem>> watchTasks(String userId);

  Future<TaskItem> createTask({
    required String userId,
    required String title,
    int expectedRounds = 1,
    String? colorHex,
  });

  Future<void> updateTask(TaskItem task);

  Future<void> deleteTask(String taskId);
}

class SupabaseTaskRepository implements TaskRepository {
  SupabaseTaskRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<TaskItem>> fetchTasks(String userId) async {
    final rows = await _client
        .from('tasks')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => TaskItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Stream<List<TaskItem>> watchTasks(String userId) {
    final controller = StreamController<List<TaskItem>>.broadcast();

    Future<void> emit() async {
      final list = await fetchTasks(userId);
      if (!controller.isClosed) controller.add(list);
    }

    emit();

    final channel = _client.channel('public:tasks:$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'tasks',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (_) => emit(),
      )
      ..subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  @override
  Future<TaskItem> createTask({
    required String userId,
    required String title,
    int expectedRounds = 1,
    String? colorHex,
  }) async {
    final row = await _client
        .from('tasks')
        .insert({
          'user_id': userId,
          'title': title,
          'completed': false,
          'expected_rounds': expectedRounds,
          'color_hex': colorHex,
        })
        .select()
        .single();
    return TaskItem.fromMap(Map<String, dynamic>.from(row));
  }

  @override
  Future<void> updateTask(TaskItem task) async {
    await _client.from('tasks').update({
      'title': task.title,
      'completed': task.completed,
      'expected_rounds': task.expectedRounds,
      'completed_rounds': task.completedRounds,
      'color_hex': task.colorHex,
    }).eq('id', task.id);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _client.from('tasks').delete().eq('id', taskId);
  }
}
