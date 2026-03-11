import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/game_provider.dart';
import '../../widgets/system_bar.dart';

class SecureCommsScreen extends ConsumerWidget {
  const SecureCommsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameProvider);
    final threads = state.caseFile?.messages.where((t) => t.id == 'unknown_contact').toList() ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFF010101),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildSecurityLevel(),
            Expanded(
              child: threads.isEmpty
                  ? _buildLockedState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: threads.length,
                      itemBuilder: (context, index) {
                        final thread = threads[index];
                        final isLocked = state.isThreadLocked(thread.id);
                        return _buildThreadItem(context, thread, isLocked);
                      },
                    ),
            ),
            const SystemBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      color: const Color(0xFF080808),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Color(0xFF00FFFF)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SECURE COMMS',
                style: TextStyle(
                  color: Color(0xFF00FFFF),
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                  fontFamily: 'monospace',
                ),
              ),
              Text(
                'END-TO-END ENCRYPTION ACTIVE',
                style: TextStyle(
                  color: Color(0xFF00AAAA),
                  fontSize: 9,
                  letterSpacing: 1,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const Spacer(),
          const Icon(Icons.security_rounded, color: Color(0xFF00FFFF), size: 20),
        ],
      ),
    );
  }

  Widget _buildSecurityLevel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      color: const Color(0xFF00FFFF).withOpacity(0.1),
      child: const Center(
        child: Text(
          'LEVEL 4 ACCESS REQUIRED',
          style: TextStyle(
            color: Color(0xFF00FFFF),
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
      ),
    ).animate(onPlay: (controller) => controller.repeat()).shimmer(duration: 2.seconds, color: Colors.white24);
  }

  Widget _buildLockedState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, size: 80, color: Color(0xFF002222)),
          const SizedBox(height: 24),
          const Text(
            'NO ENCRYPTED CHANNELS FOUND',
            style: TextStyle(
              color: Color(0xFF00AAAA),
              fontSize: 12,
              letterSpacing: 2,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Continue investigation to discover ghost contacts.',
            style: TextStyle(
              color: const Color(0xFF00AAAA).withOpacity(0.4),
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThreadItem(BuildContext context, dynamic thread, bool isLocked) {
    return GestureDetector(
      onTap: () {
        // In this demo, we'll just show the thread if unlocked
        // (Reusing the existing thread screen logic)
        // context.go('/messages/${thread.id}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF050505),
          border: Border.all(color: isLocked ? const Color(0xFF111111) : const Color(0xFF00FFFF).withOpacity(0.3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isLocked ? Colors.transparent : const Color(0xFF00FFFF).withOpacity(0.1),
                border: Border.all(color: isLocked ? Colors.white10 : const Color(0xFF00FFFF).withOpacity(0.5)),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isLocked ? Icons.fingerprint_rounded : Icons.person_outline_rounded,
                color: isLocked ? Colors.white24 : const Color(0xFF00FFFF),
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLocked ? 'ENCRYPTED_CONTACT' : thread.contactName.toUpperCase(),
                    style: TextStyle(
                      color: isLocked ? Colors.white24 : const Color(0xFF00FFFF),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isLocked ? 'SIGNAL_LOCKED' : thread.preview,
                    style: TextStyle(
                      color: isLocked ? Colors.white10 : const Color(0xFF00AAAA),
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            if (isLocked)
              const Icon(Icons.lock_outline_rounded, color: Colors.white10, size: 16)
            else
              const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF00FFFF), size: 12),
          ],
        ),
      ),
    );
  }
}
