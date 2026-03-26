import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../services/ad_service.dart';
import 'result_screen.dart';

class ScanScreen extends ConsumerStatefulWidget {
  final String? focus;
  const ScanScreen({super.key, this.focus});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen>
    with TickerProviderStateMixin {
  late final AnimationController _rotateController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  final List<String> _scanTexts = [
    'Scanning WhatsApp images...',
    'Scanning WhatsApp videos...',
    'Finding duplicate files...',
    'Detecting large files...',
    'Analyzing storage patterns...',
    'Almost done...',
  ];

  int _textIndex = 0;
  // FIX: use a flag instead of a bare while(mounted) loop so the timer
  // stops deterministically when the widget disposes.
  bool _cycling = true;

  @override
  void initState() {
    super.initState();

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startScan();
    _cycleText();
  }

  Future<void> _cycleText() async {
    while (_cycling) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!_cycling || !mounted) break;
      setState(() => _textIndex = (_textIndex + 1) % _scanTexts.length);
    }
  }

  Future<void> _startScan() async {
    await ref.read(scanProvider.notifier).startScan();
    if (!mounted) return;

    // Show interstitial – swallows its own errors internally
    await AdService().showInterstitialAd();
    if (!mounted) return;

    final state = ref.read(scanProvider);
    if (state.status == ScanStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scan failed: ${state.error ?? 'Unknown error'}'),
          backgroundColor: AppColors.danger,
        ),
      );
      Navigator.of(context).pop();
      return;
    }

    if (state.result != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ResultScreen(result: state.result!)),
      );
    }
  }

  @override
  void dispose() {
    _cycling = false; // stops the text-cycle loop
    _rotateController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanning Device'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            ref.read(scanProvider.notifier).reset();
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (_, child) =>
                    Transform.scale(scale: _pulseAnimation.value, child: child),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: AnimatedBuilder(
                        animation: _rotateController,
                        builder: (_, child) => Transform.rotate(
                          angle: _rotateController.value * 6.28,
                          child: child,
                        ),
                        child: CircularProgressIndicator(
                          value: scanState.progress > 0
                              ? scanState.progress
                              : null,
                          color: AppColors.primary,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.1),
                          strokeWidth: 6,
                        ),
                      ),
                    ),
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.radar_rounded,
                        size: 80,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  _scanTexts[_textIndex],
                  key: ValueKey(_textIndex),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${(scanState.progress * 100).toInt()}% complete',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 30),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: scanState.progress,
                  backgroundColor: isDark
                      ? AppColors.darkCard
                      : AppColors.primary.withValues(alpha: 0.1),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_rounded,
                        color: AppColors.primary, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Scanning safely… Only you can approve what gets deleted.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
