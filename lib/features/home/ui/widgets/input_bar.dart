import 'package:flutter/material.dart';

import '../home_tokens.dart';

/// 聊天输入栏组件
class InputBar extends StatelessWidget {
  const InputBar({
    super.key,
    required this.controller,
    required this.attemptsText,
    required this.disclaimerText,
    required this.placeholder,
    required this.onSend,
    required this.isStreaming,
    required this.onStop,
  });

  final TextEditingController controller;
  final String attemptsText;
  final String disclaimerText;
  final String placeholder;
  final VoidCallback onSend;
  final bool isStreaming;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                attemptsText,
                style: const TextStyle(
                  fontSize: 11,
                  color: HomeTokens.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: HomeTokens.inputHeight,
              decoration: BoxDecoration(
                color: HomeTokens.inputCardBg,
                borderRadius: BorderRadius.circular(HomeTokens.inputRadius),
                border: Border.all(color: HomeTokens.inputBorder, width: HomeTokens.inputBorderWidth),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(HomeTokens.inputRadius),
                child: Stack(
                  children: [
                    // 背景图
                    Positioned.fill(
                      child: Image.asset('assets/images/home_textview_bg.png', fit: BoxFit.cover),
                    ),
                    // 输入框 - 左上角对齐
                    Positioned(
                      top: 16,
                      left: 20,
                      right: 16 + HomeTokens.inputSendW + 12, // 给发送按钮留空间
                      bottom: 16,
                      child: TextField(
                        controller: controller,
                        maxLines: null,
                        minLines: 1,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(
                          fontSize: 16,
                          color: HomeTokens.textPrimary,
                          height: 1.25,
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: placeholder,
                          hintStyle: const TextStyle(
                            fontSize: 16,
                            color: HomeTokens.textTertiary,
                          ),
                        ),
                      ),
                    ),
                    // 发送/停止按钮 - 右下角
                    Positioned(
                      right: 16,
                      bottom: 12,
                      child: GestureDetector(
                        onTap: isStreaming ? onStop : onSend,
                        child: SizedBox(
                          width: HomeTokens.inputSendW,
                          height: HomeTokens.inputSendH,
                          child: Image.asset(
                            isStreaming
                                ? 'assets/images/stop_btn.png'
                                : 'assets/images/home_send_btn.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                disclaimerText,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color.fromRGBO(255, 255, 255, 0.70),
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
