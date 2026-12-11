import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../widgets/neon_background.dart';
import '../mode_selection/mode_selection_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeonBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const _StarLogo(),
                  const SizedBox(height: 24),
                  const Text(
                    'STAR CATCHING\nGAME',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.neonBlue,
                      fontSize: 36,
                      height: 1.08,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Catch the stars. Make your mark.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ModeSelectionScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('NEXT'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StarLogo extends StatelessWidget {
  const _StarLogo();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 132,
    height: 132,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.circle, size: 124, color: Color(0x3321B8FF)),
        Icon(Icons.auto_awesome, size: 82, color: AppColors.neonBlue),
        Positioned(
          right: 10,
          top: 12,
          child: Icon(
            Icons.star_rounded,
            size: 30,
            color: AppColors.neonYellow,
          ),
        ),
      ],
    ),
  );
}
