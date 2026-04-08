import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';
import '../../widgets/common/rakhi_loader.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  List<dynamic> _goals = [];
  final Set<int> _selected = {};
  bool _loading = true;
  bool _saving = false;

  final _icons = {
    'lose-weight': '⚖️',       'build-muscle': '💪',
    'manage-diabetes': '🩺',   'improve-sleep': '😴',
    'reduce-stress': '🌿',     'eat-healthier': '🥗',
    'manage-pcos': '🌸',       'thyroid-management': '🦋',
    'boost-energy': '⚡',      'pregnancy-wellness': '🤰',
    'postpartum-recovery': '👶', 'build-healthy-habits': '✅',
    'improve-mental-health': '🧠',
  };

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    try {
      final res = await DioClient.instance.get(AppEndpoints.goals);
      setState(() {
        _goals = res.data['goals'];
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveGoals() async {
    if (_selected.isEmpty) return;
    setState(() => _saving = true);
    try {
      await DioClient.instance.post(
        AppEndpoints.saveGoals,
        data: {'goal_ids': _selected.toList()},
      );
      if (mounted) context.go('/notifications');
    } finally {
      setState(() => _saving = false);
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
              const Text(
                'What are your\nhealth goals?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select all that apply',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 24),
              _loading
                ? const Expanded(child: RakhiLoader())
                : Expanded(
                    child: GridView.builder(
                      gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.6,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                      itemCount: _goals.length,
                      itemBuilder: (ctx, i) {
                        final goal = _goals[i];
                        final id = goal['id'] as int;
                        final selected = _selected.contains(id);
                        final icon = _icons[goal['slug']] ?? '🎯';

                        return GestureDetector(
                          onTap: () => setState(() {
                            selected
                              ? _selected.remove(id)
                              : _selected.add(id);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              gradient: selected ? AppColors.rakhiGradient : null,
                              color: selected ? null : AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                  ? Colors.transparent
                                  : AppColors.textHint,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(icon, style: const TextStyle(fontSize: 24)),
                                const SizedBox(height: 6),
                                Text(
                                  goal['name'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              const SizedBox(height: 16),
              if (_selected.isNotEmpty)
                Text(
                  '${_selected.length} goal(s) selected',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              const SizedBox(height: 16),
              RakhiButton(
                text: 'Continue',
                onTap: _selected.isEmpty ? null : _saveGoals,
                loading: _saving,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
