import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../models/case_file.dart';
import '../../services/monetization_service.dart';
import '../../widgets/system_bar.dart';

class InterrogationScreen extends ConsumerStatefulWidget {
  final String suspectId;
  const InterrogationScreen({super.key, required this.suspectId});

  @override
  ConsumerState<InterrogationScreen> createState() => _InterrogationScreenState();
}

class _InterrogationScreenState extends ConsumerState<InterrogationScreen> {
  String? _dialogueText;
  String? _selectedClueId;
  bool _isPresenting = false;

  static const _moodIcons = {
    'neutral': Icons.sentiment_neutral_rounded,
    'nervous': Icons.sentiment_dissatisfied_rounded,
    'angry': Icons.sentiment_very_dissatisfied_rounded,
    'defeated': Icons.sentiment_satisfied_alt_rounded,
  };

  static const _moodColors = {
    'neutral': AppTheme.textSecondary,
    'nervous': AppTheme.accentGold,
    'angry': AppTheme.accentRed,
    'defeated': AppTheme.terminalGreen,
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final suspect = state.caseFile?.suspects.firstWhere((s) => s.id == widget.suspectId);
    if (suspect == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final mood = state.getSuspectMood(widget.suspectId);
    final moodColor = _moodColors[mood] ?? AppTheme.textSecondary;
    final moodIcon = _moodIcons[mood] ?? Icons.sentiment_neutral_rounded;
    final collectedClues = state.collectedClues;
    final hasConfessed = state.confessedSuspectIds.contains(widget.suspectId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('INTERROGATION'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/hub')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: () => context.go('/accusation'),
              child: const Text('ACCUSE', style: TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.w700, letterSpacing: 1)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── TOP: Suspect Avatar (40%) ──────────────────────────────────
          Expanded(
            flex: 4,
            child: _SuspectAvatarPanel(suspect: suspect, mood: mood, moodColor: moodColor, moodIcon: moodIcon, dialogueText: _dialogueText, hasConfessed: hasConfessed),
          ),
          // Divider
          Container(height: 1, color: AppTheme.border),
          // ── BOTTOM: Evidence Bag (60%) ─────────────────────────────────
          Expanded(
            flex: 6,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.work_rounded, color: AppTheme.accentGold, size: 18),
                      const SizedBox(width: 8),
                      const Text('EVIDENCE BAG', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.w700, letterSpacing: 1.5, fontSize: 13)),
                      const Spacer(),
                      if (_selectedClueId != null)
                        ElevatedButton.icon(
                          icon: _isPresenting
                              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.upload_rounded, size: 16),
                          label: const Text('PRESENT'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1),
                          ),
                          onPressed: _isPresenting ? null : () => _presentEvidence(suspect),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppTheme.border),
                // Hint row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded, color: AppTheme.textDim, size: 14),
                      const SizedBox(width: 6),
                      Expanded(child: Text(
                        collectedClues.isEmpty
                            ? 'Collect evidence from Photos and Files to present here.'
                            : 'Select evidence to present to ${suspect.name}.',
                        style: const TextStyle(color: AppTheme.textDim, fontSize: 11),
                      )),
                      if (state.hintsRemaining > 0)
                        GestureDetector(
                          onTap: () => _showHint(suspect),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.accentGold.withOpacity(0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.accentGold.withOpacity(0.3))),
                            child: Row(children: [
                              const Icon(Icons.lightbulb_rounded, color: AppTheme.accentGold, size: 12),
                              const SizedBox(width: 4),
                              Text('Hint (${state.hintsRemaining})', style: const TextStyle(color: AppTheme.accentGold, fontSize: 11, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                    ],
                  ),
                ),
                // Evidence list
                Expanded(
                  child: collectedClues.isEmpty
                      ? Center(child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.work_outline_rounded, color: AppTheme.textDim, size: 48),
                            const SizedBox(height: 8),
                            const Text('No evidence collected yet', style: TextStyle(color: AppTheme.textDim)),
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: () => context.go('/photos'),
                              child: const Text('→ Go to Photos', style: TextStyle(color: AppTheme.accent)),
                            ),
                          ],
                        ))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: collectedClues.length,
                          itemBuilder: (ctx, i) {
                            final clue = collectedClues[i];
                            final isSelected = _selectedClueId == clue.id;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedClueId = isSelected ? null : clue.id),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppTheme.accent.withOpacity(0.15) : AppTheme.surfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isSelected ? AppTheme.accent : AppTheme.border, width: isSelected ? 1.5 : 1),
                                ),
                                child: Row(
                                  children: [
                                    Icon(_clueIcon(clue.type), color: isSelected ? AppTheme.accent : AppTheme.textSecondary, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(clue.name, style: TextStyle(color: isSelected ? AppTheme.textPrimary : AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                                        Text(clue.description, style: const TextStyle(color: AppTheme.textDim, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                                      ],
                                    )),
                                    if (isSelected) const Icon(Icons.check_circle_rounded, color: AppTheme.accent, size: 20),
                                  ],
                                ),
                              ).animate().fadeIn(delay: (i * 60).ms),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          const SystemBar(),
        ],
      ),
    );
  }

  IconData _clueIcon(String type) {
    switch (type) {
      case 'photo': return Icons.photo_rounded;
      case 'file': return Icons.insert_drive_file_rounded;
      case 'message': return Icons.chat_bubble_rounded;
      default: return Icons.folder_special_rounded;
    }
  }

  Future<void> _presentEvidence(Suspect suspect) async {
    if (_selectedClueId == null) return;
    setState(() { _isPresenting = true; _dialogueText = null; });
    await Future.delayed(const Duration(milliseconds: 800));
    final response = ref.read(gameProvider.notifier).presentEvidence(widget.suspectId, _selectedClueId!);
    setState(() { _isPresenting = false; _dialogueText = response; _selectedClueId = null; });
    monetization.trackEvent('evidence_presented', params: {'suspect': widget.suspectId, 'clue': _selectedClueId});
  }

  void _showHint(Suspect suspect) {
    ref.read(gameProvider.notifier).useHint();
    final triggers = suspect.confessionTrigger;
    String hint = triggers.isEmpty
        ? 'Keep presenting evidence to see their reaction.'
        : 'Try presenting: ${triggers.map((t) => t.replaceAll('_', ' ')).join(' + ')}';
    setState(() => _dialogueText = '💡 HINT: $hint');
  }
}

class _SuspectAvatarPanel extends StatelessWidget {
  final Suspect suspect;
  final String mood;
  final Color moodColor;
  final IconData moodIcon;
  final String? dialogueText;
  final bool hasConfessed;

  const _SuspectAvatarPanel({
    required this.suspect,
    required this.mood,
    required this.moodColor,
    required this.moodIcon,
    this.dialogueText,
    required this.hasConfessed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [moodColor.withOpacity(0.08), AppTheme.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Avatar
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [moodColor.withOpacity(0.3), AppTheme.surfaceElevated]),
              border: Border.all(color: moodColor, width: 2.5),
              boxShadow: [BoxShadow(color: moodColor.withOpacity(0.3), blurRadius: 20, spreadRadius: 2)],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(moodIcon, color: moodColor, size: 36),
            ]),
          ).animate(key: ValueKey(mood)).scale(begin: const Offset(0.9, 0.9), duration: 300.ms, curve: Curves.elasticOut),
          const SizedBox(height: 10),
          Text(suspect.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 18)),
          Text(suspect.relation, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: moodColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: moodColor.withOpacity(0.4)),
            ),
            child: Text(mood.toUpperCase(), style: TextStyle(color: moodColor, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
          ),
          const SizedBox(height: 12),
          // Dialogue
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Container(
              key: ValueKey(dialogueText),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: hasConfessed ? AppTheme.terminalGreen.withOpacity(0.4) : AppTheme.border),
              ),
              child: Text(
                dialogueText ?? (hasConfessed ? suspect.dialogues['defeated']! : suspect.dialogues[mood]!),
                style: TextStyle(
                  color: hasConfessed ? AppTheme.terminalGreen : AppTheme.textSecondary,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
