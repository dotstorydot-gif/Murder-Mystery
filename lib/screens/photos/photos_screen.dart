import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';
import '../../widgets/system_bar.dart';

class PhotosScreen extends ConsumerWidget {
  const PhotosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(gameProvider).caseFile?.photos ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('PHOTOS'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: () => context.go('/hub')),
      ),
      body: Column(
        children: [
          Expanded(
            child: photos.isEmpty
                ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
                : GridView.builder(
                    padding: const EdgeInsets.all(2),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemCount: photos.length,
                    itemBuilder: (ctx, i) => _PhotoTile(photo: photos[i], index: i),
                  ),
          ),
          const SystemBar(),
        ],
      ),
    );
  }
}

class _PhotoTile extends ConsumerWidget {
  final dynamic photo;
  final int index;
  const _PhotoTile({required this.photo, required this.index});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasHotspot = photo.hasHotspot == true;
    final state = ref.watch(gameProvider);
    final clueFound = hasHotspot && photo.hotspotClueId != null
        ? state.isClueFound(photo.hotspotClueId!)
        : false;

    return GestureDetector(
      onTap: () => context.go('/photos/${photo.id}'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: AppTheme.surfaceElevated,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_photoIcon(photo.image), color: AppTheme.textDim, size: 28),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      photo.caption,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textDim, fontSize: 9),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (hasHotspot && !clueFound)
            Positioned(
              top: 4, right: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppTheme.accentGold.withOpacity(0.9), borderRadius: BorderRadius.circular(4)),
                child: const Icon(Icons.search_rounded, color: Colors.black, size: 12),
              ),
            ),
          if (clueFound)
            Positioned(
              top: 4, right: 4,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: AppTheme.terminalGreen.withOpacity(0.9), borderRadius: BorderRadius.circular(4)),
                child: const Icon(Icons.check_rounded, color: Colors.black, size: 12),
              ),
            ),
        ],
      ).animate(delay: (index * 60).ms).fadeIn(),
    );
  }

  IconData _photoIcon(String image) {
    if (image.contains('crime') || image.contains('scene')) return Icons.warning_rounded;
    if (image.contains('cctv') || image.contains('marco')) return Icons.videocam_rounded;
    if (image.contains('dagger')) return Icons.architecture_rounded;
    return Icons.photo_rounded;
  }
}
