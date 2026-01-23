import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../home_tokens.dart';

enum ChartInterval { d1, w1, m1, m3, m6 }

extension ChartIntervalTitle on ChartInterval {
  String get title {
    return switch (this) {
      ChartInterval.d1 => '1D',
      ChartInterval.w1 => '1W',
      ChartInterval.m1 => '1M',
      ChartInterval.m3 => '3M',
      ChartInterval.m6 => '6M',
    };
  }
}

class ChartPoint {
  const ChartPoint({required this.timestamp, required this.value});

  final DateTime timestamp;
  final double value;
}

class ChartCard extends StatefulWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.priceText,
    required this.changeText,
    required this.changeColor,
    this.points,
    this.isLoading = false,
    this.onIntervalChange,
    this.initialInterval = ChartInterval.d1,
    this.timezoneName,
  });

  final String title;
  final String priceText;
  final String changeText;
  final Color changeColor;
  final List<ChartPoint>? points;
  final bool isLoading;
  final ValueChanged<ChartInterval>? onIntervalChange;
  final ChartInterval initialInterval;
  final String? timezoneName;

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> {
  ChartInterval _interval = ChartInterval.d1;

  @override
  void initState() {
    super.initState();
    _interval = widget.initialInterval;
  }

  @override
  void didUpdateWidget(covariant ChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialInterval != widget.initialInterval) {
      _interval = widget.initialInterval;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(HomeTokens.chartRadius),
      child: ColoredBox(
        color: HomeTokens.chartCardBg,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12, left: 16, right: 16),
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: HomeTokens.textPrimary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 16, right: 16),
                child: Row(
                  children: [
                    Text(
                      widget.priceText,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: HomeTokens.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        widget.changeText,
                        style: TextStyle(
                          fontSize: 16,
                          color: widget.changeColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 12, right: 12),
                child: SizedBox(
                  height: HomeTokens.chartIntervalHeight,
                  child: Row(
                    children: [
                      for (final interval in ChartInterval.values) ...[
                        Expanded(
                          child: _IntervalButton(
                            title: interval.title,
                            selected: interval == _interval,
                            onTap: () {
                              setState(() {
                                _interval = interval;
                              });
                              widget.onIntervalChange?.call(interval);
                            },
                          ),
                        ),
                        if (interval != ChartInterval.values.last)
                          const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 12, right: 12),
                child: SizedBox(
                  height: HomeTokens.chartHeight,
                  child: _LineChart(
                    points: widget.points,
                    isLoading: widget.isLoading,
                    interval: _interval,
                    timezoneName: widget.timezoneName,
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

class _IntervalButton extends StatelessWidget {
  const _IntervalButton({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? HomeTokens.accent.withAlpha(56) : HomeTokens.buttonUnselectedBg;
    final fg = selected ? Colors.white : HomeTokens.textPrimary;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _LineChart extends StatefulWidget {
  const _LineChart({
    required this.points,
    required this.isLoading,
    required this.interval,
    required this.timezoneName,
  });

  final List<ChartPoint>? points;
  final bool isLoading;
  final ChartInterval interval;
  final String? timezoneName;

  @override
  State<_LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<_LineChart> {
  @override
  void didUpdateWidget(covariant _LineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 当数据变化时会自动重置（fl_chart内部处理）
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    final hasRealData = points != null && points.length >= 2;
    
    // loading 状态
    if (widget.isLoading) {
      return const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    // 无数据时显示空状态文案
    if (!hasRealData) {
      return const Center(
        child: Text(
          'No chart data available.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    // 对齐iOS：使用索引作为X轴值，而非时间戳
    // 这样可以避免非交易时间（周末/夜间）造成的空白
    final spots = _toSpots(points, useEpoch: false);
    final values = points.map((e) => e.value).toList(growable: false);
    final minY = values.reduce((a, b) => a < b ? a : b);
    final maxY = values.reduce((a, b) => a > b ? a : b);
    final spanY = (maxY - minY).abs() < 1e-9 ? 1.0 : (maxY - minY).abs();
    final avg = values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

    final minX = spots.first.x;
    final maxX = spots.last.x;
    final spanX = (maxX - minX).abs() < 1e-9 ? 1.0 : (maxX - minX).abs();
    
    // 对齐iOS：横轴显示4个标签，纵轴显示5个标签
    // 使用精确的interval来控制标签数量
    final xInterval = spanX / 3; // 4个标签: minX, minX+1/3, minX+2/3, maxX
    final yInterval = spanY / 4; // 5个标签: minY, minY+1/4, minY+2/4, minY+3/4, maxY

    // 预先构建线条数据
    final mainLineData = LineChartBarData(
      spots: spots,
      isCurved: false,
      color: const Color(0xFF25A750),
      barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: const Color(0xFF25A750).withValues(alpha: 0.3),
      ),
    );
    
    final avgLineData = avg == null
        ? null
        : LineChartBarData(
            spots: spots.map((s) => FlSpot(s.x, avg)).toList(growable: false),
            isCurved: false,
            color: const Color(0xFF25A750),
            barWidth: 1,
            dashArray: [5, 3],
            dotData: const FlDotData(show: false),
          );
    
    final lineBarsData = [
      mainLineData,
      if (avgLineData != null) avgLineData,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final avgY = avg == null ? null : height * (1 - ((avg - minY) / spanY));
        final avgTop = avgY == null ? null : (avgY - 8).clamp(0.0, height - 16);

        // 使用fl_chart内置的缩放功能
        return Stack(
          fit: StackFit.expand,
          children: [
            LineChart(
              LineChartData(
                minX: minX,
                maxX: maxX,
                minY: minY - spanY * 0.05,
                maxY: maxY + spanY * 0.05,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: yInterval,
                  getDrawingHorizontalLine: (value) => const FlLine(
                    color: Color.fromRGBO(255, 255, 255, 0.08),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      interval: yInterval,
                      getTitlesWidget: (value, meta) {
                        // 避免在边缘显示重复标签
                        if (meta.axisPosition == 0 || meta.axisPosition == meta.max) {
                          return const SizedBox.shrink();
                        }
                        return _AxisText(_formatYAxisLabel(value));
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: xInterval,
                      getTitlesWidget: (value, meta) {
                        // 避免在最边缘显示标签（可能被截断）
                        final relativePos = (value - minX) / spanX;
                        if (relativePos < 0.02 || relativePos > 0.98) {
                          return const SizedBox.shrink();
                        }
                        // X值是索引，需要从points数组获取时间戳
                        final index = value.round();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final epochMillis = points[index].timestamp.millisecondsSinceEpoch;
                        final locale = Localizations.localeOf(context);
                        final text = _formatAxisTime(
                          epochMillis: epochMillis,
                          interval: widget.interval,
                          timezoneName: widget.timezoneName,
                          locale: locale,
                        );
                        return _AxisText(text, fontSize: 11);
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  enabled: true,
                  handleBuiltInTouches: true,
                  // 自定义触摸指示器：只在主价格线显示小圆点，平均线不显示
                  getTouchedSpotIndicator: (barData, spotIndexes) {
                    // 检查是否是主价格线 (通过比较spots来判断)
                    final isMainLine = barData.spots == mainLineData.spots;
                    return spotIndexes.map((index) {
                      if (!isMainLine) {
                        return null; // 平均线不显示圆点
                      }
                      return TouchedSpotIndicatorData(
                        FlLine(color: Colors.transparent), // 不显示垂直线
                        FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) {
                            return FlDotCirclePainter(
                              radius: 2.5,
                              color: const Color(0xFF25A750),
                              strokeWidth: 1,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                      );
                    }).toList();
                  },
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => const Color(0xEE3A3B40),
                    tooltipBorderRadius: BorderRadius.circular(6),
                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    tooltipMargin: 8,
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (touchedSpots) {
                      // 只处理主价格线（barIndex == 0）
                      return touchedSpots.map((spot) {
                        if (spot.barIndex != 0) {
                          return null; // 平均线不显示tooltip
                        }
                        // X值是索引，需要从points数组获取时间戳
                        final index = spot.x.round();
                        final epochMillis = (index >= 0 && index < points.length)
                            ? points[index].timestamp.millisecondsSinceEpoch
                            : 0;
                        final locale = Localizations.localeOf(context);
                        final dt = _formatTooltipTime(
                          epochMillis: epochMillis,
                          interval: widget.interval,
                          timezoneName: widget.timezoneName,
                          locale: locale,
                        );
                        final price = spot.y.toStringAsFixed(2);
                        // 使用TextSpan实现iOS样式：价格14pt白色粗体，时间11pt灰色
                        return LineTooltipItem(
                          '',
                          const TextStyle(), // 基础样式（不使用）
                          children: [
                            TextSpan(
                              text: price,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const TextSpan(text: '\n'),
                            TextSpan(
                              text: dt,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.66),
                                fontSize: 11,
                                fontWeight: FontWeight.normal,
                                height: 1.2,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: lineBarsData,
              ),
              // 启用fl_chart内置的双指缩放（仅水平方向）
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                minScale: 1.0,
                maxScale: 5.0,
              ),
            ),
            if (avgTop != null)
              Positioned(
                right: 0,
                top: avgTop,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25A750).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    avg!.toStringAsFixed(2),
                    style: const TextStyle(
                      color: Color(0xFF25A750),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AxisText extends StatelessWidget {
  const _AxisText(this.text, {this.fontSize = 12});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.6),
        fontSize: fontSize,
      ),
    );
  }
}

/// 格式化Y轴标签（对齐iOS：使用2位小数）
String _formatYAxisLabel(double value) {
  // 对齐iOS: 固定显示2位小数
  return value.toStringAsFixed(2);
}

List<ChartPoint> _placeholderPoints() {
  return List.generate(12, (i) {
    final t = i / 11;
    final y = 0.65 - 0.25 * (t * 2 - 1) * (t * 2 - 1);
    return ChartPoint(timestamp: DateTime.fromMillisecondsSinceEpoch(i), value: y * 100);
  });
}

List<FlSpot> _toSpots(List<ChartPoint> points, {required bool useEpoch}) {
  final spots = <FlSpot>[];
  for (int i = 0; i < points.length; i++) {
    final p = points[i];
    final x = useEpoch ? p.timestamp.toUtc().millisecondsSinceEpoch.toDouble() : i.toDouble();
    spots.add(FlSpot(x, p.value));
  }
  return spots;
}

String _formatAxisTime({
  required int epochMillis,
  required ChartInterval interval,
  required String? timezoneName,
  required Locale locale,
}) {
  final dt = _toExchangeTime(epochMillis: epochMillis, timezoneName: timezoneName);
  final localeStr = '${locale.languageCode}${locale.countryCode != null ? '_${locale.countryCode}' : ''}';
  try {
    switch (interval) {
      case ChartInterval.d1:
        return DateFormat('HH:mm', localeStr).format(dt);
      case ChartInterval.w1:
      case ChartInterval.m1:
        return DateFormat('MMM d', localeStr).format(dt);
      case ChartInterval.m3:
      case ChartInterval.m6:
        return DateFormat('MMM', localeStr).format(dt);
    }
  } catch (_) {
    // 每个locale不是都被intl支持，需要fallback到一个支持的locale
    switch (interval) {
      case ChartInterval.d1:
        return DateFormat('HH:mm', 'en_US').format(dt);
      case ChartInterval.w1:
      case ChartInterval.m1:
        return DateFormat('MMM d', 'en_US').format(dt);
      case ChartInterval.m3:
      case ChartInterval.m6:
        return DateFormat('MMM', 'en_US').format(dt);
    }
  }
}

String _formatTooltipTime({
  required int epochMillis,
  required ChartInterval interval,
  required String? timezoneName,
  required Locale locale,
}) {
  final dt = _toExchangeTime(epochMillis: epochMillis, timezoneName: timezoneName);
  final isMinute = interval == ChartInterval.d1 || interval == ChartInterval.w1;
  // 日期时间戳不需要多语言需求，管故使用固定格式
  return isMinute ? DateFormat('yyyy-MM-dd HH:mm:ss').format(dt) : DateFormat('yyyy-MM-dd').format(dt);
}

DateTime _toExchangeTime({required int epochMillis, required String? timezoneName}) {
  final utc = DateTime.fromMillisecondsSinceEpoch(epochMillis, isUtc: true);
  if (timezoneName == null || timezoneName.trim().isEmpty) {
    return utc.toLocal();
  }
  try {
    final location = tz.getLocation(timezoneName);
    return tz.TZDateTime.from(utc, location);
  } catch (_) {
    return utc.toLocal();
  }
}
