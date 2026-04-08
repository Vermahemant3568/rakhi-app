import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key});

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  String? _mood;
  int _energy = 3;
  double _sleep = 7;
  double _water = 2;
  bool _exercise = false;
  final _notesCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  static const _moods = [
    ('great', '😄', 'Great'),
    ('good',  '😊', 'Good'),
    ('okay',  '😐', 'Okay'),
    ('low',   '😔', 'Low'),
    ('bad',   '😢', 'Bad'),
  ];

  Future<void> _submit() async {
    if (_mood == null) {
      setState(() => _error = 'Please select your mood');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final res = await DioClient.instance.post(
        AppEndpoints.checkin,
        data: {
          'mood': _mood,
          'energy_level': _energy,
          'sleep_hours': _sleep,
          'water_intake': _water,
          'exercise_done': _exercise,
          if (_notesCtrl.text.trim().isNotEmpty) 'notes': _notesCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      final msg = res.data['message'] as String? ?? 'Check-in saved!';
      final streakData = res.data['streak'] as Map<String, dynamic>?;
      final currentStreak = streakData?['current_streak'] as int? ?? 0;
      _showSuccess(msg, currentStreak);
    } catch (e) {
      setState(() => _error = 'Failed to save check-in. Please try again.');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showSuccess(String msg, int streak) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('Check-in Complete!',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (streak > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppColors.rakhiGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text('$streak Day Streak!',
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(msg, textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
            const SizedBox(height: 20),
            RakhiButton(text: 'Done', onTap: () {
              Navigator.pop(context);
              context.pop();
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Daily Check-in', style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How are you feeling today?',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Take a moment to check in with yourself 🌸',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 28),

            // Mood
            _sectionLabel('Mood'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _moods.map((m) {
                final selected = _mood == m.$1;
                return GestureDetector(
                  onTap: () => setState(() => _mood = m.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary.withValues(alpha: 0.2) : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(m.$2, style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(m.$3,
                          style: TextStyle(
                            color: selected ? AppColors.primary : AppColors.textSecondary,
                            fontSize: 10,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                          )),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // Energy (1-10 scale)
            _sectionLabel('Energy Level  $_energy/10'),
            const SizedBox(height: 8),
            Row(
              children: List.generate(10, (i) {
                final active = i < _energy;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _energy = i + 1),
                    child: Container(
                      margin: const EdgeInsets.only(right: 4),
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.rakhiGradient : null,
                        color: active ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('${i + 1}', style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.textHint,
                        )),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 28),

            // Sleep
            _sectionLabel('Sleep Hours  ${_sleep.toStringAsFixed(1)}h'),
            Slider(
              value: _sleep,
              min: 0, max: 12, divisions: 24,
              activeColor: AppColors.primary,
              inactiveColor: AppColors.surface,
              onChanged: (v) => setState(() => _sleep = v),
            ),
            const SizedBox(height: 20),

            // Water
            _sectionLabel('Water Intake  ${_water.toStringAsFixed(1)}L'),
            Slider(
              value: _water,
              min: 0, max: 5, divisions: 10,
              activeColor: const Color(0xFF38BDF8),
              inactiveColor: AppColors.surface,
              onChanged: (v) => setState(() => _water = v),
            ),
            const SizedBox(height: 20),

            // Exercise
            _sectionLabel('Exercise Today'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => setState(() => _exercise = !_exercise),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: _exercise ? AppColors.success.withValues(alpha: 0.15) : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _exercise ? AppColors.success : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Text(_exercise ? '🏃' : '🛋️', style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Text(
                      _exercise ? 'Yes, I exercised today!' : 'No exercise today',
                      style: TextStyle(
                        color: _exercise ? AppColors.success : AppColors.textSecondary,
                        fontSize: 14,
                        fontWeight: _exercise ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      _exercise ? Icons.check_circle : Icons.circle_outlined,
                      color: _exercise ? AppColors.success : AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Notes
            _sectionLabel('Notes (optional)'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.textHint),
              ),
              child: TextField(
                controller: _notesCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'How was your day? Any symptoms or wins to note...',
                  hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
            ],

            const SizedBox(height: 32),
            RakhiButton(text: 'Save Check-in', onTap: _submit, loading: _loading),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(text,
      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600));
  }
}
