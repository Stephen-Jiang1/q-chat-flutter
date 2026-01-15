import 'package:flutter/material.dart';

class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    this.showImage = true,
    this.gridOverlayAlpha = 0.15,
  });

  final bool showImage;
  final double gridOverlayAlpha;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (showImage)
          Image.asset(
            'assets/images/splash-landing.png',
            fit: BoxFit.cover,
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0x61615CE8),
                Colors.black,
                Color(0x520D85E3),
              ],
              stops: [0.0, 0.60, 1.0],
            ),
          ),
        ),
        CustomPaint(
          painter: _GridPainter(
            spacing: 20,
            gridColor: const Color.fromRGBO(255, 255, 255, 0.06),
            lineWidth: 0.5,
            overlayAlpha: gridOverlayAlpha,
          ),
        ),
      ],
    );
  }
}

class AuthBackButton extends StatelessWidget {
  const AuthBackButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
  });

  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        padding: const EdgeInsets.all(8),
        onPressed: enabled ? onPressed : null,
        icon: const Icon(Icons.chevron_left, color: Colors.white, size: 26),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.title,
    required this.enabled,
    required this.onPressed,
    this.height = 56,
    this.radius = 28,
    this.fontSize = 20,
  });

  final String title;
  final bool enabled;
  final VoidCallback onPressed;
  final double height;
  final double radius;
  final double fontSize;

  static const _colors = [
    Color(0xFF615CE8),
    Color(0xFFA344FA),
    Color(0xFFFC595E),
  ];

  static const _stops = [0.0, 0.58, 1.0];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: const LinearGradient(
            colors: _colors,
            stops: _stops,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: Opacity(
          opacity: enabled ? 1.0 : 0.35,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(radius),
              onTap: enabled ? onPressed : null,
              child: Center(
                child: Text(
                  title,
                  style: TextStyle(
                    color: enabled ? Colors.white : Colors.white.withValues(alpha: 0.6),
                    fontSize: fontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthInputPill extends StatelessWidget {
  const AuthInputPill({
    super.key,
    required this.child,
    this.height = 56,
    this.radius = 18,
    this.backgroundAlpha = 0.10,
    this.borderAlpha = 0.12,
  });

  final Widget child;
  final double height;
  final double radius;
  final double backgroundAlpha;
  final double borderAlpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: backgroundAlpha),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: borderAlpha), width: 1),
      ),
      child: child,
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.spacing,
    required this.gridColor,
    required this.lineWidth,
    required this.overlayAlpha,
  });

  final double spacing;
  final Color gridColor;
  final double lineWidth;
  final double overlayAlpha;

  @override
  void paint(Canvas canvas, Size size) {
    if (overlayAlpha > 0) {
      final overlayPaint = Paint()
        ..color = Colors.black.withValues(alpha: overlayAlpha)
        ..style = PaintingStyle.fill;
      canvas.drawRect(Offset.zero & size, overlayPaint);
    }

    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    final cols = (size.width / spacing).ceil();
    final rows = (size.height / spacing).ceil();

    final path = Path();
    for (var i = 0; i <= cols; i++) {
      final x = i * spacing;
      path.moveTo(x, 0);
      path.lineTo(x, size.height);
    }
    for (var j = 0; j <= rows; j++) {
      final y = j * spacing;
      path.moveTo(0, y);
      path.lineTo(size.width, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return spacing != oldDelegate.spacing ||
        gridColor != oldDelegate.gridColor ||
        lineWidth != oldDelegate.lineWidth ||
        overlayAlpha != oldDelegate.overlayAlpha;
  }
}
