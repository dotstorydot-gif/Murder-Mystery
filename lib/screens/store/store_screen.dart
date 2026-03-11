import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../providers/game_provider.dart';

class StoreScreen extends ConsumerWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('FORENSIC STORE'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Balance
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.accent),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_rounded, color: AppTheme.accent),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('FORENSIC CREDITS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, letterSpacing: 1.5)),
                      Text('450 FC', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.black)),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.2),
            const SizedBox(height: 32),
            const Text('PURCHASE ASSETS', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 16),
            _buildStoreItem(
              context,
              title: 'HINT PACK (x3)',
              description: 'Reveals crucial evidence during interrogations.',
              price: '100 FC',
              icon: Icons.lightbulb_rounded,
              onTap: () {},
            ),
            _buildStoreItem(
              context,
              title: 'ENERGY REFILL',
              description: 'Completely restores your investigative stamina.',
              price: '50 FC',
              icon: Icons.bolt_rounded,
              onTap: () {},
            ),
            _buildStoreItem(
              context,
              title: 'AUTO-DECRYPTOR',
              description: 'Bypass ad verification for single file access.',
              price: '150 FC',
              icon: Icons.vpn_key_rounded,
              onTap: () {},
            ),
            _buildStoreItem(
              context,
              title: 'PREMIUM SUBSCRIPTION',
              description: 'Unlimited energy, early access to Episode 2, and ad-free experience.',
              price: '$9.99/mo',
              icon: Icons.stars_rounded,
              isRealMoney: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoreItem(BuildContext context, {
    required String title,
    required String description,
    required String price,
    required IconData icon,
    bool isRealMoney = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.bottom(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: isRealMoney ? AppTheme.accentGold : AppTheme.accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: isRealMoney ? AppTheme.accentGold : AppTheme.surfaceElevated,
              foregroundColor: isRealMoney ? Colors.black : AppTheme.accent,
            ),
            child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }
}
