import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  List<Map<String, dynamic>> _plans = [];
  bool _loading = true;
  String? _error;
  final Set<int> _downloading = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await DioClient.instance.get(AppEndpoints.userPlans);
      final data = res.data;
      setState(() {
        _plans = data['plans'] != null
          ? List<Map<String, dynamic>>.from(data['plans'])
          : [];
        _loading = false;
      });
    } catch (_) {
      setState(() { _error = 'Failed to load plans.'; _loading = false; });
    }
  }

  Future<void> _downloadAndOpen(Map<String, dynamic> plan) async {
    final id = plan['id'] as int?;
    String? url = plan['file_url'] as String?;

    if (id != null && url == null) {
      setState(() => _downloading.add(id));
      try {
        final res = await DioClient.instance.get('${AppEndpoints.userPlans}/$id/download');
        url = res.data['file_url'] as String?;
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to get download link.')));
        }
      } finally {
        setState(() => _downloading.remove(id));
      }
    }

    if (url != null && mounted) {
      context.go('/plans/pdf?url=${Uri.encodeComponent(url)}');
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
          onPressed: () => context.go('/progress'),
        ),
        title: const Text('My Plans', style: TextStyle(color: Colors.white, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
        : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error!, style: const TextStyle(color: AppColors.error)),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _load,
                    child: const Text('Retry', style: TextStyle(color: AppColors.primary)),
                  ),
                ],
              ),
            )
          : _plans.isEmpty
            ? _buildEmptyState()
            : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _load,
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _plans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) => _buildPlanCard(_plans[i]),
                ),
              ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 100, height: 100,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.description_outlined, color: AppColors.primary, size: 48),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Plans Yet',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Your personalized diet and fitness plans will appear here once Rakhi generates them for you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.6),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Text('💬', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ask Rakhi "Give me a diet plan" in the chat to get started!',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => context.go('/chat'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.rakhiGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('Go to Chat',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final id = plan['id'] as int?;
    final type = plan['plan_type'] as String? ?? 'plan';
    final generatedAt = plan['generated_at'] as String? ?? '';
    final fileUrl = plan['file_url'] as String?;
    final coachName = (plan['coach'] as Map<String, dynamic>?)?['name'] as String?;
    final isDownloading = id != null && _downloading.contains(id);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.textHint.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              gradient: AppColors.rakhiGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(child: Text(_planEmoji(type), style: const TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_planTitle(type),
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(_formatDate(generatedAt),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                if (coachName != null) ...[
                  const SizedBox(height: 2),
                  Text('by $coachName',
                    style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
                ],
              ],
            ),
          ),
          if (fileUrl != null || id != null)
            GestureDetector(
              onTap: isDownloading ? null : () => _downloadAndOpen(plan),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                ),
                child: isDownloading
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary))
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.picture_as_pdf, color: AppColors.primary, size: 16),
                        SizedBox(width: 4),
                        Text('View',
                          style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                      ],
                    ),
              ),
            ),
        ],
      ),
    );
  }

  String _planTitle(String type) {
    return switch (type) {
      'diet'         => 'Personalized Diet Plan',
      'fitness'      => 'Fitness Plan',
      'consultation' => 'Consultation Plan',
      _              => 'Health Plan',
    };
  }

  String _planEmoji(String type) {
    return switch (type) {
      'diet'         => '🥗',
      'fitness'      => '💪',
      'consultation' => '📋',
      _              => '📝',
    };
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}
