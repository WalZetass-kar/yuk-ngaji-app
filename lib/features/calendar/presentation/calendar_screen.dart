import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/models/models.dart';
import 'package:yuk_ngaji/features/tasks/providers/task_provider.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List<WeekAssignment> _getEventsForDay(DateTime day, List<WeekAssignment> assignments) {
    return assignments.where((assignment) {
      if (assignment.startDate == null) return false;
      return isSameDay(assignment.startDate, day) || 
             isSameDay(assignment.endDate, day) || 
             (day.isAfter(assignment.startDate!) && day.isBefore(assignment.endDate!));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(tasksListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Kalender Setoran',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: assignmentsAsync.when(
        data: (assignments) {
          final eventsForSelectedDay = _getEventsForDay(_selectedDay ?? _focusedDay, assignments);

          return Column(
            children: [
              TableCalendar<WeekAssignment>(
                firstDay: DateTime.utc(2020, 10, 16),
                lastDay: DateTime.utc(2030, 3, 14),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: (day) => _getEventsForDay(day, assignments),
                calendarStyle: CalendarStyle(
                  markerDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  defaultTextStyle: const TextStyle(fontFamily: 'Poppins'),
                  weekendTextStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.red),
                  selectedTextStyle: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              Expanded(
                child: eventsForSelectedDay.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada jadwal setoran',
                          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        itemCount: eventsForSelectedDay.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final event = eventsForSelectedDay[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: const Icon(Icons.menu_book, color: AppColors.primary),
                              title: Text(
                                'Juz ${event.juzNumber}',
                                style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'Tenggat: ${event.endDate != null ? DateFormat('dd MMM yyyy').format(event.endDate!) : '-'}',
                                style: const TextStyle(fontFamily: 'Poppins'),
                              ),
                              trailing: _buildStatusBadge(event.status),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (_, __) => const Center(
          child: Text(
            'Gagal memuat kalender',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status) {
      case 'selesai':
        color = Colors.green;
        text = 'Selesai';
        break;
      case 'siap_setor':
        color = Colors.orange;
        text = 'Siap Setor';
        break;
      default:
        color = Colors.grey;
        text = 'Belum';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
