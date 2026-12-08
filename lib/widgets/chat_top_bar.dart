import 'package:flutter/material.dart';

import 'brand_icons.dart';

/// Top bar with menu button, plan badge pill, and incognito toggle.
class ChatTopBar extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onPlanTap;
  final VoidCallback onIncognitoTap;
  final bool isIncognito;

  const ChatTopBar({
    super.key,
    required this.onMenuTap,
    required this.onPlanTap,
    required this.onIncognitoTap,
    required this.isIncognito,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SquareActionButton(
            tooltip: 'Menu & Riwayat',
            onTap: onMenuTap,
            child: const Icon(
              Icons.menu_rounded,
              size: 20,
              color: Color(0xFF1F1F1F),
            ),
          ),
          Material(
            color: const Color(0xFFEFEFED),
            borderRadius: BorderRadius.circular(11),
            child: InkWell(
              onTap: onPlanTap,
              borderRadius: BorderRadius.circular(11),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2E8B57),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF2B2B2A),
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.1,
                        ),
                        children: [
                          TextSpan(text: 'Inkubator 37,6°C  •  '),
                          TextSpan(
                            text: 'Status',
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              decorationColor: Color(0xFF2B2B2A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _SquareActionButton(
            tooltip: isIncognito ? 'Nonaktifkan chat sementara' : 'Mode chat sementara',
            onTap: onIncognitoTap,
            isActive: isIncognito,
            child: IncognitoIcon(
              size: 20,
              color: isIncognito ? Colors.white : const Color(0xFF1F1F1F),
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareActionButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final String tooltip;
  final bool isActive;

  const _SquareActionButton({
    required this.child,
    required this.onTap,
    required this.tooltip,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive ? const Color(0xFF1F1F1F) : const Color(0xFFEFEFED),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
