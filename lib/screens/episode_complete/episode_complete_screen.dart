import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class EpisodeCompleteScreen extends ConsumerWidget {
  const EpisodeCompleteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caseFile = ref.watch(gameProvider).caseFile;
    final killer = caseFile?.suspects.firstWhere((s) => s.id == caseFile.killerId);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF001A0A), AppTheme.background, Color(0xFF000D1A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Trophy
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [AppTheme.terminalGreen.withOpacity(0.3), AppTheme.background]),
                      border: Border.all(color: AppTheme.terminalGreen, width: 2.5),
                      boxShadow: [BoxShadow(color: AppTheme.terminalGreen.withOpacity(0.4), blurRadius: 40, spreadRadius: 4)],
                    ),
                    child: const Icon(Icons.emoji_events_rounded, color: AppTheme.terminalGreen, size: 64),
                  ).animate().scale(begin: const Offset(0, 0), duration: 600.ms, curve: Curves.elasticOut),
                  const SizedBox(height: 24),
                  const Text('CASE CLOSED', style: TextStyle(color: AppTheme.terminalGreen, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 4))
                    .animate(delay: 400.ms).fadeIn().slideY(begin: 0.3),
                  const SizedBox(height: 8),
                  Text(caseFile?.title ?? 'Episode 1', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w600))
                    .animate(delay: 500.ms).fadeIn(),
                  const SizedBox(height: 24),
                  if (killer != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF001A10), Color(0xFF0F1520)]),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.terminalGreen.withOpacity(0.4)),
                      ),
                      child: Column(
                        children: [
                          const Text('KILLER IDENTIFIED', style: TextStyle(color: AppTheme.textDim, fontSize: 11, letterSpacing: 2)),
                          const SizedBox(height: 10),
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.accentRed, width: 2), color: AppTheme.accentRed.withOpacity(0.1)),
                            child: Center(child: Text(killer.name[0], style: const TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.w900, fontSize: 24))),
                          ),
                          const SizedBox(height: 8),
                          Text(killer.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
                          Text(killer.relation, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                          const SizedBox(height: 12),
                          const Divider(color: AppTheme.border),
                          const SizedBox(height: 12),
                          Text(killer.dialogues['defeated'] ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontStyle: FontStyle.italic, fontSize: 13), textAlign: TextAlign.center),
                        ],
                      ),
                    ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.3),
                  const SizedBox(height: 32),
                  // Stats
                  const Text('YOUR PERFORMANCE', style: TextStyle(color: AppTheme.textDim, fontSize: 11, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatChip(label: 'Clues', value: ref.watch(gameProvider).foundClueIds.length.toString(), color: AppTheme.accent),
                      _StatChip(label: 'Presented', value: ref.watch(gameProvider).presentedEvidence.values.fold(0, (a, b) => a + b.length).toString(), color: AppTheme.accentGold),
                      _StatChip(label: 'Correct', value: '✓', color: AppTheme.terminalGreen),
                    ],
                  ).animate(delay: 900.ms).fadeIn(),
                  const SizedBox(height: 32),
                  if (caseFile?.finalTwist != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.terminal_rounded, color: AppTheme.accent, size: 16),
                              SizedBox(width: 8),
                              Text('DECODED FINAL LOG', style: TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            caseFile!.finalTwist!,
                            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, height: 1.6, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ).animate(delay: 1000.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('NEXT EPISODE', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.terminalGreen,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        ref.read(gameProvider.notifier).restartGame();
                        context.go('/hub');
                      },
                    ),
                  ).animate(delay: 1100.ms).fadeIn().slideY(begin: 0.5),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: AppTheme.textDim, fontSize: 11)),
        ],
      ),
    );
  }
}
