import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class DecryptionScreen extends ConsumerStatefulWidget {
  final String fileId;
  const DecryptionScreen({super.key, required this.fileId});

  @override
  ConsumerState<DecryptionScreen> createState() => _DecryptionScreenState();
}

class _DecryptionScreenState extends ConsumerState<DecryptionScreen> {
  bool _isDecrypting = false;
  double _progress = 0.0;

  void _startDecryption() async {
    setState(() => _isDecrypting = true);
    for (var i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() => _progress = i / 100);
    }
    ref.read(gameProvider.notifier).unlockFile(widget.fileId);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.enhanced_encryption_rounded, color: AppTheme.accentRed, size: 64)
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(begin: const Offset(1, 1), end: const Offset(1.2, 1.2), duration: 1.seconds),
                const SizedBox(height: 24),
                const Text('ENCRYPTED FILE DETECTED', 
                  style: TextStyle(color: AppTheme.accentRed, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const SizedBox(height: 8),
                const Text('SYSTEM OVERRIDE REQUIRED', 
                  style: TextStyle(color: AppTheme.textDim, fontSize: 10, letterSpacing: 3)),
                const SizedBox(height: 60),
                
                if (!_isDecrypting) ...[
                  const Text('Initiate forensic brute-force bypass?\nThis process may require additional processing power (Ads).',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('INITIATE BYPASS'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentRed,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _startDecryption,
                    ),
                  ),
                ] else ...[
                  const Text('DECRYPTING BITSTREAM...', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 12,
                      backgroundColor: AppTheme.surface,
                      color: AppTheme.accent,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('${(_progress * 100).toInt()}%', style: const TextStyle(color: AppTheme.accent, fontFamily: 'monospace')),
                  const SizedBox(height: 40),
                  const Text('DO NOT DISCONNECT FROM SURVEILLANCE NETWORK', 
                    style: TextStyle(color: AppTheme.accentRed, fontSize: 8, fontWeight: FontWeight.bold)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
