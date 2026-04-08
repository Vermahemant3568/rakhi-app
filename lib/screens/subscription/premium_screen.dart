import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/common/rakhi_button.dart';

final plansProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final res = await DioClient.instance.get(AppEndpoints.subscriptionPlans);
  final data = res.data;
  if (data is Map && data['plans'] != null) {
    return List<Map<String, dynamic>>.from(data['plans']);
  }
  return List<Map<String, dynamic>>.from(data);
});

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  int _selectedIndex = 0;
  bool _loading = false;
  String? _error;

  Future<void> _subscribe(List<Map<String, dynamic>> plans) async {
    final plan = plans[_selectedIndex];
    setState(() { _loading = true; _error = null; });
    try {
      await DioClient.instance.post(
        AppEndpoints.createOrder,
        data: {'plan_id': plan['id']},
      );
      // Razorpay integration would open here
      // For now navigate to success
      if (mounted) context.go('/payment-success');
    } catch (e) {
      setState(() => _error = 'Payment failed. Please try again.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(plansProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
        ),
        title: const Text('Premium Plans', style: TextStyle(color: Colors.white)),
      ),
      body: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Failed to load plans', style: TextStyle(color: AppColors.error)),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(plansProvider),
                child: const Text('Retry', style: TextStyle(color: AppColors.primary)),
              ),
            ],
          ),
        ),
        data: (plans) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: plans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final plan = plans[i];
                    final selected = _selectedIndex == i;
                    final days = plan['duration_days'] as int? ?? 30;
                    final durationLabel = days >= 365 ? 'year' : days >= 90 ? '3 months' : 'month';
                    final features = List<String>.from(plan['features'] ?? []);
                    final discounted = plan['discounted_price'];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedIndex = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: selected ? AppColors.rakhiGradient : null,
                          color: selected ? null : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected ? Colors.transparent : AppColors.textHint,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    plan['name'] ?? '',
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (discounted != null)
                                      Text(
                                        '₹${plan['price']}',
                                        style: TextStyle(
                                          color: selected ? Colors.white54 : AppColors.textHint,
                                          fontSize: 12,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                    Text(
                                      '₹${discounted ?? plan['price']}',
                                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      '/$durationLabel',
                                      style: TextStyle(
                                        color: selected ? Colors.white70 : AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (features.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              ...features.take(3).map((f) => Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle, size: 14,
                                      color: selected ? Colors.white70 : AppColors.primary),
                                    const SizedBox(width: 6),
                                    Expanded(child: Text(f,
                                      style: TextStyle(
                                        color: selected ? Colors.white70 : AppColors.textSecondary,
                                        fontSize: 12,
                                      ))),
                                  ],
                                ),
                              )),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ],
              const SizedBox(height: 16),
              RakhiButton(
                text: 'Subscribe Now',
                onTap: plans.isEmpty ? null : () => _subscribe(plans),
                loading: _loading,
              ),
              const SizedBox(height: 12),
              RakhiButton(
                text: 'Start Free Trial Instead',
                outline: true,
                onTap: () => context.go('/trial'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
