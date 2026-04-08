import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';

class MealVisionScreen extends StatefulWidget {
  const MealVisionScreen({super.key});

  @override
  State<MealVisionScreen> createState() => _MealVisionScreenState();
}

class _MealVisionScreenState extends State<MealVisionScreen> {
  File? _image;
  Map<String, dynamic>? _analysis;
  String? _advice;
  bool _analyzing = false;
  String _mealTime = 'lunch';

  final _mealTimes = ['breakfast', 'lunch', 'dinner', 'snack'];

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
    );
    if (picked != null) {
      setState(() => _image = File(picked.path));
      await _analyzeImage(picked.path);
    }
  }

  Future<void> _analyzeImage(String path) async {
    setState(() { _analyzing = true; _analysis = null; });
    try {
      final bytes = await File(path).readAsBytes();
      final base64 = base64Encode(bytes);
      final ext = path.split('.').last.toLowerCase();
      final mime = ext == 'png' ? 'image/png' : 'image/jpeg';

      final res = await DioClient.instance.post(
        AppEndpoints.analyzeMeal,
        data: {
          'image':     base64,
          'mime_type': mime,
          'meal_time': _mealTime,
        },
      );

      setState(() {
        _analysis = res.data['analysis'];
        _advice   = res.data['advice'];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analysis failed. Try again.')),
        );
      }
    } finally {
      setState(() => _analyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
            color: AppColors.textSecondary),
          onPressed: () => context.go('/chat'),
        ),
        title: const Text(
          'Meal Analysis',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal time selector
            const Text(
              'When did you eat this?',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Row(
              children: _mealTimes.map((t) {
                final selected = _mealTime == t;
                return GestureDetector(
                  onTap: () => setState(() => _mealTime = t),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.rakhiGradient : null,
                      color: selected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      t[0].toUpperCase() + t.substring(1),
                      style: TextStyle(
                        color: selected
                          ? Colors.white
                          : AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Image picker
            GestureDetector(
              onTap: () => _showPickerOptions(),
              child: Container(
                width: double.infinity,
                height: 220,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.textHint,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    )
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt,
                          color: AppColors.primary,
                          size: 48,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Tap to take or upload\na photo of your meal',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
              ),
            ),

            // Analyzing indicator
            if (_analyzing) ...[
              const SizedBox(height: 24),
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(
                      valueColor:
                        AlwaysStoppedAnimation(AppColors.primary),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Rakhi is analyzing your meal... 🔍',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Analysis Results
            if (_analysis != null) ...[
              const SizedBox(height: 24),
              _buildNutritionCard(),
              const SizedBox(height: 16),
              _buildAdviceCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🍽️',
                style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                _analysis!['meal_name'] ?? 'Your Meal',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.rakhiGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_analysis!['health_score']}/10',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Nutrition grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: [
              _nutrientTile('🔥 Calories',
                '${_analysis!['estimated_calories']} kcal'),
              _nutrientTile('💪 Protein',
                '${_analysis!['protein_g']}g'),
              _nutrientTile('🍞 Carbs',
                '${_analysis!['carbs_g']}g'),
              _nutrientTile('🧈 Fat',
                '${_analysis!['fat_g']}g'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nutrientTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
            style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 11,
            )),
          Text(value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            )),
        ],
      ),
    );
  }

  Widget _buildAdviceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.2),
            AppColors.accent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🌸', style: TextStyle(fontSize: 20)),
              SizedBox(width: 8),
              Text(
                'Rakhi\'s Advice',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _advice ?? '',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add Meal Photo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _pickerOption(
                  '📷', 'Camera',
                  () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                _pickerOption(
                  '🖼️', 'Gallery',
                  () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _pickerOption(
    String icon, String label, VoidCallback onTap
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120, height: 100,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(label,
              style: const TextStyle(
                color: Colors.white, fontSize: 14,
              )),
          ],
        ),
      ),
    );
  }
}