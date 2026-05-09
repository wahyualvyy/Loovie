import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/models/work_log.dart';
import 'package:loovie_app/core/repositories/work_log_repository.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final workLogRepositoryProvider = Provider<WorkLogRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return WorkLogRepository(apiClient);
});

final workLogsProvider =
    FutureProvider.family<List<WorkLog>, WorkLogFilter>((ref, filter) async {
  final repo = ref.watch(workLogRepositoryProvider);
  return repo.getWorkLogs(fromDate: filter.fromDate, toDate: filter.toDate);
});

final weeklySummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(workLogRepositoryProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  return repo.getWeeklySummary(weekStart: weekStart);
});

final workLogStateProvider =
    StateNotifierProvider<WorkLogNotifier, WorkLogState>((ref) {
  final repo = ref.watch(workLogRepositoryProvider);
  return WorkLogNotifier(repo);
});

class WorkLogFilter {
  final DateTime? fromDate;
  final DateTime? toDate;

  WorkLogFilter({
    this.fromDate,
    this.toDate,
  });
}

class WorkLogState {
  final bool isLoading;
  final String? error;
  final WorkLog? activeLog; // untuk tracking timer

  WorkLogState({
    this.isLoading = false,
    this.error,
    this.activeLog,
  });

  WorkLogState copyWith({
    bool? isLoading,
    String? error,
    WorkLog? activeLog,
  }) {
    return WorkLogState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      activeLog: activeLog ?? this.activeLog,
    );
  }
}

class WorkLogNotifier extends StateNotifier<WorkLogState> {
  final WorkLogRepository _repo;

  WorkLogNotifier(this._repo) : super(WorkLogState());

  Future<void> startWorkLog({
    required String description,
    String? projectTag,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final log = await _repo.createWorkLog(
        description: description,
        startTime: DateTime.now(),
        projectTag: projectTag,
      );
      state = state.copyWith(isLoading: false, activeLog: log);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> stopWorkLog(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final activeLog = state.activeLog;
      if (activeLog != null) {
        await _repo.updateWorkLog(
          id,
          description: activeLog.description,
          startTime: activeLog.startTime,
          endTime: DateTime.now(),
          projectTag: activeLog.projectTag,
        );
      }
      state = state.copyWith(isLoading: false, activeLog: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> createWorkLog({
    required String description,
    required DateTime startTime,
    required DateTime endTime,
    String? projectTag,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.createWorkLog(
        description: description,
        startTime: startTime,
        endTime: endTime,
        projectTag: projectTag,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteWorkLog(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.deleteWorkLog(id);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

