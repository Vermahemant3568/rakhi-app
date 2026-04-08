import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../core/storage/secure_storage.dart';
import '../../core/services/fcm_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    FcmService.setupListeners();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final token = await SecureStorage.getToken();
    if (!mounted) return;
    if (token == null) {
      context.go('/welcome');
      return;
    }

    try {
      final res = await DioClient.instance.get(AppEndpoints.onboardingStatus);
      final data = res.data;
      final step = data['onboarding_step'] ?? 0;
      final complete = data['onboarding_complete'] == true || data['onboarding_complete'] == 1;

      if (!mounted) return;

      if (complete) {
        context.go('/chat');
      } else {
        _resumeOnboarding(step);
      }
    } catch (_) {
      if (mounted) context.go('/welcome');
    }
  }

  void _resumeOnboarding(int step) {
    const routes = {
      0: '/intro',      5: '/language',   6: '/basic-info',
      7: '/dob',        8: '/weight',     9: '/height',
      10: '/goals',     11: '/notifications',
      12: '/microphone', 13: '/camera',
      14: '/trial',     15: '/premium',
    };
    context.go(routes[step] ?? '/intro');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                gradient: AppColors.rakhiGradient,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 50),
            ),
            const SizedBox(height: 24),
            const Text(
              'Rakhi',
              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your AI Health Coach',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(AppColors.primary),
              strokeWidth: 2,
            ),
          ],
        ),
      ),
    );
  }
}
