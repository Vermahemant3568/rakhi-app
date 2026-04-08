import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class MessageBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String? time;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: 6,
        left: isUser ? 48 : 0,
        right: isUser ? 0 : 48,
      ),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) _RakhiAvatar(),
          if (!isUser) const SizedBox(width: 8),
          Flexible(child: _Bubble(message: message, isUser: isUser, time: time)),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _RakhiAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32, height: 32,
      decoration: const BoxDecoration(
        gradient: AppColors.rakhiGradient,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.favorite, color: Colors.white, size: 14),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final String? time;

  const _Bubble({required this.message, required this.isUser, this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: isUser ? AppColors.rakhiGradient : null,
            color: isUser ? null : AppColors.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isUser ? 18 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 18),
            ),
            boxShadow: [
              BoxShadow(
                color: isUser
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: isUser
              ? Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                )
              : _RakhiMessageBody(message: message),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (time != null)
              Text(
                _formatTime(time!),
                style: const TextStyle(color: AppColors.textHint, fontSize: 10),
              ),
            if (isUser) ...[
              const SizedBox(width: 3),
              const Icon(Icons.done_all, size: 13, color: AppColors.primary),
            ],
          ],
        ),
      ],
    );
  }

  String _formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    final local = dt.toLocal();
    final h = local.hour > 12 ? local.hour - 12 : local.hour == 0 ? 12 : local.hour;
    final m = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}

/// Parses and renders Rakhi's message in a human-friendly format.
class _RakhiMessageBody extends StatelessWidget {
  final String message;
  const _RakhiMessageBody({required this.message});

  @override
  Widget build(BuildContext context) {
    final blocks = _parseBlocks(message);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: blocks.map((b) => _buildBlock(b)).toList(),
    );
  }

  Widget _buildBlock(_Block b) {
    switch (b.type) {
      case _BlockType.bullet:
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 5, right: 8),
                child: Container(
                  width: 5, height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(child: _styledText(b.text)),
            ],
          ),
        );
      case _BlockType.numbered:
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 0, right: 8),
                child: Text(
                  '${b.number}.',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(child: _styledText(b.text)),
            ],
          ),
        );
      case _BlockType.heading:
        return Padding(
          padding: const EdgeInsets.only(bottom: 6, top: 4),
          child: Text(
            b.text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.4,
            ),
          ),
        );
      case _BlockType.divider:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Divider(
            color: AppColors.textHint.withValues(alpha: 0.4),
            thickness: 0.5,
          ),
        );
      case _BlockType.paragraph:
      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _styledText(b.text),
        );
    }
  }

  /// Renders inline **bold** and *italic* markdown.
  Widget _styledText(String raw) {
    final spans = <InlineSpan>[];
    // Pattern: **bold**, *italic*, or plain text
    final regex = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|([^*]+)');
    for (final m in regex.allMatches(raw)) {
      if (m.group(1) != null) {
        spans.add(TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ));
      } else if (m.group(2) != null) {
        spans.add(TextSpan(
          text: m.group(2),
          style: const TextStyle(fontStyle: FontStyle.italic, color: AppColors.textPrimary),
        ));
      } else {
        spans.add(TextSpan(
          text: m.group(3),
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.5),
        ));
      }
    }
    return Text.rich(
      TextSpan(children: spans),
      style: const TextStyle(fontSize: 14, height: 1.5),
    );
  }

  List<_Block> _parseBlocks(String text) {
    final blocks = <_Block>[];
    // Normalise line endings
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    int numberedCounter = 0;

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;

      // Horizontal rule
      if (RegExp(r'^[-*_]{3,}$').hasMatch(line)) {
        blocks.add(_Block(_BlockType.divider, ''));
        numberedCounter = 0;
        continue;
      }

      // Heading: ### or ## or #
      final headingMatch = RegExp(r'^#{1,3}\s+(.+)$').firstMatch(line);
      if (headingMatch != null) {
        blocks.add(_Block(_BlockType.heading, headingMatch.group(1)!.trim()));
        numberedCounter = 0;
        continue;
      }

      // Bullet: - item or • item or * item
      final bulletMatch = RegExp(r'^[-•*]\s+(.+)$').firstMatch(line);
      if (bulletMatch != null) {
        blocks.add(_Block(_BlockType.bullet, bulletMatch.group(1)!.trim()));
        numberedCounter = 0;
        continue;
      }

      // Numbered list: 1. item
      final numMatch = RegExp(r'^(\d+)\.\s+(.+)$').firstMatch(line);
      if (numMatch != null) {
        numberedCounter++;
        blocks.add(_Block(_BlockType.numbered, numMatch.group(2)!.trim(), number: numberedCounter));
        continue;
      }

      // Plain paragraph — split on '. ' to break long sentences into shorter chunks
      numberedCounter = 0;
      final sentences = _splitSentences(line);
      for (final s in sentences) {
        if (s.trim().isNotEmpty) blocks.add(_Block(_BlockType.paragraph, s.trim()));
      }
    }
    return blocks;
  }

  /// Splits a long paragraph into sentence-sized chunks (max ~120 chars each).
  List<String> _splitSentences(String text) {
    if (text.length <= 120) return [text];
    final parts = <String>[];
    final sentenceRegex = RegExp(r'[^.!?]*[.!?]+(?:\s|$)');
    final matches = sentenceRegex.allMatches(text);
    if (matches.isEmpty) return [text];
    String buffer = '';
    for (final m in matches) {
      buffer += m.group(0)!;
      if (buffer.length >= 80) {
        parts.add(buffer.trim());
        buffer = '';
      }
    }
    if (buffer.trim().isNotEmpty) parts.add(buffer.trim());
    return parts.isEmpty ? [text] : parts;
  }
}

enum _BlockType { paragraph, bullet, numbered, heading, divider }

class _Block {
  final _BlockType type;
  final String text;
  final int number;
  const _Block(this.type, this.text, {this.number = 0});
}

/// Animated typing indicator — three dots bouncing in sequence.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) => AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    ));
    _animations = _controllers.map((c) =>
      Tween<double>(begin: 0, end: -6).animate(
        CurvedAnimation(parent: c, curve: Curves.easeInOut),
      ),
    ).toList();

    // Stagger each dot by 150ms
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Rakhi avatar
          Container(
            width: 32, height: 32,
            decoration: const BoxDecoration(
              gradient: AppColors.rakhiGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.favorite, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Rakhi is typing',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(width: 8),
                ...List.generate(3, (i) => AnimatedBuilder(
                  animation: _animations[i],
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, _animations[i].value),
                    child: Container(
                      width: 6, height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
