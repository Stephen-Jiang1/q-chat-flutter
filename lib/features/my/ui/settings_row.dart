import 'package:flutter/material.dart';

/// 设置行数据模型
class SettingsRowData {
  final IconData icon;
  final String title;
  final String? value;
  final bool showsArrow;
  final VoidCallback? onTap;

  const SettingsRowData({
    required this.icon,
    required this.title,
    this.value,
    this.showsArrow = true,
    this.onTap,
  });
}

/// 设置行组件 - 对齐 iOS SettingsRowCell
class SettingsRow extends StatelessWidget {
  final SettingsRowData data;
  final bool isFirst;
  final bool isLast;

  const SettingsRow({
    super.key,
    required this.data,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: data.onTap,
        borderRadius: BorderRadius.vertical(
          top: isFirst ? const Radius.circular(16) : Radius.zero,
          bottom: isLast ? const Radius.circular(16) : Radius.zero,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Icon
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  data.icon,
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 12),
              // Title
              Expanded(
                child: Text(
                  data.title,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
              // Value
              if (data.value != null) ...[
                Text(
                  data.value!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              // Arrow
              if (data.showsArrow)
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
