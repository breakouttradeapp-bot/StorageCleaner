import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/file_item.dart';
import '../services/scanner_service.dart';

// ── Theme ──────────────────────────────────────────────────────────────────

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDark');
    if (isDark == null) {
      state = ThemeMode.system;
    } else {
      state = isDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  Future<void> toggle() async {
    // FIX: when in system mode, toggle to dark so the button always has a
    // meaningful effect instead of cycling system → light (looks like nothing happened).
    final newMode = (state == ThemeMode.dark) ? ThemeMode.light : ThemeMode.dark;
    state = newMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', newMode == ThemeMode.dark);
  }
}

// ── Onboarding ─────────────────────────────────────────────────────────────

final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingNotifier, AsyncValue<bool>>((ref) {
  return OnboardingNotifier();
});

/// Now exposes AsyncValue<bool> so the SplashScreen can wait for the real
/// persisted value before deciding which screen to show.
class OnboardingNotifier extends StateNotifier<AsyncValue<bool>> {
  OnboardingNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AsyncValue.data(prefs.getBool('onboarding_complete') ?? false);
  }

  Future<void> complete() async {
    state = const AsyncValue.data(true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
  }
}

// ── Scan ───────────────────────────────────────────────────────────────────

enum ScanStatus { idle, scanning, done, error }

class ScanState {
  final ScanStatus status;
  final String statusText;
  final double progress;
  final ScanResult? result;
  final String? error;

  const ScanState({
    this.status = ScanStatus.idle,
    this.statusText = '',
    this.progress = 0,
    this.result,
    this.error,
  });

  ScanState copyWith({
    ScanStatus? status,
    String? statusText,
    double? progress,
    ScanResult? result,
    String? error,
  }) {
    return ScanState(
      status: status ?? this.status,
      statusText: statusText ?? this.statusText,
      progress: progress ?? this.progress,
      result: result ?? this.result,
      error: error ?? this.error,
    );
  }
}

final scanProvider =
    StateNotifierProvider<ScanNotifier, ScanState>((ref) => ScanNotifier());

class ScanNotifier extends StateNotifier<ScanState> {
  ScanNotifier() : super(const ScanState());

  final _scanner = ScannerService();

  Future<void> startScan() async {
    state = const ScanState(
      status: ScanStatus.scanning,
      statusText: 'Initializing...',
      progress: 0,
    );

    try {
      final result = await _scanner.scanDevice(
        onProgress: (text, progress) {
          if (mounted) {
            state = state.copyWith(statusText: text, progress: progress);
          }
        },
      );
      if (mounted) {
        state = state.copyWith(
          status: ScanStatus.done,
          result: result,
          progress: 1.0,
        );
      }
    } catch (e) {
      if (mounted) {
        state = state.copyWith(status: ScanStatus.error, error: e.toString());
      }
    }
  }

  void reset() => state = const ScanState();
}

// ── Storage info ───────────────────────────────────────────────────────────

final storageInfoProvider = FutureProvider<StorageInfo>((ref) async {
  return ScannerService().getStorageInfo();
});

// ── Selected files ─────────────────────────────────────────────────────────

final selectedFilesProvider =
    StateNotifierProvider<SelectedFilesNotifier, List<FileItem>>(
        (ref) => SelectedFilesNotifier());

class SelectedFilesNotifier extends StateNotifier<List<FileItem>> {
  SelectedFilesNotifier() : super([]);

  void toggleFile(FileItem file) {
    if (state.any((f) => f.path == file.path)) {
      state = state.where((f) => f.path != file.path).toList();
    } else {
      state = [...state, file];
    }
  }

  void selectAll(List<FileItem> files) => state = List.from(files);
  void clear() => state = [];

  int get totalSize => state.fold(0, (sum, f) => sum + f.size);
}

// ── Social proof ───────────────────────────────────────────────────────────

final usersCleanedTodayProvider = Provider<int>((ref) {
  final base = 24000;
  final extra = DateTime.now().hour * 300;
  return base + extra;
});
