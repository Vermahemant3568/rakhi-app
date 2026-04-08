import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await DioClient.instance.get(AppEndpoints.summary);
      setState(() { _data = res.data; _loading = false; });
    } catch (_) {
      setState(() => _loading = false);
    }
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
          onPressed: () => context.go('/chat'),
        ),
        title: const Text('My Progress', style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: () { setState(() => _loading = true); _load(); },
          ),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStreakCard(),
                  const SizedBox(height: 20),
                  _buildMoodChart(),
                  const SizedBox(height: 20),
                  _buildAverages(),
                  const SizedBox(height: 24),
                  RakhiButton(
                    text: '✅  Daily Check-in',
                    onTap: () async {
                      await context.push('/checkin');
                      _load();
                    },
                  ),
                  const SizedBox(height: 12),
                  RakhiButton(
                    text: '📋  My Plans',
                    outline: true,
                    onTap: () => context.go('/plans'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildStreakCard() {
    final streak = _data?['streak'] ?? {};
    final current = streak['current_streak'] ?? 0;
    final longest = streak['longest_streak'] ?? 0;
    final count = _data?['checkin_count'] ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.rakhiGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
              ),
              Column(
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 32)),
                  Text(
                    '$current',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Current Streak', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            '$current Day${current == 1 ? '' : 's'} in a row!',
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _streakStat('🏆 $longest', 'Personal Best'),
              Container(width: 1, height: 36, color: Colors.white24),
              _streakStat('$count', 'Total Check-ins'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streakStat(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildMoodChart() {
    final last7 = List<Map<String, dynamic>>.from(_data?['last_7_days'] ?? []);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mood — Last 7 Days',
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          last7.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No check-ins yet.\nComplete your first check-in!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.6)),
                ),
              )
            : SizedBox(
                height: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _buildLast7Bars(last7),
                ),
              ),
        ],
      ),
    );
  }

  List<Widget> _buildLast7Bars(List<Map<String, dynamic>> days) {
    // Fill to 7 days
    final filled = List<Map<String, dynamic>?>.filled(7, null);
    for (int i = 0; i < days.length && i < 7; i++) {
      filled[6 - i] = days[i];
    }

    return filled.map((day) {
      final mood = day?['mood'] as String?;
      final height = _moodHeight(mood);
      final color = _moodColor(mood);
      final label = _moodEmoji(mood);
      final dateStr = day != null ? _shortDate(day['checkin_date'] ?? '') : '';

      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 28,
            height: height,
            decoration: BoxDecoration(
              color: day != null ? color : AppColors.card,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 4),
          Text(dateStr, style: const TextStyle(color: AppColors.textHint, fontSize: 9)),
        ],
      );
    }).toList();
  }

  double _moodHeight(String? mood) {
    return switch (mood) {
      'great'   => 60,
      'good'    => 48,
      'okay'    => 36,
      'low'     => 24,
      'bad'     => 14,
      _         => 8,
    };
  }

  Color _moodColor(String? mood) {
    return switch (mood) {
      'great'   => AppColors.success,
      'good'    => AppColors.primary,
      'okay'    => AppColors.warning,
      'low'     => AppColors.accent,
      'bad'     => AppColors.error,
      _         => AppColors.textHint,
    };
  }

  String _moodEmoji(String? mood) {
    return switch (mood) {
      'great'   => '😄',
      'good'    => '😊',
      'okay'    => '😐',
      'low'     => '😔',
      'bad'     => '😢',
      _         => '·',
    };
  }

  String _shortDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    const days = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    return days[dt.weekday - 1];
  }

  Widget _buildAverages() {
    final avg = _data?['averages'] ?? {};
    final mood = avg['mood'] ?? '—';
    final energy = avg['energy'] ?? 0;
    final sleep = avg['sleep'] ?? 0;
    final water = avg['water'] ?? 0;
    final exercise = avg['exercise_days'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Weekly Averages',
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.4,
            children: [
              _avgTile('😊', 'Mood', mood.toString()),
              _avgTile('⚡', 'Energy', '${energy}/10'),
              _avgTile('😴', 'Sleep', '${sleep}h'),
              _avgTile('💧', 'Water', '${water}L'),
              _avgTile('🏃', 'Exercise', '$exercise days'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avgTile(String emoji, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
