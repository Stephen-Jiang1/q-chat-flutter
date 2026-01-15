import 'package:flutter/material.dart';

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

class ChartCard extends StatefulWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.priceText,
    required this.changeText,
    required this.changeColor,
    this.values,
    this.isLoading = false,
    this.onIntervalChange,
  });

  final String title;
  final String priceText;
  final String changeText;
  final Color changeColor;
  final List<double>? values;
  final bool isLoading;
  final ValueChanged<ChartInterval>? onIntervalChange;

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> {
  ChartInterval _interval = ChartInterval.d1;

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
                    fontSize: 20,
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
                  child: _LineChart(values: widget.values, isLoading: widget.isLoading),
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

class _LineChart extends StatelessWidget {
  const _LineChart({required this.values, required this.isLoading});

  final List<double>? values;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _LineChartPainter(values: values),
          child: const SizedBox.expand(),
        ),
        if (isLoading)
          const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({required this.values});

  final List<double>? values;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color.fromRGBO(255, 255, 255, 0.08)
      ..strokeWidth = 1;

    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF25A750)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = const Color(0xFF25A750).withAlpha(77)
      ..style = PaintingStyle.fill;

    final series = values;
    if (series == null || series.length < 2) {
      // Fallback to a deterministic placeholder curve.
      final path = Path();
      for (int i = 0; i < 12; i++) {
        final t = i / 11;
        final x = size.width * t;
        final y = size.height * (0.65 - 0.25 * (t * 2 - 1) * (t * 2 - 1));
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, linePaint);
      final fill = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(fill, fillPaint);
      return;
    }

    final minV = series.reduce((a, b) => a < b ? a : b);
    final maxV = series.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV).abs();
    final safeSpan = span < 1e-9 ? 1.0 : span;

    final path = Path();
    for (int i = 0; i < series.length; i++) {
      final t = i / (series.length - 1);
      final x = size.width * t;
      // Higher price => higher on chart.
      final normalized = (series[i] - minV) / safeSpan;
      final y = size.height * (1 - normalized);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, linePaint);

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fill, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    final a = values;
    final b = oldDelegate.values;
    if (identical(a, b)) return false;
    if (a == null || b == null) return true;
    if (a.length != b.length) return true;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return true;
    }
    return false;
  }
}
