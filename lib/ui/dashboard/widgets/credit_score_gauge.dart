import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CreditScoreGauge extends StatefulWidget {
  final int score;
  final int minScore;
  final int maxScore;

  const CreditScoreGauge({
    super.key,
    required this.score,
    this.minScore = 300,
    this.maxScore = 900,
  });

  @override
  State<CreditScoreGauge> createState() => _CreditScoreGaugeState();
}

class _CreditScoreGaugeState extends State<CreditScoreGauge>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scoreAnimation = Tween<double>(begin: 0, end: _normalizedScore).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void didUpdateWidget(CreditScoreGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _scoreAnimation =
          Tween<double>(
            begin: _scoreAnimation.value,
            end: _normalizedScore,
          ).animate(
            CurvedAnimation(
              parent: _animController,
              curve: Curves.easeOutCubic,
            ),
          );
      _animController
        ..reset()
        ..forward();
    }
  }

  double get _normalizedScore =>
      ((widget.score - widget.minScore) / (widget.maxScore - widget.minScore))
          .clamp(0.0, 1.0);

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scoreAnimation,
      builder: (context, _) {
        final animatedScore =
            (widget.minScore +
                    _scoreAnimation.value * (widget.maxScore - widget.minScore))
                .round();
        return Column(
          children: [
            SizedBox(
              width: 230,
              height: 125,
              child: CustomPaint(
                painter: _GaugePainter(progress: _scoreAnimation.value),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: Text(
                          '$animatedScore',
                          style: GoogleFonts.inter(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: _GaugePainter.getScoreColor(
                              _scoreAnimation.value,
                            ),
                          ),
                        ),
                      ),
                    ),

                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final h = constraints.maxHeight;
                          final center = Offset(w / 2, h);
                          final outerRadius = w / 2;

                          const strokeWidth = 18.0;
                          final tickRadiusOuter = outerRadius - strokeWidth - 8;
                          final arrowRadius = tickRadiusOuter - 22;

                          final angle = pi + (_scoreAnimation.value * pi);
                          final pos = Offset(
                            center.dx + arrowRadius * cos(angle),
                            center.dy + arrowRadius * sin(angle),
                          );

                          return Stack(
                            children: [
                              Positioned(
                                left: pos.dx - 9,
                                top: pos.dy - 7,
                                child: CustomPaint(
                                  size: const Size(18, 14),
                                  painter: _TrianglePainter(angle: angle),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${widget.minScore}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  Text(
                    '${widget.maxScore}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;

  _GaugePainter({required this.progress});

  static const List<Color> sectionColors = [
    Color(0xFFDC2626),
    Color(0xFFEA580C), 
    Color(0xFFCA8A04),
    Color(0xFF16A34A),
    Color(0xFF059669),
  ];

  static Color getScoreColor(double progress) {
    int index = (progress * sectionColors.length).floor();
    if (index >= sectionColors.length) index = sectionColors.length - 1;
    return sectionColors[index];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final outerRadius = size.width / 2;
    const strokeWidth = 18.0;
    const startAngle = pi;
    const totalSweep = pi;

    final arcStartAngle = startAngle;
    final arcSweep = totalSweep;

    final segmentCount = sectionColors.length;
    const gapSweep = 0.006;
    final segmentSweep =
        (arcSweep - (segmentCount - 1) * gapSweep) / segmentCount;

    // 1. Draw outer colored segments
    for (int i = 0; i < segmentCount; i++) {
      final segStart = arcStartAngle + i * (segmentSweep + gapSweep);
      final paint = Paint()
        ..color = sectionColors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius - strokeWidth / 2),
        segStart,
        segmentSweep,
        false,
        paint,
      );
    }

    final separatorPaint = Paint()
      ..color = const Color(0xFFEEF2F7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.butt;

    for (int i = 1; i < segmentCount; i++) {
      final sepAngle = arcStartAngle + i * (segmentSweep + gapSweep) - gapSweep / 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerRadius - strokeWidth / 2),
        sepAngle,
        gapSweep,
        false,
        separatorPaint,
      );
    }

    // 2. Draw inner tick marks matching segment colors
    final tickRadiusOuter = outerRadius - strokeWidth - 8;
    final tickRadiusInner = tickRadiusOuter - 10;

    const numTicks = 60;
    for (int i = 0; i <= numTicks; i++) {
      final tickAngle = arcStartAngle + (i / numTicks) * arcSweep;

      Color tickColor = sectionColors.last;
      for (int s = 0; s < segmentCount; s++) {
        final segStart = arcStartAngle + s * (segmentSweep + gapSweep);
        final segEnd = segStart + segmentSweep;
        if (tickAngle <= segEnd + gapSweep / 2) {
          tickColor = sectionColors[s];
          break;
        }
      }

      final paint = Paint()
        ..color = tickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      canvas.drawLine(
        Offset(
          center.dx + tickRadiusInner * cos(tickAngle),
          center.dy + tickRadiusInner * sin(tickAngle),
        ),
        Offset(
          center.dx + tickRadiusOuter * cos(tickAngle),
          center.dy + tickRadiusOuter * sin(tickAngle),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _TrianglePainter extends CustomPainter {
  final double angle;

  _TrianglePainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6B7280)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(angle);

    final path = Path();
    path.moveTo(size.width * 0.48, 0);
    path.lineTo(-size.width * 0.52, -size.height * 0.22);
    path.lineTo(-size.width * 0.52, size.height * 0.22);
    path.close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.angle != angle;
}
