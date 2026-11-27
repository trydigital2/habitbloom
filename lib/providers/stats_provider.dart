import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/statistics.dart';
import '../data/services/stats_calculator.dart';
import 'habits_provider.dart';
import 'logs_provider.dart';

final statsProvider = Provider<StatisticsSummary>((ref) {
  final habits = ref.watch(habitsProvider).valueOrNull ?? const [];
  final logs = ref.watch(logsProvider).valueOrNull ?? const [];
  return StatsCalculator.calculate(habits: habits, logs: logs);
});
