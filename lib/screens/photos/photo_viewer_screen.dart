import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../models/case_file.dart';

class PhotoViewerScreen extends ConsumerStatefulWidget {
  final String photoId;
  const PhotoViewerScreen({super.key, required this.photoId});

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  bool _hotspotTriggered = false;
  OverlayEntry? _hotspotPopup;

  @override
  void dispose() {
    _hotspotPopup?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameProvider);
    final photo = state.caseFile?.photos.firstWhere((p) => p.id == widget.photoId);
    if (photo == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.go('/photos')),
        title: Column(
          children: [
            Text(photo.caption, style: const TextStyle(fontSize: 13)),
            if (photo.hasHotspot)
              const Text('TAP TO INVESTIGATE', style: TextStyle(color: AppTheme.accentGold, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
      body: GestureDetector(
        onTapDown: photo.hasHotspot ? (details) => _handleTap(context, details, photo, state) : null,
        child: Stack(
          children: [
            // Photo placeholder panel
            Center(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_photoIcon(photo.image), color: AppTheme.textDim, size: 64),
                      const SizedBox(height: 12),
                      Text(photo.caption, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14), textAlign: TextAlign.center),
                      if (photo.hasHotspot) ...[
                        const SizedBox(height: 8),
                        const Text('• EVIDENCE ZONE DETECTED •', style: TextStyle(color: AppTheme.accentGold, fontSize: 11, letterSpacing: 1)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // Hotspot pulse animation
            if (photo.hasHotspot && !_hotspotTriggered)
              Positioned(
                left: MediaQuery.of(context).size.width * (photo.hotspot?['x'] as double? ?? 0.5) - 20,
                top: (MediaQuery.of(context).size.height * 0.5) * (photo.hotspot?['y'] as double? ?? 0.5),
                child: _PulsingHotspot(),
              ),
          ],
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, TapDownDetails details, GamePhoto photo, GameState state) {
    final size = MediaQuery.of(context).size;
    final hotspot = photo.hotspot;
    if (hotspot == null) return;

    final hx = (hotspot['x'] as double) * size.width;
    final hy = (hotspot['y'] as double) * size.height;
    final radius = size.width * 0.12;

    final dx = details.globalPosition.dx - hx;
    final dy = details.globalPosition.dy - hy;
    final dist = (dx * dx + dy * dy);

    if (dist <= radius * radius && photo.hotspotClueId != null) {
      setState(() => _hotspotTriggered = true);
      ref.read(gameProvider.notifier).discoverClue(photo.hotspotClueId!);
      ref.read(gameProvider.notifier).collectClue(photo.hotspotClueId!);
      _showCluePopup(context, photo.hotspot?['label'] ?? 'Evidence');
    }
  }

  void _showCluePopup(BuildContext context, String label) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.accent, width: 1)),
        title: const Row(
          children: [
            Icon(Icons.search_rounded, color: AppTheme.accentGold),
            SizedBox(width: 8),
            Text('Clue Discovered!', style: TextStyle(color: AppTheme.textPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.accentGold.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(label, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.w700, fontSize: 16)),
            ),
            const SizedBox(height: 12),
            const Text('Added to your Evidence Bag', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CONTINUE', style: TextStyle(color: AppTheme.accent, letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  IconData _photoIcon(String image) {
    if (image.contains('crime') || image.contains('scene')) return Icons.warning_rounded;
    if (image.contains('cctv') || image.contains('marco')) return Icons.videocam_rounded;
    if (image.contains('dagger')) return Icons.architecture_rounded;
    if (image.contains('nora')) return Icons.music_note_rounded;
    return Icons.photo_rounded;
  }
}

class _PulsingHotspot extends StatefulWidget {
  @override
  State<_PulsingHotspot> createState() => _PulsingHotspotState();
}

class _PulsingHotspotState extends State<_PulsingHotspot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true);
    _anim = Tween(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.accentGold.withOpacity(_anim.value * 0.3),
          border: Border.all(color: AppTheme.accentGold.withOpacity(_anim.value), width: 2),
        ),
        child: const Icon(Icons.touch_app_rounded, color: AppTheme.accentGold, size: 20),
      ),
    );
  }
}
