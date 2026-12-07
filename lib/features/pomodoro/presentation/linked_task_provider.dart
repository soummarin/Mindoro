import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';

/// Tracks the currently linked task for the Pomodoro timer.
final linkedTaskProvider = StateProvider<TaskItem?>((ref) => null);
