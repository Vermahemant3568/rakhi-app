import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  int _weight = 70;
  bool _loading = false;
  String? _error;

  Future<void> _save() async {
    setState(() { _loading = true; _error = null; });
    try {
      await DioClient.instance.post(
        AppEndpoints.saveWeight,
        data: {'weight': _weight},
      );
      if (mounted) context.go('/height');
    } catch (e) {
      setState(() => _error = 'Failed to save. Please try again.');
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => context.go('/dob'),
                child: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              const Text(
                "What's your\ncurrent weight?",
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 8),
              const Text('Used to calculate your BMI and calorie needs',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const Spacer(),
              Center(
                child: ShaderMask(
                  shaderCallback: (b) => AppColors.rakhiGradient.createShader(b),
                  child: Text(
                    '$_weight',
                    style: const TextStyle(color: Colors.white, fontSize: 80, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const Center(
                child: Text('kg', style: TextStyle(color: AppColors.textSecondary, fontSize: 20)),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleBtn(Icons.remove, () => setState(() { if (_weight > 30) _weight--; })),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 200,
                    child: Slider(
                      value: _weight.toDouble(),
                      min: 30,
                      max: 200,
                      activeColor: AppColors.primary,
                      inactiveColor: AppColors.surface,
                      onChanged: (v) => setState(() => _weight = v.round()),
                    ),
                  ),
                  const SizedBox(width: 24),
                  _circleBtn(Icons.add, () => setState(() { if (_weight < 200) _weight++; })),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Center(child: Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
              ],
              const Spacer(),
              RakhiButton(text: 'Continue', onTap: _save, loading: _loading),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.textHint),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
