import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../models/case_file.dart';

class FileViewerScreen extends ConsumerWidget {
  final String fileId;
  const FileViewerScreen({super.key, required this.fileId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final file = state.caseFile?.files.firstWhere((f) => f.id == fileId);
    if (file == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Auto-collect clue when viewing an unlocked file
    if (file.clueId != null && !state.isClueCollected(file.clueId!)) {
      Future.microtask(() => ref.read(gameProvider.notifier).collectClue(file.clueId!));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(file.name, style: const TextStyle(fontSize: 13)),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/files')),
        actions: [
          if (file.clueId != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                label: const Text('EVIDENCE', style: TextStyle(color: AppTheme.accentGold, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1)),
                backgroundColor: AppTheme.accentGold.withOpacity(0.12),
                side: BorderSide(color: AppTheme.accentGold.withOpacity(0.4)),
                padding: EdgeInsets.zero,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // File header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  Icon(_fileIcon(file.type), color: _fileColor(file.type), size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(file.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
                        Text(file.description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // File content
            if (file.type == 'video') _buildVideoContent(file) else if (file.content != null) _buildTableContent(file),
          ],
        ),
      ),
    );
  }

  Widget _buildTableContent(GameFile file) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Row(
              children: const [
                Expanded(child: Text('FIELD', style: TextStyle(color: AppTheme.textDim, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1))),
                Expanded(child: Text('VALUE', style: TextStyle(color: AppTheme.textDim, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1))),
              ],
            ),
          ),
          ...file.content!.asMap().entries.map((e) {
            final isHighlighted = e.value['value']?.contains('2,300,000') == true ||
                e.value['value']?.contains('external audit') == true;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isHighlighted ? AppTheme.accentRed.withOpacity(0.07) : Colors.transparent,
                border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(child: Text(e.value['row'] ?? '', style: TextStyle(color: isHighlighted ? AppTheme.accentRed : AppTheme.textSecondary, fontSize: 13))),
                  Expanded(child: Text(e.value['value'] ?? '', style: TextStyle(color: isHighlighted ? AppTheme.accentRed : AppTheme.textPrimary, fontSize: 13, fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.normal))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildVideoContent(GameFile file) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.videocam_rounded, color: AppTheme.accent, size: 48),
                  SizedBox(height: 8),
                  Text('CCTV FOOTAGE', style: TextStyle(color: AppTheme.accent, letterSpacing: 2, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text('[Playback simulated]', style: TextStyle(color: AppTheme.textDim, fontSize: 11)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentRed.withOpacity(0.07),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.accentRed.withOpacity(0.3)),
            ),
            child: Text(file.contentDescription ?? '', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          ),
        ],
      ),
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
}
