import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../models/case_file.dart';

class AccusationScreen extends ConsumerStatefulWidget {
  const AccusationScreen({super.key});

  @override
  ConsumerState<AccusationScreen> createState() => _AccusationScreenState();
}

class _AccusationScreenState extends ConsumerState<AccusationScreen> {
  String? _selectedId;
  bool _isConfirming = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final suspects = state.caseFile?.suspects ?? [];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A000A), AppTheme.background, Color(0xFF0A001A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                title: const Text('ACCUSATION', style: TextStyle(letterSpacing: 3, color: AppTheme.accentRed)),
                leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/hub')),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.accentRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.gavel_rounded, color: AppTheme.accentRed, size: 40),
                            SizedBox(height: 8),
                            Text('THE MOMENT OF JUDGMENT', style: TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 2)),
                            SizedBox(height: 6),
                            Text('Choose wisely. A false accusation ends the investigation.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
                          ],
                        ),
                      ).animate().fadeIn().slideY(begin: -0.2),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('SUSPECT WALL', style: TextStyle(color: AppTheme.textDim, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 12),
                      // Suspect cards
                      ...suspects.asMap().entries.map((e) {
                        final s = e.value;
                        final isSelected = _selectedId == s.id;
                        final hasConfessed = ref.watch(gameProvider).confessedSuspectIds.contains(s.id);
                        return _SuspectWallCard(
                          suspect: s,
                          isSelected: isSelected,
                          hasConfessed: hasConfessed,
                          index: e.key,
                          onTap: () => setState(() => _selectedId = isSelected ? null : s.id),
                        );
                      }),
                      const SizedBox(height: 24),
                      // Accuse button
                      if (_selectedId != null)
                        Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.accentRed.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppTheme.accentRed.withOpacity(0.4)),
                              ),
                              child: Text(
                                'You are about to accuse ${suspects.firstWhere((s) => s.id == _selectedId).name} of murdering Elias Hart.',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: _isConfirming
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                    : const Icon(Icons.gavel_rounded),
                                label: const Text('MAKE ACCUSATION', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 14)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.accentRed,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                onPressed: _isConfirming ? null : _makeAccusation,
                              ),
                            ),
                          ],
                        ).animate().fadeIn().slideY(begin: 0.3),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _makeAccusation() async {
    setState(() => _isConfirming = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      ref.read(gameProvider.notifier).makeAccusation(_selectedId!);
    }
  }
}

class _SuspectWallCard extends StatelessWidget {
  final Suspect suspect;
  final bool isSelected;
  final bool hasConfessed;
  final int index;
  final VoidCallback onTap;

  const _SuspectWallCard({required this.suspect, required this.isSelected, required this.hasConfessed, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: [AppTheme.accentRed.withOpacity(0.15), AppTheme.surface])
              : null,
          color: isSelected ? null : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.accentRed : (hasConfessed ? AppTheme.terminalGreen.withOpacity(0.4) : AppTheme.border),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [BoxShadow(color: AppTheme.accentRed.withOpacity(0.2), blurRadius: 16)] : null,
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.background,
                border: Border.all(color: isSelected ? AppTheme.accentRed : AppTheme.border, width: 2),
              ),
              child: Center(child: Text(suspect.name[0], style: TextStyle(color: isSelected ? AppTheme.accentRed : AppTheme.textSecondary, fontWeight: FontWeight.w800, fontSize: 22))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(suspect.name, style: TextStyle(color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary, fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(suspect.relation, style: const TextStyle(color: AppTheme.textDim, fontSize: 12)),
                  const SizedBox(height: 4),
                  if (hasConfessed)
                    const Row(children: [
                      Icon(Icons.warning_amber_rounded, color: AppTheme.terminalGreen, size: 14),
                      SizedBox(width: 4),
                      Text('Confession on record', style: TextStyle(color: AppTheme.terminalGreen, fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.radio_button_checked_rounded, color: AppTheme.accentRed, size: 24)
            else
              const Icon(Icons.radio_button_off_rounded, color: AppTheme.textDim, size: 24),
          ],
        ),
      ).animate(delay: (index * 100).ms).fadeIn().slideX(begin: 0.2),
    );
  }
}
