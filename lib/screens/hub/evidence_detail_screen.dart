import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class EvidenceDetailScreen extends ConsumerWidget {
  final String clueId;
  const EvidenceDetailScreen({super.key, required this.clueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final clue = gameState.caseFile?.clues.firstWhere((c) => c.id == clueId);

    if (clue == null) return const Scaffold(body: Center(child: Text('Evidence not found')));

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('EVIDENCE ANALYSIS'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Visual Preview
                  Center(
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.accent.withOpacity(0.5)),
                        boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.1), blurRadius: 40)],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.inventory_2_rounded, size: 80, color: AppTheme.accent.withOpacity(0.2)),
                          // Static glitch effect or similar
                          Positioned.fill(child: CustomPaint(painter: _EvidenceScannerPainter())),
                          const Icon(Icons.qr_code_scanner_rounded, size: 120, color: AppTheme.accent),
                        ],
                      ),
                    ).animate().shimmer(duration: 2.seconds),
                  ),
                  const SizedBox(height: 40),
                  
                  // Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTag('TYPE: ANALOG EVIDENCE', AppTheme.accent),
                      _buildTag('SECURE STORAGE', AppTheme.terminalGreen),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(clue.name.toUpperCase(), style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.black, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  const Divider(color: AppTheme.border),
                  const SizedBox(height: 12),
                  const Text('FORENSIC SUMMARY:', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 2)),
                  const SizedBox(height: 8),
                  Text(clue.description, style: const TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 14)),
                  
                  const SizedBox(height: 32),
                  const Text('LAB ANALYSIS STATUS: COMPLETE', style: TextStyle(color: AppTheme.terminalGreen, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  const SizedBox(height: 8),
                  const Text('No foreign DNA discovered. Fingerprint analysis matches multiple suspects. Digital signature trace leads back to voss_internal_network.', 
                    style: TextStyle(color: AppTheme.textDim, fontSize: 12, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ),
          
          // Action
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.border)),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.present_to_all_rounded),
                label: const Text('PRESENT AS EVIDENCE'),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }
}

class _EvidenceScannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.accent.withOpacity(0.1)
      ..strokeWidth = 1.0;
    
    for (var i = 0; i < size.height; i += 10) {
      canvas.drawLine(Offset(0, i.toDouble()), Offset(size.width, i.toDouble()), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
