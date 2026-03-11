import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final TextEditingController _noteController = TextEditingController();

  void _addNote() {
    if (_noteController.text.trim().isNotEmpty) {
      ref.read(gameProvider.notifier).saveNote(_noteController.text.trim());
      _noteController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('INVESTIGATOR NOTES'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.accent),
            onPressed: () {
              // Scroll to bottom or show input
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: gameState.notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_note_rounded, size: 64, color: AppTheme.textDim.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        Text('NO NOTES RECORDED', style: TextStyle(color: AppTheme.textDim, letterSpacing: 2, fontSize: 12)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: gameState.notes.length,
                    itemBuilder: (context, index) {
                      final note = gameState.notes[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: const Border(left: BorderSide(color: AppTheme.accent, width: 4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('ENTRY #${(index + 1).toString().padLeft(3, '0')}', 
                                  style: const TextStyle(color: AppTheme.accent, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                                Text('TIMESTAMP: 23:55', style: TextStyle(color: AppTheme.textDim, fontSize: 9)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(note, style: const TextStyle(color: AppTheme.textPrimary, height: 1.5)),
                          ],
                        ),
                      ).animate().fadeIn().slideX(begin: -0.1);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteController,
                    maxLines: null,
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Record new findings...',
                      hintStyle: TextStyle(color: AppTheme.textDim),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppTheme.accent),
                  onPressed: _addNote,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
