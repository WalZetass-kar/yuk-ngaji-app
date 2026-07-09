import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerificationItem {
  final String id;
  final String memberName;
  final String juz;
  final String proofImageUrl;
  final DateTime submittedAt;

  VerificationItem({
    required this.id,
    required this.memberName,
    required this.juz,
    required this.proofImageUrl,
    required this.submittedAt,
  });
}

class VerificationNotifier extends StateNotifier<AsyncValue<List<VerificationItem>>> {
  VerificationNotifier() : super(const AsyncValue.loading()) {
    fetchQueue();
  }

  Future<void> fetchQueue() async {
    state = const AsyncValue.loading();
    try {
      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data
      final data = [
        VerificationItem(
          id: '1',
          memberName: 'Ahmad Syafii',
          juz: 'Juz 30',
          proofImageUrl: 'https://images.unsplash.com/photo-1606558230557-4b77ed2bf0cb?q=80&w=200&auto=format&fit=crop', // Al-Quran image mock
          submittedAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        VerificationItem(
          id: '2',
          memberName: 'Budi Santoso',
          juz: 'Juz 1',
          proofImageUrl: 'https://images.unsplash.com/photo-1596482181463-54848386dece?q=80&w=200&auto=format&fit=crop', // Islamic pattern mock
          submittedAt: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ];
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> approve(String id) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));
    if (state.hasValue) {
      state = AsyncValue.data(
        state.value!.where((item) => item.id != id).toList(),
      );
    }
  }

  Future<void> reject(String id, String reason) async {
    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 500));
    if (state.hasValue) {
      state = AsyncValue.data(
        state.value!.where((item) => item.id != id).toList(),
      );
    }
  }
}

final verificationQueueProvider = StateNotifierProvider<VerificationNotifier, AsyncValue<List<VerificationItem>>>((ref) {
  return VerificationNotifier();
});
