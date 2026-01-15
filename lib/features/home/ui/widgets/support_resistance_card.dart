import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../home_tokens.dart';
import 'package:q_chat_flutter/l10n/app_localizations.dart';
import 'animated_collapse.dart';

class SupportResistanceLevel {
  const SupportResistanceLevel({
    required this.level,
    required this.value,
  });

  final int level;
  final double value;
}

class SupportResistanceData {
  const SupportResistanceData({
    required this.stock,
    required this.datetime,
    required this.definition,
    required this.supportLevels,
    required this.resistanceLevels,
  });

  final String stock;
  final String datetime;
  final String definition;
  final List<SupportResistanceLevel> supportLevels;
  final List<SupportResistanceLevel> resistanceLevels;

  SupportResistanceData copyWith({
    String? stock,
    String? datetime,
    String? definition,
    List<SupportResistanceLevel>? supportLevels,
    List<SupportResistanceLevel>? resistanceLevels,
  }) {
    return SupportResistanceData(
      stock: stock ?? this.stock,
      datetime: datetime ?? this.datetime,
      definition: definition ?? this.definition,
      supportLevels: supportLevels ?? this.supportLevels,
      resistanceLevels: resistanceLevels ?? this.resistanceLevels,
    );
  }
}

class SupportResistanceCard extends StatefulWidget {
  const SupportResistanceCard({
    super.key,
    required this.data,
  });

  final SupportResistanceData data;

  @override
  State<SupportResistanceCard> createState() => _SupportResistanceCardState();
}

class _SupportResistanceCardState extends State<SupportResistanceCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final title = l10n.supportResistanceTitle(widget.data.stock);
    final timeText = _formatSupportResistanceTimestamp(widget.data.datetime);

    final defaultDef = '${l10n.supportResistanceDefinitionSupport}\n${l10n.supportResistanceDefinitionResistance}';
    final defText = widget.data.definition.trim().isEmpty ? defaultDef : widget.data.definition;

    final resistance = [...widget.data.resistanceLevels]..sort((a, b) => a.level.compareTo(b.level));
    final support = [...widget.data.supportLevels]..sort((a, b) => a.level.compareTo(b.level));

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
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeText,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info, size: 16, color: HomeTokens.accent),
                        const SizedBox(width: 8),
                        Text(
                          '${l10n.supportResistanceDefinitionLabel} :',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color.fromRGBO(230, 230, 230, 1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      defText,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white60,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 172,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                for (final lvl in resistance) ...[
                                  _LevelCard(
                                    value: lvl.value,
                                    label: l10n.supportResistanceResistanceLevel(lvl.level),
                                  ),
                                  if (lvl != resistance.last) const SizedBox(width: 12),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                for (final lvl in support) ...[
                                  _LevelCard(
                                    value: lvl.value,
                                    label: l10n.supportResistanceSupportLevel(lvl.level),
                                  ),
                                  if (lvl != support.last) const SizedBox(width: 12),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.value,
    required this.label,
  });

  final double value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFF262626),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            r'$' + value.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

String _formatSupportResistanceTimestamp(String timestamp) {
  final dt = DateTime.tryParse(timestamp);
  if (dt == null) return timestamp;

  final utc = dt.isUtc ? dt : dt.toUtc();
  final eastern = _toUsEastern(utc);

  final base = DateFormat("MMM d, yyyy HH:mm:ss '(US Eastern Time)'").format(eastern);
  final day = eastern.day;
  final suffix = switch (day) {
    1 || 21 || 31 => 'st',
    2 || 22 => 'nd',
    3 || 23 => 'rd',
    _ => 'th',
  };

  // Replace first standalone occurrence of the day number.
  return base.replaceFirst(RegExp('\\b$day\\b'), '$day$suffix');
}

DateTime _toUsEastern(DateTime utc) {
  // DST rules for US Eastern: second Sunday in March 2:00 local (EST) -> 07:00 UTC,
  // first Sunday in Nov 2:00 local (EDT) -> 06:00 UTC.
  final year = utc.year;

  final dstStartLocalDate = _nthWeekdayOfMonth(year: year, month: 3, weekday: DateTime.sunday, n: 2);
  final dstEndLocalDate = _nthWeekdayOfMonth(year: year, month: 11, weekday: DateTime.sunday, n: 1);

  final dstStartUtc = DateTime.utc(year, 3, dstStartLocalDate.day, 7, 0, 0);
  final dstEndUtc = DateTime.utc(year, 11, dstEndLocalDate.day, 6, 0, 0);

  final isDst = !utc.isBefore(dstStartUtc) && utc.isBefore(dstEndUtc);
  final offsetHours = isDst ? -4 : -5;
  return utc.add(Duration(hours: offsetHours));
}

DateTime _nthWeekdayOfMonth({
  required int year,
  required int month,
  required int weekday,
  required int n,
}) {
  // weekday uses DateTime constants (Mon=1..Sun=7).
  var date = DateTime.utc(year, month, 1);
  final delta = (weekday - date.weekday + 7) % 7;
  date = date.add(Duration(days: delta + (n - 1) * 7));
  return date;
}
