import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _loading = false;

  Future<void> _enable() async {
    setState(() => _loading = true);
    try {
      await Permission.notification.request();
      await DioClient.instance.post(
        AppEndpoints.saveNotification,
        data: {'notifications_enabled': true},
      );
    } catch (_) {}
    setState(() => _loading = false);
    if (mounted) context.go('/microphone');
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
                child: const Icon(Icons.notifications_active, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 40),
              const Text(
                'Stay on track\nwith reminders',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 16),
              const Text(
                'Rakhi will send you gentle reminders for meals, hydration, and daily check-ins to keep you on your health journey.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 32),
              ...[
                ('🍽️', 'Meal & hydration reminders'),
                ('📊', 'Daily check-in prompts'),
                ('💪', 'Workout & habit nudges'),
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
              RakhiButton(text: 'Enable Notifications', onTap: _enable, loading: _loading),
              const SizedBox(height: 12),
              RakhiButton(
                text: 'Skip for now',
                outline: true,
                onTap: () => context.go('/microphone'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
