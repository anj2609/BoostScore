import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/models/credit_factor_model.dart';

class CreditFactorCard extends StatelessWidget {
  final CreditFactor factor;

  const CreditFactorCard({super.key, required this.factor});

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(factor.status);

    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EAF2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 4),

            Text(
              factor.name,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: const Color(0xFF1A1F3D),
              ),
            ),

            const SizedBox(height: 2),

            Text(
              factor.status,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),

            const SizedBox(height: 4),

            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RainbowCurvePainter(color: statusColor),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          factor.value,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1F3D),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          factor.description,
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: Color(0xFF111827),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF2ECC71);
      case 'good':
        return const Color(0xFF27AE60);
      case 'average':
        return const Color(0xFFF5A623);
      case 'poor':
        return const Color(0xFFE74C3C);
      default:
        return const Color(0xFF9CA3AF);
    }
  }
}

class _RainbowCurvePainter extends CustomPainter {
  final Color color;

  _RainbowCurvePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    
    final startY = size.height * 0.75;
    final controlY1 = -size.height * 0.05;
    final controlY2 = -size.height * 0.05;
    final endY = size.height * 0.75;
    
    path.moveTo(0, startY);
    path.cubicTo(
      size.width * 0.3, controlY1,
      size.width * 0.7, controlY2,
      size.width, endY,
    );

    final gradient = LinearGradient(
      colors: [
        Colors.transparent,
        color.withOpacity(0.6),
        color.withOpacity(0.6),
        Colors.transparent,
      ],
      stops: const [0.0, 0.2, 0.8, 1.0],
    );

    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RainbowCurvePainter oldDelegate) =>
      oldDelegate.color != color;
}
