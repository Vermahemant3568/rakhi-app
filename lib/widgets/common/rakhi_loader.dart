import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class RakhiLoader extends StatelessWidget {
  const RakhiLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation(AppColors.primary),
      ),
    );
  }
}
