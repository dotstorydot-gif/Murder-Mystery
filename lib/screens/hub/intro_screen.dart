import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  int _charIndex = 0;
  String _displayedText = '';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    ref.read(gameProvider.notifier).loadCase();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startTypewriter();
  }

  void _startTypewriter() async {
    await Future.delayed(const Duration(milliseconds: 800));
    final state = ref.read(gameProvider);
    final text = state.caseFile?.introText ?? '';
    if (text.isEmpty) {
      // Wait for case to load
      await Future.delayed(const Duration(milliseconds: 1000));
      _startTypewriter();
      return;
    }
    for (var i = 0; i < text.length; i++) {
      await Future.delayed(const Duration(milliseconds: 22));
      if (!mounted) return;
      setState(() {
        _charIndex = i + 1;
        _displayedText = text.substring(0, _charIndex);
      });
    }
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF050810), Color(0xFF0A0F1E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Case badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.accentRed.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.accentRed.withOpacity(0.4)),
                      ),
                      child: const Text('CASE FILE #001', style: TextStyle(color: AppTheme.accentRed, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2)),
                    ),
                    const SizedBox(width: 10),
                    if (state.isLoading)
                      const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accent))
                    else
                      const Icon(Icons.check_circle_outline_rounded, color: AppTheme.terminalGreen, size: 18),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  state.caseFile?.title ?? 'Loading...',
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w900, height: 1.1),
                ).animate().fadeIn(duration: 600.ms),
                const SizedBox(height: 4),
                const Text('EPISODE 1', style: TextStyle(color: AppTheme.accent, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w600)).animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 24),
                const Divider(color: AppTheme.border),
                const SizedBox(height: 20),
                // Typewriter content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayedText,
                          style: const TextStyle(
                            color: AppTheme.terminalGreen,
                            fontFamily: 'monospace',
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        if (_charIndex < (state.caseFile?.introText.length ?? 1))
                          const Text('▋', style: TextStyle(color: AppTheme.terminalGreen, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
                // CTA
                if (_ready)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('BEGIN INVESTIGATION', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        ref.read(gameProvider.notifier).startInvestigation();
                        context.go('/hub');
                      },
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
