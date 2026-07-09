import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

class AppSettings {
  final String hariMulai;
  final String hariSelesai;
  final String metodePembagian;
  final String statusUpload;
  final String namaOrganisasi;
  final String alamatOrganisasi;
  final String websiteOrganisasi;
  final String logoUrl;
  final String templateNotifikasi;

  const AppSettings({
    required this.hariMulai,
    required this.hariSelesai,
    required this.metodePembagian,
    required this.statusUpload,
    required this.namaOrganisasi,
    required this.alamatOrganisasi,
    required this.websiteOrganisasi,
    required this.logoUrl,
    required this.templateNotifikasi,
  });
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences prefs;

  SettingsNotifier(this.prefs) : super(AppSettings(
    hariMulai: prefs.getString('hariMulai') ?? 'Senin',
    hariSelesai: prefs.getString('hariSelesai') ?? 'Jumat',
    metodePembagian: prefs.getString('metodePembagian') ?? 'Otomatis',
    statusUpload: prefs.getString('statusUpload') ?? 'Wajib',
    namaOrganisasi: prefs.getString('namaOrganisasi') ?? 'Politeknik LP3I Pekanbaru',
    alamatOrganisasi: prefs.getString('alamatOrganisasi') ?? '',
    websiteOrganisasi: prefs.getString('websiteOrganisasi') ?? '',
    logoUrl: prefs.getString('logoUrl') ?? '',
    templateNotifikasi: prefs.getString('templateNotifikasi') ?? 'Assalamualaikum, jadwal ngaji minggu ini sudah tersedia.',
  ));

  Future<void> saveSettings(AppSettings newSettings) async {
    await prefs.setString('hariMulai', newSettings.hariMulai);
    await prefs.setString('hariSelesai', newSettings.hariSelesai);
    await prefs.setString('metodePembagian', newSettings.metodePembagian);
    await prefs.setString('statusUpload', newSettings.statusUpload);
    await prefs.setString('namaOrganisasi', newSettings.namaOrganisasi);
    await prefs.setString('alamatOrganisasi', newSettings.alamatOrganisasi);
    await prefs.setString('websiteOrganisasi', newSettings.websiteOrganisasi);
    await prefs.setString('logoUrl', newSettings.logoUrl);
    await prefs.setString('templateNotifikasi', newSettings.templateNotifikasi);
    state = newSettings;
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
