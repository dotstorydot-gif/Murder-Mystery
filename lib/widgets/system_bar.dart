import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class SystemBar extends ConsumerWidget {
  const SystemBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final cluesFound = state.foundClueIds.length;
    final totalClues = state.caseFile?.clues.length ?? 0;

    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: AppTheme.statusBar,
        border: const Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _BarButton(
            icon: Icons.grid_view_rounded,
            label: 'HOME',
            onTap: () => context.go('/hub'),
          ),
          _BarButton(
            icon: Icons.work_outline_rounded,
            label: 'EVIDENCE',
            badge: state.collectedEvidenceIds.length,
            onTap: () => _showEvidenceBag(context, ref),
          ),
          _ProgressPip(found: cluesFound, total: totalClues),
          _BarButton(
            icon: Icons.lightbulb_outline_rounded,
            label: 'HINT',
            badge: state.hintsRemaining,
            badgeColor: AppTheme.accentGold,
            onTap: () => _useHint(context, ref),
          ),
        ],
      ),
    );
  }

  void _useHint(BuildContext context, WidgetRef ref) {
    final state = ref.read(gameProvider);
    if (state.hintsRemaining <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hints remaining. Purchase more hints.')),
      );
      return;
    }
    ref.read(gameProvider.notifier).useHint();
  }

  void _showEvidenceBag(BuildContext context, WidgetRef ref) {
    final state = ref.read(gameProvider);
    final clues = state.collectedClues;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('EVIDENCE BAG', style: TextStyle(color: AppTheme.accent, letterSpacing: 2, fontWeight: FontWeight.w700)),
          const Divider(color: AppTheme.border),
          if (clues.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No evidence collected yet.', style: TextStyle(color: AppTheme.textSecondary)),
            )
          else
            ...clues.map((c) => ListTile(
              leading: const Icon(Icons.folder_special_rounded, color: AppTheme.accentGold),
              title: Text(c.name, style: const TextStyle(color: AppTheme.textPrimary)),
              subtitle: Text(c.description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final Color badgeColor;
  final VoidCallback onTap;

  const _BarButton({
    required this.icon,
    required this.label,
    this.badge = 0,
    this.badgeColor = AppTheme.accentRed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: AppTheme.textSecondary, size: 24),
              if (badge > 0)
                Positioned(
                  top: -4,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle),
                    child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppTheme.textDim, fontSize: 9, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _ProgressPip extends StatelessWidget {
  final int found;
  final int total;

  const _ProgressPip({required this.found, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? found / total : 0.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: pct,
                strokeWidth: 3,
                backgroundColor: AppTheme.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.terminalGreen),
              ),
              Text('$found/$total', style: const TextStyle(color: AppTheme.terminalGreen, fontSize: 10, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const Text('CLUES', style: TextStyle(color: AppTheme.textDim, fontSize: 9, letterSpacing: 1)),
      ],
    );
  }
}

/// Floating notification overlay for clue discoveries
class ClueDiscoveryOverlay extends ConsumerWidget {
  final Widget child;
  const ClueDiscoveryOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(gameProvider.select((s) => s.currentMessage));
    return Stack(
      children: [
        child,
        if (message != null)
          Positioned(
            top: 60,
            left: 16,
            right: 16,
            child: _NotificationBanner(message: message, ref: ref),
          ),
      ],
    );
  }
}

class _NotificationBanner extends StatefulWidget {
  final String message;
  final WidgetRef ref;
  const _NotificationBanner({required this.message, required this.ref});

  @override
  State<_NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<_NotificationBanner> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) widget.ref.read(gameProvider.notifier).clearMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.accentGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Text(widget.message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
    ).animate().fadeIn().slideY(begin: -0.3, curve: Curves.elasticOut);
  }
}
