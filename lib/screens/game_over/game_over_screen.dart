import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class GameOverScreen extends ConsumerWidget {
  const GameOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A0003), AppTheme.background, Color(0xFF0A0010)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [AppTheme.accentRed.withOpacity(0.3), AppTheme.background]),
                      border: Border.all(color: AppTheme.accentRed, width: 2.5),
                      boxShadow: [BoxShadow(color: AppTheme.accentRed.withOpacity(0.4), blurRadius: 40, spreadRadius: 4)],
                    ),
                    child: const Icon(Icons.close_rounded, color: AppTheme.accentRed, size: 64),
                  ).animate().scale(begin: const Offset(0, 0), duration: 500.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 24),
                  const Text('WRONG SUSPECT', style: TextStyle(color: AppTheme.accentRed, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 3))
                    .animate(delay: 300.ms).fadeIn().slideY(begin: 0.3),
                  const SizedBox(height: 12),
                  const Text('The real killer walks free.\nYour reputation as a forensic investigator is ruined.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                    textAlign: TextAlign.center,
                  ).animate(delay: 500.ms).fadeIn(),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.accentRed.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accentRed.withOpacity(0.2)),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, color: AppTheme.accentGold, size: 28),
                        SizedBox(height: 8),
                        Text('TIP: Present more evidence during interrogations.\nLook for the confession trigger.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
                      ],
                    ),
                  ).animate(delay: 700.ms).fadeIn(),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('TRY AGAIN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        ref.read(gameProvider.notifier).restartGame();
                        context.go('/hub');
                      },
                    ),
                  ).animate(delay: 900.ms).fadeIn(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
