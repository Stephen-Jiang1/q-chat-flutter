import 'package:flutter/material.dart';

import '../home_tokens.dart';
import 'animated_collapse.dart';

class TechnicalIndicatorGroup {
  const TechnicalIndicatorGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<TechnicalIndicatorItem> items;
}

class TechnicalIndicatorItem {
  const TechnicalIndicatorItem({
    required this.label,
    required this.valueText,
  });

  final String label;
  final String valueText;
}

class TechnicalIndicatorCard extends StatefulWidget {
  const TechnicalIndicatorCard({
    super.key,
    required this.title,
    required this.timeText,
    required this.groups,
  });

  final String title;
  final String timeText;
  final List<TechnicalIndicatorGroup> groups;

  @override
  State<TechnicalIndicatorCard> createState() => _TechnicalIndicatorCardState();
}

class _TechnicalIndicatorCardState extends State<TechnicalIndicatorCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: HomeTokens.darkCardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: HomeTokens.purpleBorder, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.timeText,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        setState(() {
                          _expanded = !_expanded;
                        });
                      },
                      child: Center(
                        child: AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeInOut,
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 24,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedCollapse(
              expanded: _expanded,
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final group in widget.groups) ...[
                          _IndicatorColumn(group: group),
                          if (group != widget.groups.last) const SizedBox(width: 12),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndicatorColumn extends StatelessWidget {
  const _IndicatorColumn({required this.group});

  final TechnicalIndicatorGroup group;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140, // 对齐iOS: 140pt
      decoration: BoxDecoration(
        color: const Color.fromRGBO(51, 51, 51, 1), // iOS: white 0.2
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 让 Column 根据内容自动调整高度
        crossAxisAlignment: CrossAxisAlignment.center, // 对齐iOS: 内容居中
        children: [
          // 组标题
          Text(
            group.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // 分隔线（对齐 iOS）
          Container(
            height: 1,
            color: Colors.white24,
          ),
          const SizedBox(height: 8),
          // 指标项列表
          for (int i = 0; i < group.items.length; i++) ...[
            _IndicatorItemView(item: group.items[i]),
            if (i < group.items.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

/// 单个指标项视图（对齐 iOS createIndicatorItemView）
class _IndicatorItemView extends StatelessWidget {
  const _IndicatorItemView({required this.item});

  final TechnicalIndicatorItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 指标名称
        Text(
          item.label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        // 指标值
        Text(
          item.valueText,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
