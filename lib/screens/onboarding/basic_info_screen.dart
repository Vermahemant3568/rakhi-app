import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class BasicInfoScreen extends StatefulWidget {
  const BasicInfoScreen({super.key});

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl  = TextEditingController();
  String? _gender;
  bool _loading = false;
  String? _error;

  final _genders = [
    ('male',   '👨', 'Male'),
    ('female', '👩', 'Female'),
    ('other',  '🧑', 'Other'),
  ];

  Future<void> _save() async {
    final first = _firstNameCtrl.text.trim();
    final last  = _lastNameCtrl.text.trim();
    if (first.isEmpty || last.isEmpty || _gender == null) {
      setState(() => _error = 'Please fill all fields');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await DioClient.instance.post(
        AppEndpoints.saveBasicInfo,
        data: {'first_name': first, 'last_name': last, 'gender': _gender},
      );
      if (mounted) context.go('/dob');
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => context.go('/language'),
                child: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              const Text(
                'Tell us about\nyourself',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 8),
              const Text('Help Rakhi personalize your experience',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 32),
              _buildField('First Name', _firstNameCtrl, 'Hemant'),
              const SizedBox(height: 16),
              _buildField('Last Name', _lastNameCtrl, 'Sharma'),
              const SizedBox(height: 24),
              const Text('Gender', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              const SizedBox(height: 12),
              Row(
                children: _genders.map((g) {
                  final selected = _gender == g.$1;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _gender = g.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: selected ? AppColors.rakhiGradient : null,
                          color: selected ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? Colors.transparent : AppColors.textHint,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(g.$2, style: const TextStyle(fontSize: 24)),
                            const SizedBox(height: 4),
                            Text(g.$3,
                              style: TextStyle(
                                color: selected ? Colors.white : AppColors.textSecondary,
                                fontSize: 12,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                              )),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ],
              const SizedBox(height: 40),
              RakhiButton(text: 'Continue', onTap: _save, loading: _loading),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.textHint),
          ),
          child: TextField(
            controller: ctrl,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.textHint),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}
