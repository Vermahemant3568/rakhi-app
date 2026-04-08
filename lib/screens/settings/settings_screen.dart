import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
          onPressed: () => context.go('/chat'),
        ),
        title: const Text('Settings',
          style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: const Center(
        child: Text('Settings Screen — Coming Soon',
          style: TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}
