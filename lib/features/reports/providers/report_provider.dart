import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class ReportSummary {
  final int selesai;
  final int siapMengaji;
  final int belumSelesai;
  final int belumSiap;

  const ReportSummary({
    required this.selesai,
    required this.siapMengaji,
    required this.belumSelesai,
    required this.belumSiap,
  });

  int get total => selesai + siapMengaji + belumSelesai + belumSiap;

  double get selesaiPersen => total > 0 ? (selesai / total) * 100 : 0;
  double get siapMengajiPersen =>
      total > 0 ? (siapMengaji / total) * 100 : 0;
  double get belumSelesaiPersen =>
      total > 0 ? (belumSelesai / total) * 100 : 0;
  double get belumSiapPersen => total > 0 ? (belumSiap / total) * 100 : 0;
}

class WeeklyCompletion {
  final String label;
  final int completed;
  final int total;

  const WeeklyCompletion({
    required this.label,
    required this.completed,
    required this.total,
  });

  double get percentage => total > 0 ? (completed / total) * 100 : 0;
}

class ReportState {
  final ReportSummary summary;
  final List<WeeklyCompletion> weeklyData;
  final int selectedWeek;
  final bool isLoading;
  final String? error;

  const ReportState({
    this.summary = const ReportSummary(
      selesai: 0,
      siapMengaji: 0,
      belumSelesai: 0,
      belumSiap: 0,
    ),
    this.weeklyData = const [],
    this.selectedWeek = 1,
    this.isLoading = false,
    this.error,
  });

  ReportState copyWith({
    ReportSummary? summary,
    List<WeeklyCompletion>? weeklyData,
    int? selectedWeek,
    bool? isLoading,
    String? error,
  }) {
    return ReportState(
      summary: summary ?? this.summary,
      weeklyData: weeklyData ?? this.weeklyData,
      selectedWeek: selectedWeek ?? this.selectedWeek,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ReportNotifier extends StateNotifier<ReportState> {
  ReportNotifier() : super(const ReportState());

  Future<void> loadReportData() async {
    state = state.copyWith(isLoading: true);
    try {
      final client = Supabase.instance.client;
      final response = await client.from('juz_assignments').select();
      final assignments = response as List;

      int selesai = 0;
      int siapMengaji = 0;
      int belumSelesai = 0;
      int belumSiap = 0;

      final weekData = assignments.where((a) => (a['week_number'] as int? ?? 1) == state.selectedWeek);
      for (var a in weekData) {
        final st = (a['status'] as String?)?.toLowerCase() ?? '';
        if (st == 'selesai') {
          selesai++;
        } else if (st.contains('siap') && st.contains('mengaji')) {
          siapMengaji++;
        } else if (st == 'belum selesai' || st.contains('proses') || st == 'berlangsung') {
          belumSelesai++;
        } else {
          belumSiap++;
        }
      }

      final Map<int, int> completedPerWeek = {};
      final Map<int, int> totalPerWeek = {};

      for (var a in assignments) {
        final w = a['week_number'] as int? ?? 1;
        totalPerWeek[w] = (totalPerWeek[w] ?? 0) + 1;
        final st = (a['status'] as String?)?.toLowerCase() ?? '';
        if (st == 'selesai') {
          completedPerWeek[w] = (completedPerWeek[w] ?? 0) + 1;
        }
      }

      final weeklyList = totalPerWeek.keys.toList()..sort();
      final weeklyCompletion = weeklyList.map((w) {
        return WeeklyCompletion(
          label: 'Mg $w',
          completed: completedPerWeek[w] ?? 0,
          total: totalPerWeek[w] ?? 0,
        );
      }).toList();

      state = state.copyWith(
        isLoading: false,
        summary: ReportSummary(
          selesai: selesai,
          siapMengaji: siapMengaji,
          belumSelesai: belumSelesai,
          belumSiap: belumSiap,
        ),
        weeklyData: weeklyCompletion.isEmpty
            ? [const WeeklyCompletion(label: 'Mg 1', completed: 0, total: 0)]
            : weeklyCompletion,
      );
    } catch (e) {
      _logger.e('Error loading reports: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSelectedWeek(int week) {
    state = state.copyWith(selectedWeek: week);
    loadReportData();
  }
}

final reportProvider =
    StateNotifierProvider<ReportNotifier, ReportState>((ref) {
  return ReportNotifier();
});
