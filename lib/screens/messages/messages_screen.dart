import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/system_bar.dart';
import '../../models/case_file.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final threads = state.caseFile?.messages ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('MESSAGES'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/hub')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.edit_outlined, color: AppTheme.accent, size: 22),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: threads.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
                : ListView.separated(
                    itemCount: threads.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border, indent: 72),
                    itemBuilder: (ctx, i) {
                      final thread = threads[i];
                      final locked = state.isThreadLocked(thread.id);
                      return _ThreadTile(thread: thread, locked: locked, index: i);
                    },
                  ),
          ),
          const SystemBar(),
        ],
      ),
    );
  }
}

class _ThreadTile extends ConsumerWidget {
  final MessageThread thread;
  final bool locked;
  final int index;

  const _ThreadTile({required this.thread, required this.locked, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUnknown = thread.contactId == 'unknown';
    final avatarColor = isUnknown ? AppTheme.accentRed : AppTheme.accent;
    return GestureDetector(
      onTap: () {
        if (!locked) context.go('/messages/${thread.id}');
      },
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: avatarColor.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(color: avatarColor.withOpacity(0.4), width: 1.5),
              ),
              child: locked
                  ? const Icon(Icons.lock_rounded, color: AppTheme.textDim, size: 20)
                  : Center(child: Text(thread.contactName[0], style: TextStyle(color: avatarColor, fontWeight: FontWeight.w800, fontSize: 20))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        locked ? '??? Contact' : thread.contactName,
                        style: TextStyle(color: locked ? AppTheme.textDim : AppTheme.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        locked ? '' : thread.messages.last.time,
                        style: const TextStyle(color: AppTheme.textDim, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (locked) ...[
                        const Icon(Icons.lock_outline_rounded, color: AppTheme.accentRed, size: 13),
                        const SizedBox(width: 4),
                        Text(
                          'Find: ${thread.lockRequires?.replaceAll('_', ' ') ?? 'a clue'} to unlock',
                          style: const TextStyle(color: AppTheme.accentRed, fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ] else ...[
                        Expanded(child: Text(thread.preview, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13), overflow: TextOverflow.ellipsis)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate(delay: (index * 80).ms).fadeIn().slideX(begin: 0.1),
    );
  }
}
