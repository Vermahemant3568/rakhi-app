import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class TrialScreen extends StatefulWidget {
  const TrialScreen({super.key});

  @override
  State<TrialScreen> createState() => _TrialScreenState();
}

class _TrialScreenState extends State<TrialScreen> {
  bool _loading = false;
  String? _error;

  Future<void> _startTrial() async {
    setState(() { _loading = true; _error = null; });
    try {
      await DioClient.instance.post(AppEndpoints.startTrial);
      await DioClient.instance.post(AppEndpoints.completeOnboarding);
      if (mounted) context.go('/chat');
    } catch (e) {
      setState(() => _error = 'Failed to start trial. Please try again.');
    } finally {
      setState(() => _loading = false);
    }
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
              ShaderMask(
                shaderCallback: (b) => AppColors.rakhiGradient.createShader(b),
                child: const Text('🎉', style: TextStyle(fontSize: 80)),
              ),
              const SizedBox(height: 32),
              const Text(
                "You're all set!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'Start your 7-day free trial and experience the full power of Rakhi AI Health Coach.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    ...[
                      ('✅', 'Unlimited AI health coaching'),
                      ('✅', 'Personalized diet & fitness plans'),
                      ('✅', 'Voice & meal vision features'),
                      ('✅', 'Progress tracking & check-ins'),
                      ('✅', 'Cancel anytime'),
                    ].map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Text(f.$1, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 12),
                          Text(f.$2, style: const TextStyle(color: Colors.white, fontSize: 14)),
                        ],
                      ),
                    )),
                    const Divider(color: AppColors.textHint),
                    const SizedBox(height: 8),
                    const Text(
                      '7 days FREE, then ₹499/month',
                      style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ],
              const Spacer(),
              RakhiButton(text: 'Start Free Trial', onTap: _startTrial, loading: _loading),
              const SizedBox(height: 12),
              RakhiButton(
                text: 'See All Plans',
                outline: true,
                onTap: () => context.go('/premium'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
