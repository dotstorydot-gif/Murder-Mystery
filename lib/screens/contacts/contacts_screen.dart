import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    if (gameState.caseFile == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final suspects = gameState.caseFile!.suspects;
    final victim = gameState.caseFile!.victim;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('CONTACTS / PROFILES'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('VICTIM', style: TextStyle(color: AppTheme.accentRed, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 12)),
          const SizedBox(height: 12),
          _buildContactCard(context, victim.name, victim.role, isVictim: true),
          const SizedBox(height: 32),
          const Text('SUSPECTS', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 12)),
          const SizedBox(height: 12),
          ...suspects.map((s) => _buildContactCard(context, s.name, s.role, id: s.id)).toList(),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, String name, String role, {bool isVictim = false, String? id}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListTile(
        onTap: id != null ? () => context.push('/contacts/$id') : null,
        leading: CircleAvatar(
          backgroundColor: isVictim ? AppTheme.accentRed.withOpacity(0.2) : AppTheme.accent.withOpacity(0.2),
          child: Icon(isVictim ? Icons.person_off_rounded : Icons.person_rounded, 
            color: isVictim ? AppTheme.accentRed : AppTheme.accent),
        ),
        title: Text(name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
        subtitle: Text(role.toUpperCase(), style: TextStyle(color: isVictim ? AppTheme.accentRed : AppTheme.textSecondary, fontSize: 10, letterSpacing: 1)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textDim),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }
}
