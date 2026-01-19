import 'package:flutter/material.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';

import '../home_tokens.dart';

/// 数据标签选择组件
class DataTags extends StatelessWidget {
  const DataTags({
    super.key,
    required this.selectedKey,
    required this.onTagSelected,
  });

  final String selectedKey;
  final ValueChanged<String> onTagSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // iOS对齐的标签布局：3行
    final rows = [
      [
        _TagItem(key: 'rsi', label: l10n.homeTagRsi),
        _TagItem(key: 'macd', label: l10n.homeTagMacd),
        _TagItem(key: 'price', label: l10n.homeTagPrice),
        _TagItem(key: 'volume', label: l10n.homeTagVolume),
      ],
      [
        _TagItem(key: 'timer', label: l10n.homeTagTimer),
        _TagItem(key: 'timeOfDay', label: l10n.homeTagTimeOfDay),
        _TagItem(key: 'earnings', label: l10n.homeTagEarnings),
      ],
      [
        _TagItem(key: 'bollingerBands', label: l10n.homeTagBollingerBands),
        _TagItem(key: 'activePattern', label: l10n.homeTagActivePattern),
      ],
    ];

    return Column(
      children: [
        for (int i = 0; i < rows.length; i++) ...[
          _TagRow(
            tags: rows[i],
            selectedKey: selectedKey,
            onTagSelected: onTagSelected,
          ),
          if (i < rows.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _TagItem {
  const _TagItem({required this.key, required this.label});

  final String key;
  final String label;
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.tags,
    required this.selectedKey,
    required this.onTagSelected,
  });

  final List<_TagItem> tags;
  final String selectedKey;
  final ValueChanged<String> onTagSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < tags.length; i++) ...[
          _TagButton(
            item: tags[i],
            isSelected: tags[i].key == selectedKey,
            onTap: () => onTagSelected(tags[i].key),
          ),
          if (i < tags.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _TagButton extends StatelessWidget {
  const _TagButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _TagItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? HomeTokens.accent : HomeTokens.buttonUnselectedBg,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          item.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? Colors.white : HomeTokens.textPrimary,
          ),
        ),
      ),
    );
  }
}
