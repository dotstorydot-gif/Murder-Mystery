import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('CITY MAP - SURVEILLANCE'),
      ),
      body: Stack(
        children: [
          // Mock Map Background
          Center(
            child: Opacity(
              opacity: 0.1,
              child: Icon(Icons.map_rounded, size: 400, color: AppTheme.accent),
            ),
          ),
          // Grid lines for "Scanning" look
          ...List.generate(10, (i) => Positioned(
            left: i * 40.0,
            top: 0,
            bottom: 0,
            child: Container(width: 1, color: AppTheme.border.withOpacity(0.1)),
          )),
          ...List.generate(20, (i) => Positioned(
            top: i * 40.0,
            left: 0,
            right: 0,
            child: Container(height: 1, color: AppTheme.border.withOpacity(0.1)),
          )),
          
          // Map Pins
          _buildPin(context, ref, 'Crime Scene', 150, 200, isUnlocked: true),
          _buildPin(context, ref, 'Marco\'s Penthouse', 300, 450, isUnlocked: gameState.unlockedLocations.contains('Marco\'s Penthouse')),
          _buildPin(context, ref, 'Voss Financial', 100, 600, isUnlocked: gameState.unlockedLocations.contains('Voss Financial')),
          
          // HUD Info
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface.withOpacity(0.9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.gps_fixed_rounded, color: AppTheme.accent, size: 16),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'SCANNING ACTIVE: TAP LOCATIONS TO INVESTIGATE',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPin(BuildContext context, WidgetRef ref, String label, double x, double y, {required bool isUnlocked}) {
    return Positioned(
      left: x,
      top: y,
      child: GestureDetector(
        onTap: isUnlocked 
          ? () => _showLocationInfo(context, label)
          : () => _showLockedInfo(context, label),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isUnlocked ? AppTheme.accent.withOpacity(0.2) : AppTheme.textDim.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(color: isUnlocked ? AppTheme.accent : AppTheme.textDim),
              ),
              child: Icon(
                isUnlocked ? Icons.location_on_rounded : Icons.lock_rounded,
                color: isUnlocked ? AppTheme.accent : AppTheme.textDim,
                size: 24,
              ),
            ).animate(onPlay: (controller) => controller.repeat())
             .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 2.seconds, curve: Curves.easeInOut),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              color: Colors.black87,
              child: Text(
                label.toUpperCase(),
                style: TextStyle(color: isUnlocked ? AppTheme.textPrimary : AppTheme.textDim, fontSize: 8, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationInfo(BuildContext context, String label) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: const TextStyle(color: AppTheme.accent, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              const Text('STATUS: ACCESSIBLE', style: TextStyle(color: AppTheme.terminalGreen, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('This location is within your investigative perimeter. All local digital signatures are being processed.', 
                style: TextStyle(color: AppTheme.textSecondary, height: 1.5)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CLOSE'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLockedInfo(BuildContext context, String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.accentRed,
        content: Text('LOCATION LOCKED: $label - EVIDENCE REQUIRED'),
      ),
    );
  }
}
