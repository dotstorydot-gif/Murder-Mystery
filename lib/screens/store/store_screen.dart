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
                      const Text('INVESTIGATOR ASSETS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, letterSpacing: 1.5)),
                      Text('${gameState.hintsRemaining} HINTS / ${gameState.energyPoints} ENERGY', 
                        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.2),
            const SizedBox(height: 32),
            const Text('HINT BUNDLES', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 16),
            _buildStoreItem(
              context,
              title: 'BASIC HINT PACK (x3)',
              description: 'Emergency intel for the stuck investigator.',
              price: r'$0.99',
              icon: Icons.lightbulb_outline_rounded,
              isRealMoney: true,
              onTap: () async {
                await monetization.purchaseHintPack(3);
                ref.read(gameProvider.notifier).addHints(3);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('3 HINTS ADDED')));
              },
            ),
            _buildStoreItem(
              context,
              title: 'PRO INVESTIGATOR PACK (x10)',
              description: 'Full analysis for complex murder cases.',
              price: r'$2.49',
              icon: Icons.lightbulb_rounded,
              isRealMoney: true,
              onTap: () async {
                await monetization.purchaseHintPack(10);
                ref.read(gameProvider.notifier).addHints(10);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('10 HINTS ADDED')));
              },
            ),
            const SizedBox(height: 24),
            const Text('STAMINA & TOOLS', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const SizedBox(height: 16),
            _buildStoreItem(
              context,
              title: 'ENERGY REFILL (+10)',
              description: 'Immediate restoration of forensic focus.',
              price: r'$0.99',
              icon: Icons.bolt_rounded,
              isRealMoney: true,
              onTap: () async {
                await monetization.purchaseEnergyRefill();
                ref.read(gameProvider.notifier).addEnergy(10);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ENERGY RESTORED')));
              },
            ),
            _buildStoreItem(
              context,
              title: 'UNLIMITED DECRYPTOR (24H)',
              description: 'Bypass all security locks for 24 hours.',
              price: r'$1.99',
              icon: Icons.auto_fix_high_rounded,
              isRealMoney: true,
              onTap: () async {
                await monetization.purchasePremium(); // Simulate premium feature
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('24H DECRYPTOR ACTIVE')));
              },
            ),
            const SizedBox(height: 32),
            Center(
              child: Column(
                children: [
                   const Text('INVESTIGATOR LEGAL PROTOCOLS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 8, letterSpacing: 2)),
                   const SizedBox(height: 8),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       TextButton(
                         onPressed: () => monetization.trackEvent('visit_privacy_policy'),
                         child: const Text('PRIVACY POLICY', style: TextStyle(color: AppTheme.accent, fontSize: 10, decoration: TextDecoration.underline)),
                       ),
                       const Text('|', style: TextStyle(color: AppTheme.border)),
                       TextButton(
                         onPressed: () => monetization.trackEvent('visit_tos'),
                         child: const Text('TERMS OF SERVICE', style: TextStyle(color: AppTheme.accent, fontSize: 10, decoration: TextDecoration.underline)),
                       ),
                     ],
                   ),
                ],
              ),
            ),
            const SizedBox(height: 40),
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
    bool isOwned = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isOwned ? AppTheme.terminalGreen.withOpacity(0.5) : AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: isOwned ? AppTheme.terminalGreen : (isRealMoney ? AppTheme.accentGold : AppTheme.accent)),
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
            onPressed: isOwned ? null : onTap,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: isOwned ? Colors.transparent : (isRealMoney ? AppTheme.accentGold : AppTheme.surfaceElevated),
              foregroundColor: isOwned ? AppTheme.terminalGreen : (isRealMoney ? Colors.black : AppTheme.accent),
              disabledForegroundColor: AppTheme.terminalGreen,
              side: isOwned ? const BorderSide(color: AppTheme.terminalGreen) : BorderSide.none,
            ),
            child: Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }
}
