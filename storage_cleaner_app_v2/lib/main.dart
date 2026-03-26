import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/ad_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Wrap each service init in try/catch so one failure never crashes the whole app
  try {
    await NotificationService().initialize();
    await NotificationService().scheduleWeeklyCleanReminder();
  } catch (e) {
    debugPrint('Notification init error: $e');
  }

  try {
    await AdService().initialize();
    await AdService().loadRewardedAd();
  } catch (e) {
    debugPrint('Ad init error: $e');
  }

  runApp(
    const ProviderScope(
      child: StorageCleanerApp(),
    ),
  );
}

class StorageCleanerApp extends ConsumerWidget {
  const StorageCleanerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Storage Cleaner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}
