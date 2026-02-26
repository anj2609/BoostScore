import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

class TopActionBar extends StatelessWidget {
  final VoidCallback? onImprovementPlan;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onProfile;

  const TopActionBar({
    super.key,
    this.onImprovementPlan,
    this.onWhatsApp,
    this.onProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // "Start Improvement Plan Now" button
        Expanded(
          child: GestureDetector(
            onTap: onImprovementPlan,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  const Text(
                    '✨',
                    style: TextStyle(fontSize: 14, color: Color(0xFFE93426)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Start Improvement Plan Now',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE93426),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),

        _CircleIconButton(
          imagePath: 'assets/icons8-whatsapp-logo-94.png',
          color: AppColors.whatsappGreen,
          onTap: onWhatsApp,
          isWhatsApp: true,
        ),
        const SizedBox(width: AppSpacing.sm),

        _CircleIconButton(
          imagePath: 'assets/icons8-test-account-48.png',
          color: AppColors.profileBlue,
          onTap: onProfile,
          isProfile: true,
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData? icon;
  final String? imagePath;
  final Color color;
  final VoidCallback? onTap;
  final bool isWhatsApp;
  final bool isProfile;

  const _CircleIconButton({
    this.icon,
    this.imagePath,
    required this.color,
    this.onTap,
    this.isWhatsApp = false,
    this.isProfile = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: isProfile
              ? LinearGradient(
                  colors: [
                    const Color(0xFF8B5CF6),
                    const Color(0xFF7C3AED),
                    const Color(0xFF6D28D9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(
                  colors: [
                    color,
                    color.withOpacity(0.8),
                    color.withOpacity(0.6),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: isProfile
                  ? const Color(0xFF8B5CF6).withValues(alpha: 0.4)
                  : color.withValues(alpha: 0.3),
              blurRadius: isProfile ? 8 : 6,
              offset: const Offset(0, 2),
            ),
            if (isProfile)
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(-1, -1),
              ),
          ],
        ),
        child: imagePath != null
            ? Container(
                width: 8,
                height: 8,
                child: Image.asset(
                  imagePath!,
                  width: 8,
                  height: 8,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    print('Error loading image: $error');
                    return Icon(
                      isWhatsApp ? Icons.message : Icons.person,
                      color: Colors.white,
                      size: 10,
                    );
                  },
                ),
              )
            : isWhatsApp
            ? CustomPaint(
                size: const Size(8, 8),
                painter: WhatsAppLogoPainter(),
              )
            : Icon(icon, color: Colors.white, size: 6),
      ),
    );
  }
}

class WhatsAppLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();

    final center = Offset(size.width / 2, size.height / 2);
    final scaleFactor = size.width / 24;

    path.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 20 * scaleFactor,
          height: 18 * scaleFactor,
        ),
        Radius.circular(4 * scaleFactor),
      ),
    );

    final phonePath = Path();
    final phoneCenter = Offset(center.dx, center.dy - 1 * scaleFactor);
    phonePath.addOval(
      Rect.fromCenter(
        center: phoneCenter,
        width: 8 * scaleFactor,
        height: 8 * scaleFactor,
      ),
    );

    phonePath.addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(phoneCenter.dx - 2 * scaleFactor, phoneCenter.dy),
          width: 4 * scaleFactor,
          height: 6 * scaleFactor,
        ),
        Radius.circular(1 * scaleFactor),
      ),
    );

    canvas.drawPath(path, paint);
    canvas.drawPath(phonePath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
