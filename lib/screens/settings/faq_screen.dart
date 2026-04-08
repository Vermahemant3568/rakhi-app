import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
          onPressed: () => context.go('/settings'),
        ),
        title: const Text('FAQ',
          style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: const Center(
        child: Text('FAQ Screen — Coming Soon',
          style: TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}
