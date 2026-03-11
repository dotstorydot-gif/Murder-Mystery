import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/system_bar.dart';

class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  static const _apps = [
    _AppIcon(label: 'Messages', icon: Icons.chat_bubble_rounded, route: '/messages', color: Color(0xFF30D158), unreadBadge: true),
    _AppIcon(label: 'Photos', icon: Icons.photo_library_rounded, route: '/photos', color: Color(0xFFFF9F0A)),
    _AppIcon(label: 'Files', icon: Icons.folder_rounded, route: '/files', color: Color(0xFF007AFF)),
    _AppIcon(label: 'Contacts', icon: Icons.person_rounded, route: '/contacts', color: Color(0xFFFF453A)),
    _AppIcon(label: 'Notes', icon: Icons.sticky_note_2_rounded, route: '/notes', color: Color(0xFFFFD60A)),
    _AppIcon(label: 'Map', icon: Icons.map_rounded, route: '/map', color: Color(0xFF32ADE6)),
    _AppIcon(label: 'Store', icon: Icons.shopping_basket_rounded, route: '/store', color: Color(0xFFAF52DE)),
    _AppIcon(label: 'Secure\nComms', icon: Icons.lock_open_rounded, route: '/secure-comms', color: Color(0xFF00FFFF)),
    _AppIcon(label: 'History\nLog', icon: Icons.history_rounded, route: '/interrogation-history', color: Color(0xFF8E8E93)),
    _AppIcon(label: 'Coming\nSoon', icon: Icons.new_releases_rounded, route: '/teasers', color: Color(0xFFFF2D55)),
    _AppIcon(label: 'Evidence\nBag', icon: Icons.work_rounded, route: null, color: AppTheme.accentGold, isSpecial: true),

  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    return Scaffold(
      body: ClueDiscoveryOverlay(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF050810), Color(0xFF0A0F1E), Color(0xFF050810)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildStatusBar(state),
                Expanded(child: _buildBody(context, ref, state)),
                const SystemBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBar(GameState state) {
    final now = DateTime.now();
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(time, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
          Row(children: [
            const Icon(Icons.wifi_rounded, color: AppTheme.textSecondary, size: 16),
            const SizedBox(width: 4),
            const Icon(Icons.signal_cellular_alt_rounded, color: AppTheme.textSecondary, size: 16),
            const SizedBox(width: 4),
            const Icon(Icons.battery_std_rounded, color: AppTheme.textSecondary, size: 16),
          ]),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, GameState state) {
    final suspects = state.caseFile?.suspects ?? [];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Case header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1A0A2E), Color(0xFF0F1520)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.accent.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.accentRed.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.gavel_rounded, color: AppTheme.accentRed, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.caseFile?.title ?? 'MURDER OS', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                      const Text('FORENSIC OS · ACTIVE INVESTIGATION', style: TextStyle(color: AppTheme.accentRed, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2),
          const SizedBox(height: 24),
          // App grid
          const Text('APPS', style: TextStyle(color: AppTheme.textDim, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _apps.length,
            itemBuilder: (ctx, i) => _apps[i].build(context, ref, state, i),
          ),
          const SizedBox(height: 24),
          // Suspect contacts
          const Text('SUSPECTS', style: TextStyle(color: AppTheme.textDim, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...suspects.asMap().entries.map((e) => _SuspectCard(suspect: e.value, index: e.key).animate(delay: (e.key * 100).ms).fadeIn().slideX(begin: 0.2)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _AppIcon {
  final String label;
  final IconData icon;
  final String? route;
  final Color color;
  final bool unreadBadge;
  final bool isSpecial;

  const _AppIcon({
    required this.label,
    required this.icon,
    this.route,
    required this.color,
    this.unreadBadge = false,
    this.isSpecial = false,
  });

  Widget build(BuildContext context, WidgetRef ref, GameState state, int index) {
    final unread = unreadBadge ? state.caseFile?.messages.length ?? 0 : 0;
    return GestureDetector(
      onTap: () {
        if (route != null) context.go(route!);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isSpecial
                        ? [AppTheme.accentGold, const Color(0xFFCC8800)]
                        : [color.withOpacity(0.8), color.withOpacity(0.4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withOpacity(0.3), width: 1),
                  boxShadow: [BoxShadow(color: color.withOpacity(0.25), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              if (unread > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppTheme.accentRed, shape: BoxShape.circle),
                    child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ).animate(delay: (index * 80).ms).fadeIn().scale(begin: const Offset(0.8, 0.8)),
    );
  }
}

class _SuspectCard extends ConsumerWidget {
  final dynamic suspect;
  final int index;
  const _SuspectCard({required this.suspect, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moodColors = {
      'neutral': AppTheme.textSecondary,
      'nervous': AppTheme.accentGold,
      'angry': AppTheme.accentRed,
      'defeated': AppTheme.terminalGreen,
    };
    final mood = ref.watch(gameProvider).getSuspectMood(suspect.id);
    final moodColor = moodColors[mood] ?? AppTheme.textSecondary;

    return GestureDetector(
      onTap: () => context.go('/interrogation/${suspect.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border, width: 1),
        ),
        child: Row(
          children: [
            // Avatar circle
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [moodColor.withOpacity(0.3), AppTheme.surface],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: moodColor.withOpacity(0.5), width: 2),
              ),
              child: Center(
                child: Text(suspect.name[0], style: TextStyle(color: moodColor, fontWeight: FontWeight.w800, fontSize: 18)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(suspect.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  Text(suspect.relation, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: moodColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: moodColor.withOpacity(0.3)),
                  ),
                  child: Text(mood.toUpperCase(), style: TextStyle(color: moodColor, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 1)),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.textDim, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
