import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/chat_entry.dart';
import 'brand_icons.dart';

/// Displays either the minimalist welcome view or the active conversation stream.
class ChatMessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final bool isTyping;
  final bool isIncognito;
  final String userName;
  final String? loadError;
  final ValueChanged<String>? onQuickPrompt;

  const ChatMessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    required this.isTyping,
    required this.isIncognito,
    required this.userName,
    this.loadError,
    this.onQuickPrompt,
  });

  String _greetingByTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    if (loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            loadError!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFB3261E), fontSize: 14),
          ),
        ),
      );
    }

    if (messages.isEmpty && !isTyping) {
      final greeting = '${_greetingByTime()}, $userName';
      const quickSamples = [
        'cek suhu telur',
        'cek suhu inkubator',
        'suhu penyimpanan telur biar awet',
        'status alarm suhu telur',
      ];

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandRibbonLogo(size: 46),
              const SizedBox(height: 16),
              Text(
                greeting,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1E1E1D),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pemantauan Suhu Telur & Inkubator',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF70706D),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _SensorSummaryTile(
                      label: 'Inkubator',
                      value: '37,6°C',
                      detail: 'Kelembapan 58% • Ideal',
                      onTap: () => onQuickPrompt?.call('cek suhu inkubator'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SensorSummaryTile(
                      label: 'Penyimpanan',
                      value: '14°C',
                      detail: 'Jangka pendek • Siaga',
                      onTap: () =>
                          onQuickPrompt?.call('cek suhu penyimpanan telur'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: quickSamples
                    .map(
                      (prompt) => ActionChip(
                        label: Text(prompt),
                        backgroundColor: const Color(0xFFEFEFED),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        labelStyle: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF2B2B2A),
                        ),
                        onPressed: () => onQuickPrompt?.call(prompt),
                      ),
                    )
                    .toList(),
              ),
              if (isIncognito) ...[
                const SizedBox(height: 12),
                const Text(
                  'Temporary chat active • History won’t be saved',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7B7B78),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final itemCount = messages.length + (isTyping ? 1 : 0);

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (isTyping && index == messages.length) {
          return const _TypingIndicator();
        }

        final message = messages[index];
        if (message.isUser) {
          return _UserBubble(message: message);
        }
        return _BotResponseBlock(message: message);
      },
    );
  }
}

class _SensorSummaryTile extends StatelessWidget {
  final String label;
  final String value;
  final String detail;
  final VoidCallback onTap;

  const _SensorSummaryTile({
    required this.label,
    required this.value,
    required this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE7E7E4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF70706D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F1F1F),
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF7B7B78),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  final ChatMessage message;

  const _UserBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.78),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFEDEDEB),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                message.text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Color(0xFF1F1F1F),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BotResponseBlock extends StatelessWidget {
  final ChatMessage message;

  const _BotResponseBlock({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 12, right: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            message.text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.48,
              color: Color(0xFF1F1F1F),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: message.text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Jawaban disalin'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 15,
                    color: Color(0xFFA0A09D),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final phase = (_controller.value - i * 0.2) % 1.0;
              final opacity = 0.25 +
                  0.75 * (1.0 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1F1F1F),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
