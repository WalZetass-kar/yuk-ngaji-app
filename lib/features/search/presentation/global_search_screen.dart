import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';
import 'package:yuk_ngaji/core/services/supabase_service.dart';

// Provider for global search
final globalSearchProvider = FutureProvider.family<Map<String, List<dynamic>>, String>((ref, query) async {
  if (query.isEmpty) return {'members': [], 'admins': [], 'periods': []};

  final supabase = ref.watch(supabaseServiceProvider);
  
  // Fetch users matching query
  final users = await supabase.getUsers(search: query);
  
  // Fetch periods and filter locally
  final allPeriods = await supabase.getPeriods();
  final matchedPeriods = allPeriods.where((p) {
    final name = (p['name'] as String?)?.toLowerCase() ?? '';
    return name.contains(query.toLowerCase());
  }).toList();

  final members = users.where((u) => u['role'] == 'member').toList();
  final admins = users.where((u) => u['role'] == 'admin' || u['role'] == 'super_admin').toList();

  return {
    'members': members,
    'admins': admins,
    'periods': matchedPeriods,
  };
});

class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian Global'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Cari Anggota, Admin, Periode...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          Expanded(
            child: _searchQuery.isEmpty
                ? _buildEmptyState()
                : _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 80, color: AppColors.textHint),
          SizedBox(height: 16),
          Text(
            'Ketik untuk mencari',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final searchAsync = ref.watch(globalSearchProvider(_searchQuery));

    return searchAsync.when(
      data: (results) {
        final members = results['members'] as List<dynamic>;
        final admins = results['admins'] as List<dynamic>;
        final periods = results['periods'] as List<dynamic>;

        if (members.isEmpty && admins.isEmpty && periods.isEmpty) {
          return const Center(
            child: Text(
              'Tidak ada hasil ditemukan',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            if (members.isNotEmpty) ...[
              _buildSectionTitle('Anggota'),
              ...members.map((m) => _buildUserTile(m)),
              const SizedBox(height: 16),
            ],
            if (admins.isNotEmpty) ...[
              _buildSectionTitle('Admin'),
              ...admins.map((a) => _buildUserTile(a)),
              const SizedBox(height: 16),
            ],
            if (periods.isNotEmpty) ...[
              _buildSectionTitle('Periode'),
              ...periods.map((p) => _buildPeriodTile(p)),
            ],
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (error, _) => Center(
        child: Text(
          'Terjadi kesalahan: $error',
          style: const TextStyle(color: AppColors.danger),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildUserTile(dynamic user) {
    final fullName = user['full_name'] ?? 'Tanpa Nama';
    final nim = user['nim'] ?? '-';
    final role = user['role'] ?? 'member';

    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(
            fullName.toString().substring(0, 1).toUpperCase(),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(role == 'member' ? 'NIM: $nim' : 'Admin'),
        onTap: () {
          // Navigate to profile or details
        },
      ),
    );
  }

  Widget _buildPeriodTile(dynamic period) {
    final name = period['name'] ?? 'Periode';
    final status = period['status'] ?? '';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.secondary,
          child: Icon(Icons.date_range, color: Colors.white),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Status: $status'),
        onTap: () {
          // Navigate to period details
        },
      ),
    );
  }
}
