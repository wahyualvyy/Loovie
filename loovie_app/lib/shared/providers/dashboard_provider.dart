import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/repositories/dashboard_repository.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DashboardRepository(apiClient);
});

final dashboardSummaryProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getSummary(fromDate: DateTime.now().subtract(Duration(days: 30)));
});

final weeklyComparisonProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getWeeklyComparison();
});

final categoryBreakdownProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  return repo.getCategoryBreakdown(fromDate: startOfMonth, toDate: now);
});

final monthlyTrendProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.getMonthlyTrend(months: 6);
});

