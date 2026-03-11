import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _passcodeController = TextEditingController();
  bool _isError = false;

  void _handleLogin() {
    // Simple mock login logic
    if (_passcodeController.text == '9412') {
      context.go('/intro');
    } else {
      setState(() {
        _isError = true;
      });
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isError = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: AppTheme.background,
          image: DecorationImage(
            image: AssetImage('assets/images/terminal_bg.png'), // Fallback to pattern if not exists
            opacity: 0.05,
            repeat: ImageRepeat.repeat,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.accent, width: 2),
                      boxShadow: [
                        BoxShadow(color: AppTheme.accent.withOpacity(0.3), blurRadius: 20, spreadRadius: 2),
                      ],
                    ),
                    child: const Icon(Icons.security_rounded, color: AppTheme.accent, size: 40),
                  ).animate().scale(duration: 600.ms, curve: Curves.backOut),
                  const SizedBox(height: 24),
                  const Text(
                    'CENTRAL INVESTIGATION UNIT',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 8),
                  const Text(
                    'DIGITAL FORENSICS DIVISION',
                    style: TextStyle(
                      color: AppTheme.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 3,
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                  const SizedBox(height: 48),
                  // Passcode Input
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _passcodeController,
                      obscureText: true,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppTheme.accent, fontSize: 24, letterSpacing: 10, fontWeight: FontWeight.bold),
                      maxLength: 4,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: '••••',
                        hintStyle: TextStyle(color: AppTheme.textDim.withOpacity(0.3), letterSpacing: 10),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.border)),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accent, width: 2)),
                      ),
                      onSubmitted: (_) => _handleLogin(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_isError)
                    const Text(
                      'ACCESS DENIED - INVALID AUTHENTICATION',
                      style: TextStyle(color: AppTheme.accentRed, fontSize: 10, fontWeight: FontWeight.bold),
                    ).animate().shake(),
                  const SizedBox(height: 40),
                  // Numeric Keypad could be added here, but simple TextField for now
                  ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.surfaceElevated,
                      foregroundColor: AppTheme.accent,
                      side: const BorderSide(color: AppTheme.border),
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                    ),
                    child: const Text('AUTHENTICATE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
                  ).animate(delay: 600.ms).fadeIn(),
                  const SizedBox(height: 60),
                  const Text(
                    'SYSTEM VERSION 4.2.0-NOIR\nENCRYPTION SCALE: MIL-SPEC',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textDim, fontSize: 8, letterSpacing: 1.5),
                  ).animate(delay: 1000.ms).fadeIn(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
