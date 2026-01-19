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
    final bubble = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HomeTokens.bubbleRadius),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: HomeTokens.bubblePaddingV,
        horizontal: HomeTokens.bubblePaddingH,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          height: 1.4,
          color: textColor,
        ),
      ),
    );

    // 用户消息：右对齐，有最大宽度限制
    if (isMe) {
      final maxWidth = MediaQuery.sizeOf(context).width * HomeTokens.bubbleMaxWidthFactor;
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: bubble,
        ),
      );
    }

    // AI消息：左对齐，填满可用宽度（减去页面边距后的宽度）
    return Align(
      alignment: Alignment.centerLeft,
      child: bubble,
    );
  }
}
