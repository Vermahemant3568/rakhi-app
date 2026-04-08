import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../core/storage/secure_storage.dart';
import '../../widgets/common/rakhi_button.dart';

class OtpScreen extends StatefulWidget {
  final String mobile;
  const OtpScreen({super.key, required this.mobile});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _otp = '';
  bool _loading = false;
  String? _error;

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      setState(() => _error = 'Enter 6-digit OTP');
      return;
    }

    setState(() { _loading = true; _error = null; });

    try {
      final res = await DioClient.instance.post(
        AppEndpoints.verifyOtp,
        data: {'mobile': widget.mobile, 'otp': _otp},
      );

      final data = res.data;
      await SecureStorage.saveToken(data['token']);
      await SecureStorage.saveUser(jsonEncode(data['user']));

      if (!mounted) return;

      if (data['is_new_user'] == true) {
        context.go('/intro');
      } else {
        final step = data['onboarding_step'] ?? 0;
        if (step < 16) {
          _resumeOnboarding(step);
        } else {
          context.go('/chat');
        }
      }
    } catch (e) {
      setState(() => _error = 'Invalid OTP. Please try again.');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _resumeOnboarding(int step) {
    const routes = {
      0: '/intro',    5: '/language',  6: '/basic-info',
      7: '/dob',      8: '/weight',    9: '/height',
      10: '/goals',   11: '/notifications',
      12: '/microphone', 13: '/camera',
      14: '/trial',   15: '/premium',
    };
    context.go(routes[step] ?? '/intro');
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
              const SizedBox(height: 40),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: const Icon(
                  Icons.arrow_back_ios,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Verify OTP',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Enter the 6-digit code sent to\n+91 ${widget.mobile}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              PinCodeTextField(
                appContext: context,
                length: 6,
                onChanged: (v) => _otp = v,
                onCompleted: (v) { _otp = v; _verifyOtp(); },
                keyboardType: TextInputType.number,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12),
                  fieldHeight: 56,
                  fieldWidth: 46,
                  activeColor: AppColors.primary,
                  inactiveColor: AppColors.textHint,
                  selectedColor: AppColors.primary,
                  activeFillColor: AppColors.surface,
                  inactiveFillColor: AppColors.surface,
                  selectedFillColor: AppColors.surface,
                ),
                enableActiveFill: true,
                cursorColor: AppColors.primary,
                textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.error, fontSize: 13,
                  ),
                ),
              ],
              const Spacer(),
              RakhiButton(
                text: 'Verify & Continue',
                onTap: _verifyOtp,
                loading: _loading,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
