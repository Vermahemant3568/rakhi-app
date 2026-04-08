import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../../widgets/common/rakhi_button.dart';

final languagesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final res = await DioClient.instance.get(AppEndpoints.languages);
  final data = res.data;
  if (data is Map && data['languages'] != null) {
    return List<Map<String, dynamic>>.from(data['languages']);
  }
  return List<Map<String, dynamic>>.from(data);
});

final selectedLanguageProvider = StateProvider<Map<String, dynamic>?>((ref) => null);

class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key});

  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    final selected = ref.read(selectedLanguageProvider);
    if (selected == null) return;
    setState(() { _saving = true; _error = null; });
    try {
      await DioClient.instance.post(
        AppEndpoints.saveLanguage,
        data: {'language_id': selected['id']},
      );
      if (mounted) context.go('/basic-info');
    } catch (e) {
      setState(() => _error = 'Failed to save. Please try again.');
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languagesAsync = ref.watch(languagesProvider);
    final selected = ref.watch(selectedLanguageProvider);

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
                onTap: () => context.go('/intro'),
                child: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              const Text(
                'Choose your\nlanguage',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.3),
              ),
              const SizedBox(height: 8),
              const Text(
                'Select the language you\'re most comfortable with',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: languagesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (e, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Failed to load languages', style: TextStyle(color: AppColors.error)),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => ref.invalidate(languagesProvider),
                          child: const Text('Retry', style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    ),
                  ),
                  data: (languages) => ListView.separated(
                    itemCount: languages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final lang = languages[i];
                      final isSelected = selected?['id'] == lang['id'];
                      return GestureDetector(
                        onTap: () => ref.read(selectedLanguageProvider.notifier).state = lang,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(lang['name'] ?? '',
                                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                                    if (lang['native_name'] != null && lang['native_name'].toString().isNotEmpty)
                                      Text(lang['native_name'],
                                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle, color: AppColors.primary),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
              ],
              const SizedBox(height: 16),
              RakhiButton(
                text: 'Continue',
                onTap: selected == null ? null : _save,
                loading: _saving,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
