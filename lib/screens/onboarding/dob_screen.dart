import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class DobScreen extends StatefulWidget {
  const DobScreen({super.key});

  @override
  State<DobScreen> createState() => _DobScreenState();
}

class _DobScreenState extends State<DobScreen> {
  DateTime? _dob;
  bool _loading = false;
  String? _error;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 1, 1),
      firstDate: DateTime(1940),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 10)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  Future<void> _save() async {
    if (_dob == null) {
      setState(() => _error = 'Please select your date of birth');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await DioClient.instance.post(
        AppEndpoints.saveDob,
        data: {'date_of_birth': DateFormat('yyyy-MM-dd').format(_dob!)},
      );
      if (mounted) context.go('/weight');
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
                onTap: () => context.go('/basic-info'),
                child: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              const Text(
                'When were\nyou born?',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 8),
              const Text('This helps Rakhi calculate your health metrics',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const Spacer(),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _dob != null ? AppColors.primary : AppColors.textHint,
                      width: _dob != null ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: AppColors.primary),
                      const SizedBox(width: 16),
                      Text(
                        _dob != null
                          ? DateFormat('dd MMMM yyyy').format(_dob!)
                          : 'Select your date of birth',
                        style: TextStyle(
                          color: _dob != null ? Colors.white : AppColors.textHint,
                          fontSize: 16,
                          fontWeight: _dob != null ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_dob != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Age: ${DateTime.now().year - _dob!.year} years',
                    style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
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
}
