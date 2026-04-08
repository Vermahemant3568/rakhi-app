import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/rakhi_button.dart';

class RakhiIntroScreen extends StatelessWidget {
  const RakhiIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 140, height: 140,
                decoration: BoxDecoration(
                  gradient: AppColors.rakhiGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 40,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite,
                  color: Colors.white,
                  size: 70,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                "Hi! I'm Rakhi 🌸",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '"True health comes from habits that fit '
                'your life, not quick fixes."\n\n'
                "I'm your personal AI health coach. "
                "I'm here to guide you 24/7 with personalized "
                'advice for your diet, fitness, and wellness — '
                'in a way that works for your real life.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                  height: 1.7,
                ),
              ),
              const Spacer(),
              RakhiButton(
                text: "Let's Get Started",
                onTap: () => context.go('/language'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
