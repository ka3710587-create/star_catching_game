import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/neon_background.dart';
import '../../widgets/neon_button.dart';
import '../../widgets/neon_card.dart';
import '../../widgets/neon_text.dart';
import '../how_to_play/how_to_play_screen.dart';
import '../mode_selection/mode_selection_screen.dart';
import '../../models/game_mode.dart';
import '../environments/environment_selection_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NeonBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.screenPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 64,
                  color: AppColors.neonPurple,
                ),
                const SizedBox(height: AppSizes.spacingMD),

                const NeonText(
                  text: 'NEBULUMI',
                  fontSize: 36,
                  color: AppColors.neonBlue,
                ),
                const SizedBox(height: AppSizes.spacingSM),

                const Text(
                  'CATCH THE STARS',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: AppSizes.spacingXL),

                const NeonCard(
                  borderColor: AppColors.neonPurple,
                  child: Column(
                    children: [
                      Icon(
                        Icons.stars_rounded,
                        size: 42,
                        color: AppColors.neonYellow,
                      ),
                      SizedBox(height: AppSizes.spacingSM),
                      NeonText(
                        text: 'READY FOR A CHALLENGE?',
                        fontSize: 17,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(height: AppSizes.spacingSM),
                      Text(
                        'Catch falling stars, collect crystals, '
                        'and beat your friend’s score!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.spacingXL),

                NeonButton(
                  text: 'PLAY GAME',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ModeSelectionScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSizes.spacingMD),

                NeonButton(
                  text: 'HOW TO PLAY',
                  icon: Icons.help_outline_rounded,
                  buttonColor: AppColors.neonPurple,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HowToPlayScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSizes.spacingMD),

                NeonButton(
                  text: 'SHOP · WORLDS',
                  icon: Icons.shopping_bag_outlined,
                  buttonColor: AppColors.neonYellow,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EnvironmentSelectionScreen(
                        mode: GameMode.singlePlayer,
                        shopOnly: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacingMD),

                NeonButton(
                  text: 'SETTINGS',
                  icon: Icons.settings_outlined,
                  buttonColor: AppColors.neonGreen,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),

                const SizedBox(height: AppSizes.spacingXL),

                const Text(
                  'TWO PLAYERS  •  ONE DEVICE  •  ONE WINNER',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
