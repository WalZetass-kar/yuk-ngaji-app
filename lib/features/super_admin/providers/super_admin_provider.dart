import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class Period {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String status;

  const Period({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  Period copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
  }) {
    return Period(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
    );
  }
}

class SuperAdminMember {
  final String id;
  final String name;
  final String nim;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String prodi;
  final String kelas;
  final String kelompok;
  final String status;
  final String? tipeAnggota;
  final int? assignedJuz;

  SuperAdminMember({
    required this.id,
    required this.name,
    required this.nim,
    this.email,
    this.phone,
    this.avatarUrl,
    required this.prodi,
    required this.kelas,
    required this.kelompok,
    required this.status,
    this.tipeAnggota,
    this.assignedJuz,
  });

  factory SuperAdminMember.fromJson(Map<String, dynamic> json) {
    return SuperAdminMember(
      id: json['id'] ?? '',
      name: json['full_name'] ?? '',
      nim: json['nim'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone_number'] ?? '',
      prodi: json['prodi'] ?? '',
      kelas: json['kelas'] ?? '',
      kelompok: json['kelompok'] ?? '',
      status: json['status'] ?? 'Aktif',
      tipeAnggota: json['tipe_anggota'],
      assignedJuz: json['assigned_juz'],
    );
  }

  SuperAdminMember copyWith({
    String? id,
    String? name,
    String? nim,
    String? email,
    String? phone,
    String? avatarUrl,
    String? prodi,
    String? kelas,
    String? kelompok,
    String? status,
    String? tipeAnggota,
    int? assignedJuz,
  }) {
    return SuperAdminMember(
      id: id ?? this.id,
      name: name ?? this.name,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      prodi: prodi ?? this.prodi,
      kelas: kelas ?? this.kelas,
      kelompok: kelompok ?? this.kelompok,
      status: status ?? this.status,
      tipeAnggota: tipeAnggota ?? this.tipeAnggota,
      assignedJuz: assignedJuz ?? this.assignedJuz,
    );
  }
}

class JuzAssignment {
  final String memberId;
  final String memberName;
  final int juzNumber;
  final String status;
  final String? juzEditStatus;

  const JuzAssignment({
    required this.memberId,
    required this.memberName,
    required this.juzNumber,
    required this.status,
    this.juzEditStatus,
  });
}

class SuperAdminState {
  final List<Period> periods;
  final List<SuperAdminMember> members;
  final List<JuzAssignment> juzAssignments;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String groupFilter;
  final String statusFilter;
  final int selectedWeek;

  const SuperAdminState({
    this.periods = const [],
    this.members = const [],
    this.juzAssignments = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.groupFilter = 'Semua',
    this.statusFilter = 'Semua',
    this.selectedWeek = 1,
  });

  SuperAdminState copyWith({
    List<Period>? periods,
    List<SuperAdminMember>? members,
    List<JuzAssignment>? juzAssignments,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? groupFilter,
    String? statusFilter,
    int? selectedWeek,
  }) {
    return SuperAdminState(
      periods: periods ?? this.periods,
      members: members ?? this.members,
      juzAssignments: juzAssignments ?? this.juzAssignments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      groupFilter: groupFilter ?? this.groupFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      selectedWeek: selectedWeek ?? this.selectedWeek,
    );
  }

  List<SuperAdminMember> get filteredMembers {
    var result = members;
    if (searchQuery.isNotEmpty) {
      result = result
          .where((m) =>
              m.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              m.nim.contains(searchQuery) ||
              m.kelompok.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    if (groupFilter != 'Semua') {
      result = result.where((m) => m.kelompok == groupFilter).toList();
    }
    if (statusFilter != 'Semua') {
      result = result.where((m) => m.status == statusFilter).toList();
    }
    return result;
  }
}

class SuperAdminNotifier extends StateNotifier<SuperAdminState> {
  SuperAdminNotifier() : super(const SuperAdminState());

  Future<void> loadPeriods() async {
    state = state.copyWith(isLoading: true);
    try {
      final client = Supabase.instance.client;
      final response = await client.from('periods').select().order('start_date', ascending: false);
      final loadedPeriods = (response as List).map((json) {
        return Period(
          id: json['id'] as String,
          name: json['name'] as String,
          startDate: DateTime.parse(json['start_date'] as String),
          endDate: DateTime.parse(json['end_date'] as String),
          status: json['status'] as String,
        );
      }).toList();
      state = state.copyWith(periods: loadedPeriods, isLoading: false);
    } catch (e) {
      _logger.e('Error loading periods: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMembers() async {
    state = state.copyWith(isLoading: true);
    try {
      final client = Supabase.instance.client;
      final response = await client
          .from('users')
          .select()
          .eq('role', 'user')
          .order('full_name');

      final loadedMembers = (response as List).map((json) {
        return SuperAdminMember(
          id: json['id'] as String,
          name: json['full_name'] as String? ?? 'Tanpa Nama',
          nim: json['nim'] as String? ?? '-',
          prodi: json['prodi'] as String? ?? '-',
          kelas: json['kelas'] as String? ?? '-',
          kelompok: json['kelompok'] as String? ?? '-',
          status: json['status'] as String? ?? 'Aktif',
          email: json['email'] as String?,
          phone: json['phone_number'] as String?,
        );
      }).toList();

      state = state.copyWith(members: loadedMembers, isLoading: false, error: null);
    } catch (e) {
      _logger.e('Error fetching members: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadJuzAssignments() async {
    state = state.copyWith(isLoading: true);
    try {
      final client = Supabase.instance.client;
      final response = await client.from('juz_assignments').select().eq('week_number', state.selectedWeek);
      final dbAssignments = response as List;
      final loadedAssignments = state.members.map((member) {
        final dbRecord = dbAssignments.cast<Map<String, dynamic>?>().firstWhere(
            (json) => (json?['user_id'] ?? json?['member_id']) == member.id,
            orElse: () => null);

        if (dbRecord != null) {
          return JuzAssignment(
            memberId: member.id,
            memberName: member.name,
            juzNumber: dbRecord['juz_number'] as int? ?? 1,
            status: dbRecord['status'] as String? ?? 'Belum Mulai',
          );
        } else {
          return JuzAssignment(
            memberId: member.id,
            memberName: member.name,
            juzNumber: 1, // Default visual value
            status: 'Belum Mulai',
          );
        }
      }).toList();
      state = state.copyWith(juzAssignments: loadedAssignments, isLoading: false);
    } catch (e) {
      _logger.e('Error loading juz assignments: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setGroupFilter(String filter) {
    state = state.copyWith(groupFilter: filter);
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
  }

  void setSelectedWeek(int week) {
    state = state.copyWith(selectedWeek: week);
  }

  Future<void> addPeriod(Period period) async {
    try {
      final client = Supabase.instance.client;
      await client.from('periods').insert({
        'id': period.id,
        'name': period.name,
        'start_date': period.startDate.toIso8601String(),
        'end_date': period.endDate.toIso8601String(),
        'status': period.status,
      });
      loadPeriods();
    } catch (e) {
      _logger.e('Error adding period: $e');
      rethrow;
    }
  }

  Future<void> updatePeriod(String id, Period updated) async {
    try {
      final client = Supabase.instance.client;
      await client.from('periods').update({
        'name': updated.name,
        'start_date': updated.startDate.toIso8601String(),
        'end_date': updated.endDate.toIso8601String(),
        'status': updated.status,
      }).eq('id', id);
      loadPeriods();
    } catch (e) {
      _logger.e('Error updating period: $e');
      rethrow;
    }
  }

  Future<void> deletePeriod(String id) async {
    try {
      final client = Supabase.instance.client;
      await client.from('periods').delete().eq('id', id);
      loadPeriods();
    } catch (e) {
      _logger.e('Error deleting period: $e');
      rethrow;
    }
  }

  Future<void> addMember(SuperAdminMember member) async {
    try {
      final client = Supabase.instance.client;
      await client.from('users').insert({
        'id': member.id, // Ensure uuid is generated in UI if using uuid, or let db auto-generate if possible. We assume UI passes uuid
        'full_name': member.name,
        'nim': member.nim,
        'email': member.email,
        'phone_number': member.phone,
        'prodi': member.prodi,
        'kelas': member.kelas,
        'kelompok': member.kelompok,
        'status': member.status,
        'tipe_anggota': member.tipeAnggota ?? 'Mahasiswa',
        'role': 'user'
      });
      await loadMembers(); // reload after add
    } catch (e) {
      _logger.e('Error adding member: $e');
      throw Exception('Gagal menambah anggota: $e');
    }
  }

  Future<void> addAdmin(SuperAdminMember admin) async {
    try {
      final client = Supabase.instance.client;
      await client.from('users').insert({
        'id': admin.id,
        'full_name': admin.name,
        'nim': admin.nim,
        'email': admin.email,
        'phone_number': admin.phone,
        'prodi': admin.prodi,
        'kelas': admin.kelas,
        'kelompok': admin.kelompok,
        'status': admin.status,
        'role': 'super_admin'
      });
    } catch (e) {
      _logger.e('Error adding admin: $e');
      throw Exception('Gagal menambah admin: $e');
    }
  }

  Future<void> updateMember(String id, SuperAdminMember updated) async {
    try {
      final client = Supabase.instance.client;
      await client.from('users').update({
        'full_name': updated.name,
        'nim': updated.nim,
        'email': updated.email,
        'phone_number': updated.phone,
        'prodi': updated.prodi,
        'kelas': updated.kelas,
        'kelompok': updated.kelompok,
        'status': updated.status,
        'tipe_anggota': updated.tipeAnggota ?? 'Mahasiswa',
      }).eq('id', id);
      await loadMembers(); // reload after update
    } catch (e) {
      _logger.e('Error updating member: $e');
      throw Exception('Gagal memperbarui anggota: $e');
    }
  }

  Future<void> deleteMember(String id) async {
    try {
      final client = Supabase.instance.client;
      await client.from('users').delete().eq('id', id);
      loadMembers(); // reload after delete
    } catch (e) {
      _logger.e('Error deleting member: $e');
    }
  }

  Future<void> updateJuzAssignment(String memberId, int newJuz) async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').delete()
          .eq('user_id', memberId)
          .eq('week_number', state.selectedWeek);
      await client.from('juz_assignments').insert({
          'user_id': memberId,
          'juz_number': newJuz,
          'week_number': state.selectedWeek,
          'status': 'Belum Mulai',
      });
      loadJuzAssignments();
    } catch (e) {
      _logger.e('Error updating juz: $e');
      rethrow;
    }
  }

  Future<void> autoAssignJuz() async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').delete().eq('week_number', state.selectedWeek);
      
      final inserts = <Map<String, dynamic>>[];
      for (var i = 0; i < state.members.length; i++) {
        inserts.add({
          'user_id': state.members[i].id,
          'juz_number': (i % 30) + 1,
          'week_number': state.selectedWeek,
          'status': 'Belum Mulai',
        });
      }
      if (inserts.isNotEmpty) {
        await client.from('juz_assignments').insert(inserts);
      }
      loadJuzAssignments();
    } catch (e) {
      _logger.e('Error auto assign: $e');
    }
  }

  Future<void> randomAssignJuz() async {
    try {
      final client = Supabase.instance.client;
      await client.from('juz_assignments').delete().eq('week_number', state.selectedWeek);
      
      final juzList = List.generate(30, (i) => i + 1)..shuffle();
      final inserts = <Map<String, dynamic>>[];
      for (var i = 0; i < state.members.length; i++) {
        inserts.add({
          'user_id': state.members[i].id,
          'juz_number': juzList[i % 30],
          'week_number': state.selectedWeek,
          'status': 'Belum Mulai',
        });
      }
      if (inserts.isNotEmpty) {
        await client.from('juz_assignments').insert(inserts);
      }
      loadJuzAssignments();
    } catch (e) {
      _logger.e('Error random assign: $e');
    }
  }
}

final superAdminProvider =
    StateNotifierProvider<SuperAdminNotifier, SuperAdminState>((ref) {
  return SuperAdminNotifier();
});

class Announcement {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final String status;
  final String? author;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.status,
    this.author,
  });
}

class AnnouncementState {
  final List<Announcement> announcements;
  final bool isLoading;
  final String? error;

  const AnnouncementState({
    this.announcements = const [],
    this.isLoading = false,
    this.error,
  });

  AnnouncementState copyWith({
    List<Announcement>? announcements,
    bool? isLoading,
    String? error,
  }) {
    return AnnouncementState(
      announcements: announcements ?? this.announcements,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AnnouncementNotifier extends StateNotifier<AnnouncementState> {
  AnnouncementNotifier() : super(const AnnouncementState());

  Future<void> loadAnnouncements() async {
    state = state.copyWith(isLoading: true);
    try {
      final client = Supabase.instance.client;
      final response = await client.from('announcements').select().order('created_at', ascending: false);
      final loadedAnnouncements = (response as List).map((json) {
        return Announcement(
          id: json['id'] as String,
          title: json['title'] as String,
          content: json['content'] as String,
          createdAt: DateTime.parse(json['created_at'] as String),
          status: json['status'] as String? ?? 'Draft',
          author: json['author'] as String? ?? 'Admin',
        );
      }).toList();
      state = state.copyWith(announcements: loadedAnnouncements, isLoading: false);
    } catch (e) {
      _logger.e('Error loading announcements: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> addAnnouncement(Announcement announcement) async {
    try {
      final client = Supabase.instance.client;
      await client.from('announcements').insert({
        'id': announcement.id,
        'title': announcement.title,
        'content': announcement.content,
        'created_at': announcement.createdAt.toIso8601String(),
        'status': announcement.status,
        'author': announcement.author,
      });
      loadAnnouncements();
    } catch (e) {
      _logger.e('Error adding announcement: $e');
    }
  }

  Future<void> updateAnnouncement(String id, Announcement updated) async {
    try {
      final client = Supabase.instance.client;
      await client.from('announcements').update({
        'title': updated.title,
        'content': updated.content,
        'status': updated.status,
        'author': updated.author,
      }).eq('id', id);
      loadAnnouncements();
    } catch (e) {
      _logger.e('Error updating announcement: $e');
    }
  }

  Future<void> deleteAnnouncement(String id) async {
    try {
      final client = Supabase.instance.client;
      await client.from('announcements').delete().eq('id', id);
      loadAnnouncements();
    } catch (e) {
      _logger.e('Error deleting announcement: $e');
    }
  }
}

final announcementProvider =
    StateNotifierProvider<AnnouncementNotifier, AnnouncementState>((ref) {
  return AnnouncementNotifier();
});
