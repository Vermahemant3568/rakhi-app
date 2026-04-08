import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class MicrophoneScreen extends StatefulWidget {
  const MicrophoneScreen({super.key});

  @override
  State<MicrophoneScreen> createState() => _MicrophoneScreenState();
}

class _MicrophoneScreenState extends State<MicrophoneScreen> {
  bool _loading = false;

  Future<void> _enable() async {
    setState(() => _loading = true);
    try {
      await Permission.microphone.request();
      await DioClient.instance.post(
        AppEndpoints.saveMicrophone,
        data: {'microphone_enabled': true},
      );
    } catch (_) {}
    setState(() => _loading = false);
    if (mounted) context.go('/camera');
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
                child: const Icon(Icons.mic, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 40),
              const Text(
                'Talk to Rakhi\nwith your voice',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 16),
              const Text(
                'Use voice messages to chat with Rakhi hands-free. Perfect for when you\'re cooking, exercising, or on the go.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 32),
              ...[
                ('🎙️', 'Voice messages to Rakhi'),
                ('🔊', 'Hear Rakhi\'s responses'),
                ('🏃', 'Hands-free health coaching'),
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
              RakhiButton(text: 'Enable Microphone', onTap: _enable, loading: _loading),
              const SizedBox(height: 12),
              RakhiButton(
                text: 'Skip for now',
                outline: true,
                onTap: () => context.go('/camera'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
