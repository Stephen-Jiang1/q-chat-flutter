import 'package:flutter/material.dart';

import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../home_tokens.dart';

class StrategyCard extends StatelessWidget {
  const StrategyCard({
    super.key,
    required this.quantity,
    required this.symbol,
    required this.conditions,
    required this.footerText,
    this.onLiveTrade,
    this.onPaperTrade,
    this.onQuickTest,
    this.onEdit,
  });

  final int quantity;
  final String symbol;
  final List<String> conditions;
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
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 16),
              for (final c in conditions) ...[
                _ConditionRow(text: c),
                const SizedBox(height: 8),
              ],
              Text(
                footerText,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 16),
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

class _ConditionRow extends StatelessWidget {
  const _ConditionRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.white,
        ),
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
