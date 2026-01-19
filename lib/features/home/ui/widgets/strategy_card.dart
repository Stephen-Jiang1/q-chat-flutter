import 'package:flutter/material.dart';

import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../home_tokens.dart';

/// 条件数据，包含显示文本和 action 类型
class StrategyConditionData {
  const StrategyConditionData({
    required this.text,
    this.actionKey,
    this.actionLabel,
  });

  final String text;
  final String? actionKey;
  final String? actionLabel;

  bool get isBuy => (actionKey ?? '').toLowerCase() == 'buy';
  bool get isSell => (actionKey ?? '').toLowerCase() == 'sell';
}

class StrategyCard extends StatelessWidget {
  const StrategyCard({
    super.key,
    required this.quantity,
    required this.symbol,
    required this.conditionsWithAction,
    required this.footerText,
    this.onLiveTrade,
    this.onPaperTrade,
    this.onQuickTest,
    this.onEdit,
  });

  final int quantity;
  final String symbol;
  final List<StrategyConditionData> conditionsWithAction;
  final String footerText;

  final VoidCallback? onLiveTrade;
  final VoidCallback? onPaperTrade;
  final VoidCallback? onQuickTest;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: HomeTokens.darkCardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HomeTokens.purpleBorder, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.view_in_ar, size: 24, color: HomeTokens.purpleBorder),
                  const SizedBox(width: 8),
                  _SharesPill(text: l10n.strategySharesOnlyFormat(quantity)),
                  const SizedBox(width: 8),
                  Text(
                    symbol,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 12),
              for (final c in conditionsWithAction) ...[
                _ConditionCard(condition: c),
                const SizedBox(height: 8),
              ],
              Text(
                footerText,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color.fromRGBO(150, 150, 150, 1),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 32,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _ActionButton(
                        title: l10n.strategyActionLiveTrade,
                        enabled: onLiveTrade != null,
                        onPressed: onLiveTrade,
                        disabledBackground: Colors.grey.shade800,
                        disabledForeground: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(title: l10n.strategyActionPaperTrade, onPressed: onPaperTrade),
                      const SizedBox(width: 8),
                      _ActionButton(title: l10n.strategyActionQuickTest, onPressed: onQuickTest),
                      const SizedBox(width: 8),
                      _ActionButton(title: l10n.strategyActionEdit, onPressed: onEdit),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharesPill extends StatelessWidget {
  const _SharesPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      constraints: const BoxConstraints(minWidth: 80),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: HomeTokens.accent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  const _ConditionCard({required this.condition});

  final StrategyConditionData condition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // 对齐iOS StrategyConditionCardView: 外层容器 (白色0.07背景 + 圆角12 + 边框)
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.07), // iOS: white 0.07
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color.fromRGBO(255, 255, 255, 0.10),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Buy/Sell badge
          if (condition.isBuy || condition.isSell)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ActionBadge(
                isBuy: condition.isBuy,
                label: condition.isBuy ? l10n.conditionBadgeBuy : l10n.conditionBadgeSell,
              ),
            ),
          // 内层条件文本容器 (对齐iOS: white 0.18 背景 + 圆角8)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(255, 255, 255, 0.18), // iOS: white 0.18
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(14),
            child: Text(
              condition.text,
              style: const TextStyle(
                fontSize: 13,
                color: Color.fromRGBO(217, 217, 217, 1), // iOS: white 0.85
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 买入/卖出标签 badge
class _ActionBadge extends StatelessWidget {
  const _ActionBadge({
    required this.isBuy,
    required this.label,
  });

  final bool isBuy;
  final String label;

  @override
  Widget build(BuildContext context) {
    // iOS: 买入用 systemGreen，卖出用 systemRed
    final backgroundColor = isBuy
        ? const Color.fromRGBO(52, 199, 89, 1) // iOS systemGreen
        : const Color.fromRGBO(255, 59, 48, 1); // iOS systemRed
    final arrowIcon = isBuy ? '←' : '→';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            arrowIcon,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.title,
    required this.onPressed,
    this.enabled = true,
    this.disabledBackground,
    this.disabledForeground,
  });

  final String title;
  final VoidCallback? onPressed;
  final bool enabled;
  final Color? disabledBackground;
  final Color? disabledForeground;

  @override
  Widget build(BuildContext context) {
    final isEnabled = enabled && onPressed != null;

    return SizedBox(
      height: 32,
      child: TextButton(
        onPressed: isEnabled ? onPressed : null,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          foregroundColor: isEnabled ? Colors.white : (disabledForeground ?? Colors.white54),
          backgroundColor: isEnabled ? Colors.transparent : (disabledBackground ?? Colors.transparent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: const BorderSide(color: Colors.white, width: 1),
          ),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        child: Text(title),
      ),
    );
  }
}
