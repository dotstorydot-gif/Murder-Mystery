import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/system_bar.dart';
import '../../models/case_file.dart';
import '../../services/monetization_service.dart';

class FilesScreen extends ConsumerWidget {
  const FilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final files = state.caseFile?.files ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('FILES'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/hub')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.filter_list_rounded, color: AppTheme.textSecondary),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: files.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: files.length,
                    itemBuilder: (ctx, i) => _FileTile(file: files[i], index: i),
                  ),
          ),
          const SystemBar(),
        ],
      ),
    );
  }
}

class _FileTile extends ConsumerWidget {
  final GameFile file;
  final int index;
  const _FileTile({required this.file, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final isUnlocked = file.clueId != null ? state.isClueFound(file.clueId!) : !file.locked;
    final effectiveLocked = file.locked && !isUnlocked;

    return GestureDetector(
      onTap: () {
        if (!effectiveLocked) {
          context.go('/files/${file.id}');
        } else {
          _handleLockedFile(context, ref, file);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: effectiveLocked ? AppTheme.accentRed.withOpacity(0.3) : AppTheme.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: (effectiveLocked ? AppTheme.accentRed : _fileColor(file.type)).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(effectiveLocked ? Icons.lock_rounded : _fileIcon(file.type),
                  color: effectiveLocked ? AppTheme.accentRed : _fileColor(file.type), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(file.name, style: TextStyle(color: effectiveLocked ? AppTheme.textDim : AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(file.description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  if (effectiveLocked) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.play_circle_outline_rounded, color: AppTheme.accentGold, size: 14),
                        const SizedBox(width: 4),
                        const Text('Watch ad to decrypt', style: TextStyle(color: AppTheme.accentGold, fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Icon(effectiveLocked ? Icons.chevron_right_rounded : Icons.open_in_new_rounded, color: AppTheme.textDim, size: 18),
          ],
        ),
      ).animate(delay: (index * 80).ms).fadeIn().slideX(begin: 0.1),
    );
  }

  IconData _fileIcon(String type) {
    switch (type) {
      case 'spreadsheet': return Icons.table_chart_rounded;
      case 'video': return Icons.videocam_rounded;
      case 'pdf': return Icons.picture_as_pdf_rounded;
      default: return Icons.insert_drive_file_rounded;
    }
  }

  Color _fileColor(String type) {
    switch (type) {
      case 'spreadsheet': return const Color(0xFF30D158);
      case 'video': return AppTheme.accent;
      case 'pdf': return AppTheme.accentRed;
      default: return AppTheme.textSecondary;
    }
  }

  void _handleLockedFile(BuildContext context, WidgetRef ref, GameFile file) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: AppTheme.accentRed.withOpacity(0.5))),
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: AppTheme.accentRed),
            SizedBox(width: 8),
            Text('Encrypted File', style: TextStyle(color: AppTheme.textPrimary)),
          ],
        ),
        content: const Text('This file is encrypted. Watch a short video to decrypt it.', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL', style: TextStyle(color: AppTheme.textDim))),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('WATCH AD'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            onPressed: () async {
              Navigator.pop(context);
              await monetization.showRewardedAd(onRewarded: () {
                ref.read(gameProvider.notifier).unlockFile(file.id);
              });
            },
          ),
        ],
      ),
    );
  }
}
