import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';

final tasksStreamProvider =
    StreamProvider.autoDispose.family<List<TaskItem>, String>((ref, userId) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchTasks(userId);
});
