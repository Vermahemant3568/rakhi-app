import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class RakhiButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool loading;
  final bool outline;
  final double? width;

  const RakhiButton({
    super.key,
    required this.text,
    this.onTap,
    this.loading = false,
    this.outline = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        width: width ?? double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: outline ? null : AppColors.rakhiGradient,
          border: outline
            ? Border.all(color: AppColors.primary, width: 2)
            : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: loading
            ? const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
        ),
      ),
    );
  }
}
