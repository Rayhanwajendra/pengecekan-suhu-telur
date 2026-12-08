import 'package:flutter/material.dart';

import '../services/chatbot_service.dart';

/// Floating white composer card matching the design mockup.
class ChatComposer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final bool isSending;
  final BotMatchMode selectedMode;
  final VoidCallback onSend;
  final VoidCallback onAddTap;
  final VoidCallback onMicTap;
  final ValueChanged<BotMatchMode> onModeChanged;

  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.isSending,
    required this.selectedMode,
    required this.onSend,
    required this.onAddTap,
    required this.onMicTap,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE7E7E4), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              focusNode: focusNode,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) {
                if (hasText && !isSending) onSend();
              },
              style: const TextStyle(
                fontSize: 15.5,
                color: Color(0xFF1F1F1F),
                height: 1.35,
              ),
              decoration: const InputDecoration(
                hintText: 'Tanya kondisi suhu telur...',
                hintStyle: TextStyle(
                  color: Color(0xFF9E9E9B),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Material(
                  color: const Color(0xFFF3F3F1),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onAddTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(
                        Icons.add_rounded,
                        size: 20,
                        color: Color(0xFF1F1F1F),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                PopupMenuButton<BotMatchMode>(
                  initialValue: selectedMode,
                  onSelected: onModeChanged,
                  color: Colors.white,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  itemBuilder: (context) => BotMatchMode.values
                      .map(
                        (mode) => PopupMenuItem<BotMatchMode>(
                          value: mode,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    mode.label,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                  if (mode == selectedMode) ...[
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                mode.subtitle,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF767674),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          selectedMode.label,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF2B2B2A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: Color(0xFF4A4A48),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: onMicTap,
                  tooltip: 'Input suara',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.mic_none_rounded,
                    size: 21,
                    color: Color(0xFF2B2B2A),
                  ),
                ),
                const SizedBox(width: 4),
                Material(
                  color: const Color(0xFF1C1C1C),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: isSending
                        ? null
                        : (hasText ? onSend : onAddTap),
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          hasText
                              ? Icons.arrow_upward_rounded
                              : Icons.graphic_eq_rounded,
                          key: ValueKey(hasText),
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
