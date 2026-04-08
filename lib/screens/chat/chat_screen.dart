import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/dio_client.dart';
import '../../core/constants/app_endpoints.dart';
import '../../widgets/chat/message_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller       = TextEditingController();
  final _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  int? _sessionId;
  bool _loading  = true;
  bool _sending  = false;
  String? _sessionError;
  bool _generatingPlan = false;
  String? _readyPlanUrl;
  Timer? _pollTimer;

  static const _planKeywords = ['diet plan', 'fitness plan', 'meal plan', 'workout plan', 'consultation'];

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<bool> _startSession() async {
    try {
      final res = await DioClient.instance.post(
        AppEndpoints.startSession,
        data: {'is_first_consultation': false},
      );
      // Guard against HTML error pages returned as 200
      final data = res.data;
      if (data is! Map || data['session'] == null) {
        setState(() { _loading = false; _sessionError = _parseError(data); });
        return false;
      }
      _sessionId = data['session']['id'];

      try {
        final hist = await DioClient.instance.get(
          '${AppEndpoints.chatHistory}/$_sessionId',
        );
        final messages = hist.data['messages'];
        setState(() {
          _messages = messages != null
            ? List<Map<String, dynamic>>.from(messages)
            : [];
          _loading = false;
          _sessionError = null;
        });
      } catch (_) {
        setState(() { _loading = false; _sessionError = null; });
      }
      _scrollToBottom();
      return true;
    } on DioException catch (e) {
      setState(() { _loading = false; _sessionError = _dioError(e); });
      return false;
    } catch (_) {
      setState(() { _loading = false; _sessionError = 'Could not connect to Rakhi.'; });
      return false;
    }
  }

  String _parseError(dynamic data) {
    if (data is Map) return data['message'] as String? ?? 'Something went wrong.';
    return 'Server returned an unexpected response.';
  }

  String _dioError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return 'Session expired. Please log in again.';
    if (status == 403) return 'Access denied. Please contact support.';
    if (status == 500) return 'Server error. Please try again later.';
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) return 'Connection timed out. Check your network.';
    if (e.type == DioExceptionType.connectionError) return 'Cannot reach server. Check your Wi-Fi.';
    final msg = e.response?.data;
    if (msg is Map) return msg['message'] as String? ?? 'Something went wrong.';
    return 'Something went wrong. Please try again.';
  }

  bool _isPlanRequest(String text) {
    final lower = text.toLowerCase();
    return _planKeywords.any((k) => lower.contains(k));
  }

  bool _isPlanResponse(String text) {
    final lower = text.toLowerCase();
    return (lower.contains('plan') && (lower.contains('generat') || lower.contains('creat') || lower.contains('prepar')))
        || lower.contains('pdf')
        || lower.contains('ready in');
  }

  void _startPlanPolling() {
    setState(() { _generatingPlan = true; _readyPlanUrl = null; });
    // First poll after 12 seconds, then every 5s up to 3 more times
    int attempts = 0;
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;
      if (attempts == 1) return; // skip first tick, wait ~10s total (2 ticks × 5s)
      try {
        final res = await DioClient.instance.get(AppEndpoints.userPlans);
        final plans = res.data['plans'] as List?;
        if (plans != null && plans.isNotEmpty) {
          final latest = plans.first as Map<String, dynamic>;
          final url = latest['file_url'] as String?;
          if (url != null && url.isNotEmpty) {
            timer.cancel();
            if (mounted) setState(() { _generatingPlan = false; _readyPlanUrl = url; });
            return;
          }
        }
      } catch (_) {}
      if (attempts >= 4) {
        timer.cancel();
        if (mounted) setState(() => _generatingPlan = false);
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    // If session failed to start, retry once before sending
    if (_sessionId == null) {
      setState(() { _sending = true; _sessionError = null; });
      final ok = await _startSession();
      setState(() => _sending = false);
      if (!ok || _sessionId == null) return; // error shown in empty state
    }

    _controller.clear();
    final isPlanReq = _isPlanRequest(text);
    setState(() {
      _messages.add({
        'role': 'user',
        'message': text,
        'created_at': DateTime.now().toIso8601String(),
      });
      _sending = true;
      _readyPlanUrl = null;
    });
    _scrollToBottom();

    try {
      final res = await DioClient.instance.post(
        AppEndpoints.sendMessage,
        data: {'session_id': _sessionId, 'message': text},
      );
      final reply = res.data['response'] as String? ?? '';
      setState(() {
        _messages.add({
          'role': 'rakhi',
          'message': reply,
          'created_at': DateTime.now().toIso8601String(),
        });
      });
      _scrollToBottom();

      if (isPlanReq || _isPlanResponse(reply)) {
        _startPlanPolling();
      }
    } on DioException catch (e) {
      setState(() => _messages.removeLast());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_dioError(e)),
          backgroundColor: AppColors.error,
        ));
      }
    } catch (_) {
      setState(() => _messages.removeLast());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Failed to send message. Please try again.'),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.rakhiGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite, color: Colors.white, size: 18),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rakhi',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            Row(
              children: [
                Container(
                  width: 7, height: 7,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const Text('Online',
                  style: TextStyle(color: AppColors.success, fontSize: 11)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic, color: AppColors.primary),
            onPressed: () => context.go('/voice'),
          ),
          IconButton(
            icon: const Icon(Icons.show_chart, color: AppColors.textSecondary),
            onPressed: () => context.go('/progress'),
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.textSecondary),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(AppColors.primary),
                  ),
                )
              : _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                    itemCount: _messages.length + (_sending ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i == _messages.length && _sending) {
                        return const TypingIndicator();
                      }
                      final msg = _messages[i];
                      final isUser = msg['role'] == 'user';
                      // Show date separator if first msg or date changed
                      final showDate = i == 0 || _isDifferentDay(
                        _messages[i - 1]['created_at'],
                        msg['created_at'],
                      );
                      return Column(
                        children: [
                          if (showDate) _buildDateSeparator(msg['created_at']),
                          MessageBubble(
                            message: msg['message'],
                            isUser: isUser,
                            time: msg['created_at'],
                          ),
                        ],
                      );
                    },
                  ),
          ),
          if (_generatingPlan) _buildGeneratingBanner(),
          if (_readyPlanUrl != null) _buildPlanReadyBanner(_readyPlanUrl!),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildGeneratingBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 16, height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
          ),
          SizedBox(width: 12),
          Text('Rakhi is generating your plan…',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildPlanReadyBanner(String url) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Text('📄', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text('Your plan is ready!',
              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
          GestureDetector(
            onTap: () => context.go('/plans/pdf?url=${Uri.encodeComponent(url)}'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppColors.rakhiGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text('Download',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasError = _sessionId == null && _sessionError != null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                gradient: AppColors.rakhiGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text("Hi! I'm Rakhi 🌸",
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (hasError) ...[
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_sessionError!,
                        style: const TextStyle(color: AppColors.error, fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () { setState(() { _loading = true; _sessionError = null; }); _startSession(); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: AppColors.rakhiGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('Retry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ] else
              const Text('How can I help you today?',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  bool _isDifferentDay(String? a, String? b) {
    final da = DateTime.tryParse(a ?? '');
    final db = DateTime.tryParse(b ?? '');
    if (da == null || db == null) return false;
    return da.toLocal().day != db.toLocal().day ||
           da.toLocal().month != db.toLocal().month ||
           da.toLocal().year != db.toLocal().year;
  }

  Widget _buildDateSeparator(String? iso) {
    final dt = DateTime.tryParse(iso ?? '')?.toLocal();
    if (dt == null) return const SizedBox.shrink();
    final now = DateTime.now();
    String label;
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      label = 'Today';
    } else if (dt.year == now.year && dt.month == now.month && dt.day == now.day - 1) {
      label = 'Yesterday';
    } else {
      const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      label = '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AppColors.textHint, thickness: 0.4)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label,
              style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
          ),
          const Expanded(child: Divider(color: AppColors.textHint, thickness: 0.4)),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.textHint.withValues(alpha: 0.3), width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: () => context.go('/meal-vision'),
              child: Container(
                width: 42, height: 42,
                margin: const EdgeInsets.only(right: 8, bottom: 1),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.textHint.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: AppColors.primary, size: 19),
              ),
            ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.textHint.withValues(alpha: 0.3)),
                ),
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'Message Rakhi...',
                    hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sending ? null : _sendMessage,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 42, height: 42,
                decoration: BoxDecoration(
                  gradient: _sending ? null : AppColors.rakhiGradient,
                  color: _sending ? AppColors.textHint : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(11),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 19),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
