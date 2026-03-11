import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class SuspectProfileScreen extends ConsumerWidget {
  final String suspectId;
  const SuspectProfileScreen({super.key, required this.suspectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final suspect = gameState.caseFile?.suspects.firstWhere((s) => s.id == suspectId);
    
    if (suspect == null) return const Scaffold(body: Center(child: Text('Suspect not found')));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('PROFILE: ${suspect.name.toUpperCase()}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Avatar and Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.surface, AppTheme.background],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.accent, width: 2),
                      boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.2), blurRadius: 20)],
                    ),
                    child: const Icon(Icons.person_rounded, size: 80, color: AppTheme.accent),
                  ).animate().scale(curve: Curves.easeOutBack),
                  const SizedBox(height: 16),
                  Text(suspect.name, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
                  Text(suspect.role.toUpperCase(), style: const TextStyle(color: AppTheme.accent, fontSize: 12, letterSpacing: 3)),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('BIOMETRICS & INFO'),
                  const SizedBox(height: 12),
                  _buildInfoRow('AGE', '34'),
                  _buildInfoRow('OCCUPATION', suspect.role),
                  _buildInfoRow('STATUS', gameState.confessedSuspectIds.contains(suspectId) ? 'CONFESSED' : 'UNDER INVESTIGATION'),
                  
                  const SizedBox(height: 32),
                  _buildSectionHeader('INVESTIGATOR NOTES'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: const Text(
                      'Suspicious activity noted during initial sweep. Witness accounts place the subject near the victim\'s office between 22:00 and 23:00. Discrepancy found in alibi regarding financial transactions.',
                      style: TextStyle(color: AppTheme.textSecondary, height: 1.5, fontSize: 13),
                    ),
                  ),

                  const SizedBox(height: 32),
                  _buildSectionHeader('PSYCHOLOGICAL PROFILE'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildTraitChip('CALCULATED'),
                      const SizedBox(width: 8),
                      _buildTraitChip('STOIC'),
                      const SizedBox(width: 8),
                      _buildTraitChip('NERVOUS'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title, style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11));
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textDim, fontSize: 11, fontWeight: FontWeight.bold)),
          Text(value.toUpperCase(), style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildTraitChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
      ),
      child: Text(label, style: const TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
