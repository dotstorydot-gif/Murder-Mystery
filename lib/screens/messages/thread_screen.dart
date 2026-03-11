import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../models/case_file.dart';

class ThreadScreen extends ConsumerStatefulWidget {
  final String threadId;
  const ThreadScreen({super.key, required this.threadId});

  @override
  ConsumerState<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends ConsumerState<ThreadScreen> {
  bool _showTyping = false;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showTyping = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _showTyping = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final thread = state.caseFile?.messages.firstWhere((t) => t.id == widget.threadId);
    if (thread == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(thread.contactName, style: const TextStyle(fontSize: 16)),
            Text(
              _showTyping ? 'typing...' : 'This phone\'s owner',
              style: TextStyle(
                color: _showTyping ? AppTheme.terminalGreen : AppTheme.textDim,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/messages')),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: thread.messages.length + (_showTyping ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == thread.messages.length) {
                  return _TypingIndicator();
                }
                final msg = thread.messages[i];
                final isElias = msg.sender == 'elias';
                return _ChatBubble(message: msg, isMe: isElias, index: i);
              },
            ),
          ),
          _ReadOnlyBar(),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;
  final int index;

  const _ChatBubble({required this.message, required this.isMe, required this.index});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: EdgeInsets.only(
          top: 4, bottom: 4,
          left: isMe ? 60 : 0,
          right: isMe ? 0 : 60,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? AppTheme.accentGradient : null,
          color: isMe ? null : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isMe ? null : Border.all(color: AppTheme.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(message.text, style: TextStyle(color: isMe ? Colors.white : AppTheme.textPrimary, fontSize: 14)),
            const SizedBox(height: 2),
            Text(message.time, style: TextStyle(color: isMe ? Colors.white60 : AppTheme.textDim, fontSize: 10)),
          ],
        ),
      ).animate(delay: (index * 120).ms).fadeIn().slideY(begin: 0.3),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18), bottomLeft: Radius.circular(4)),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Container(
              width: 7, height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: AppTheme.textDim.withOpacity(0.3 + (_ctrl.value * 0.7 * ((i == 0) ? 1 : (i == 1) ? 0.7 : 0.4))),
                shape: BoxShape.circle,
              ),
            ),
          )),
        ),
      ),
    );
  }
}

class _ReadOnlyBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppTheme.statusBar,
        border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Text('[READ-ONLY MODE — Forensic Analysis]', style: TextStyle(color: AppTheme.textDim, fontSize: 12)),
            ),
          ),
        ],
      ),
    );
  }
}
