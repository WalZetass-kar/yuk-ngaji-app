import 'package:flutter_riverpod/flutter_riverpod.dart';

class MemberDetail {
  final String id;
  final String name;
  final String nim;
  final String? email;
  final String? phone;
  final String prodi;
  final String kelas;
  final String kelompok;
  final String? avatarUrl;
  final int assignedJuz;
  final String status;
  final DateTime? waktuSiap;
  final DateTime? waktuSelesai;
  final String? buktiUrl;
  final String? catatanAdmin;

  const MemberDetail({
    required this.id,
    required this.name,
    required this.nim,
    this.email,
    this.phone,
    required this.prodi,
    required this.kelas,
    required this.kelompok,
    this.avatarUrl,
    required this.assignedJuz,
    required this.status,
    this.waktuSiap,
    this.waktuSelesai,
    this.buktiUrl,
    this.catatanAdmin,
  });
}

class AdminMember {
  final String id;
  final String name;
  final String nim;
  final String? avatarUrl;
  final int assignedJuz;
  final String status;

  const AdminMember({
    required this.id,
    required this.name,
    required this.nim,
    this.avatarUrl,
    required this.assignedJuz,
    required this.status,
  });
}

class AdminState {
  final List<AdminMember> members;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final String statusFilter;

  const AdminState({
    this.members = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.statusFilter = 'Semua',
  });

  AdminState copyWith({
    List<AdminMember>? members,
    bool? isLoading,
    String? error,
    String? searchQuery,
    String? statusFilter,
  }) {
    return AdminState(
      members: members ?? this.members,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  List<AdminMember> get filteredMembers {
    var result = members;
    if (searchQuery.isNotEmpty) {
      result = result
          .where((m) =>
              m.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              m.nim.contains(searchQuery))
          .toList();
    }
    if (statusFilter != 'Semua') {
      result = result.where((m) => m.status == statusFilter).toList();
    }
    return result;
  }
}

class AdminNotifier extends StateNotifier<AdminState> {
  AdminNotifier() : super(const AdminState());

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setStatusFilter(String filter) {
    state = state.copyWith(statusFilter: filter);
  }

  void loadMembers() {
    state = state.copyWith(isLoading: true);
    state = state.copyWith(
      isLoading: false,
      members: [
        const AdminMember(
          id: '1',
          name: 'Ahmad Fauzi',
          nim: '20231001',
          assignedJuz: 1,
          status: 'Siap Mengaji',
        ),
        const AdminMember(
          id: '2',
          name: 'Siti Rahmawati',
          nim: '20231002',
          assignedJuz: 2,
          status: 'Selesai',
        ),
        const AdminMember(
          id: '3',
          name: 'Muhammad Rizki',
          nim: '20231003',
          assignedJuz: 3,
          status: 'Belum Siap',
        ),
        const AdminMember(
          id: '4',
          name: 'Fatimah Azzahra',
          nim: '20231004',
          assignedJuz: 4,
          status: 'Belum Selesai',
        ),
        const AdminMember(
          id: '5',
          name: 'Abdullah Hakim',
          nim: '20231005',
          assignedJuz: 5,
          status: 'Selesai',
        ),
      ],
    );
  }

  void sendReminder(String memberId) {}

  void verifyCompletion(String memberId) {}

  void saveNote(String memberId, String note) {}
}

final adminProvider =
    StateNotifierProvider<AdminNotifier, AdminState>((ref) {
  return AdminNotifier();
});

final memberDetailProvider =
    StateProvider.family<MemberDetail?, String>((ref, memberId) {
  return const MemberDetail(
    id: '1',
    name: 'Ahmad Fauzi',
    nim: '20231001',
    email: 'ahmad@example.com',
    phone: '081234567890',
    prodi: 'Teknik Informatika',
    kelas: 'TI-2A',
    kelompok: 'Kelompok 1',
    assignedJuz: 1,
    status: 'Siap Mengaji',
  );
});

final adminNoteProvider = StateProvider<String>((ref) => '');
