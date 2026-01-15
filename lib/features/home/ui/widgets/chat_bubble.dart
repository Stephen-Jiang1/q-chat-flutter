import 'package:flutter/material.dart';

import '../home_tokens.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble.user({
    super.key,
    required this.text,
  })  : isMe = true,
        backgroundColor = HomeTokens.accent,
        textColor = Colors.white;

  const ChatBubble.assistant({
    super.key,
    required this.text,
  })  : isMe = false,
        backgroundColor = HomeTokens.assistantBubbleBg,
        textColor = HomeTokens.textPrimary;

  final String text;
  final bool isMe;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * HomeTokens.bubbleMaxWidthFactor;

    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(HomeTokens.bubbleRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: HomeTokens.bubblePaddingV,
            horizontal: HomeTokens.bubblePaddingH,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              height: 1.25,
              color: textColor,
            ),
          ),
        ),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: isMe
          ? [
              const Spacer(),
              bubble,
            ]
          : [
              bubble,
              const Spacer(),
            ],
    );
  }
}
