import 'dart:math';
import 'package:material_ui/material_ui.dart';

class CustomGaugeWidget extends StatelessWidget {
  final double value;
  final double minValue;
  final double maxValue;
  final String title;
  final String unit;
  final Color primaryColor;
  final Color? warningColor;
  final double? warningThreshold;
  final double? lowWarningThreshold;
  final String? centerSubtitle;
  final IconData? icon;
  final int decimalPlaces;

  const CustomGaugeWidget({
    super.key,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.title,
    required this.unit,
    this.primaryColor = Colors.cyan,
    this.warningColor = Colors.redAccent,
    this.warningThreshold,
    this.lowWarningThreshold,
    this.centerSubtitle,
    this.icon,
    this.decimalPlaces = 0,
  });

  @override
  Widget build(BuildContext context) {
    final bool isWarning = (warningThreshold != null && value >= warningThreshold!) ||
        (lowWarningThreshold != null && value <= lowWarningThreshold!);
    final Color currentColor = isWarning ? (warningColor ?? Colors.redAccent) : primaryColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double size = min(constraints.maxWidth, constraints.maxHeight);
        if (size <= 0) return const SizedBox.shrink();

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _GaugePainter(
                  value: value.clamp(minValue, maxValue),
                  minValue: minValue,
                  maxValue: maxValue,
                  primaryColor: primaryColor,
                  warningColor: warningColor ?? Colors.redAccent,
                  warningThreshold: warningThreshold,
                  lowWarningThreshold: lowWarningThreshold,
                ),
              ),
              Padding(
                padding: EdgeInsets.all(size * 0.14),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: currentColor.withValues(alpha: 0.9),
                          size: size * 0.13,
                        ),
                        const SizedBox(height: 1),
                      ],
                      Text(
                        title.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: size * 0.075,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value.toStringAsFixed(decimalPlaces),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isWarning ? (warningColor ?? Colors.redAccent) : Colors.white,
                          fontSize: size * 0.22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                          shadows: [
                            Shadow(
                              color: currentColor.withValues(alpha: 0.6),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        unit,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: currentColor,
                          fontSize: size * 0.08,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (centerSubtitle != null) ...[
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: currentColor.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            centerSubtitle!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size * 0.07,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final double minValue;
  final double maxValue;
  final Color primaryColor;
  final Color warningColor;
  final double? warningThreshold;
  final double? lowWarningThreshold;

  _GaugePainter({
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.primaryColor,
    required this.warningColor,
    this.warningThreshold,
    this.lowWarningThreshold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    const startAngle = 135 * pi / 180;
    const sweepAngle = 270 * pi / 180;

    // Track background
    final bgPaint = Paint()
      ..color = const Color(0xFF1E2532)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Value Arc
    final percentage = ((value - minValue) / (maxValue - minValue)).clamp(0.0, 1.0);
    final activeSweep = sweepAngle * percentage;

    final isWarning = (warningThreshold != null && value >= warningThreshold!) ||
        (lowWarningThreshold != null && value <= lowWarningThreshold!);
    final activeColor = isWarning ? warningColor : primaryColor;

    final activePaint = Paint()
      ..shader = SweepGradient(
        colors: [primaryColor, activeColor],
        startAngle: startAngle,
        endAngle: startAngle + activeSweep + 0.1,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;

    if (percentage > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        activePaint,
      );
    }

    // Ticks & LEDs
    final tickPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = max(1.5, size.width * 0.015);

    const totalTicks = 24;
    for (int i = 0; i <= totalTicks; i++) {
      final tickAngle = startAngle + (sweepAngle * (i / totalTicks));
      final innerRadius = radius - (i % 4 == 0 ? size.width * 0.06 : size.width * 0.04);
      final outerRadius = radius - size.width * 0.02;

      final p1 = Offset(
        center.dx + innerRadius * cos(tickAngle),
        center.dy + innerRadius * sin(tickAngle),
      );
      final p2 = Offset(
        center.dx + outerRadius * cos(tickAngle),
        center.dy + outerRadius * sin(tickAngle),
      );

      tickPaint.color = (startAngle + (sweepAngle * (i / totalTicks)) <= startAngle + activeSweep)
          ? activeColor
          : Colors.white24;
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.warningColor != warningColor ||
        oldDelegate.warningThreshold != warningThreshold ||
        oldDelegate.lowWarningThreshold != lowWarningThreshold;
  }
}
