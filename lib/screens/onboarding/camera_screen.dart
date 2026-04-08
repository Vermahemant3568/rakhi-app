import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _loading = false;

  Future<void> _enable() async {
    setState(() => _loading = true);
    try {
      await Permission.camera.request();
      await DioClient.instance.post(
        AppEndpoints.saveCamera,
        data: {'camera_enabled': true},
      );
    } catch (_) {}
    setState(() => _loading = false);
    if (mounted) context.go('/trial');
  }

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
                width: 120, height: 120,
                decoration: BoxDecoration(
                  gradient: AppColors.rakhiGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 40,
                    ),
                  ],
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 40),
              const Text(
                'Scan your meals\ninstantly',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 16),
              const Text(
                'Take a photo of your food and Rakhi will instantly analyze the nutrition, calories, and give you personalized advice.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 32),
              ...[
                ('📸', 'Snap a photo of any meal'),
                ('🔍', 'AI-powered nutrition analysis'),
                ('💡', 'Instant personalized feedback'),
              ].map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(f.$1, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Text(f.$2, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              )),
              const Spacer(),
              RakhiButton(text: 'Enable Camera', onTap: _enable, loading: _loading),
              const SizedBox(height: 12),
              RakhiButton(
                text: 'Skip for now',
                outline: true,
                onTap: () => context.go('/trial'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
