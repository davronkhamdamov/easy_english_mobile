import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// A reusable Google logo component that renders the official multi-colored Google "G".
class DSGoogleLogo extends StatelessWidget {
  final double size;

  const DSGoogleLogo({super.key, this.size = 20.0});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GoogleLogoPainter());
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Path()
      ..moveTo(12, 5.98)
      ..cubicTo(13.47, 5.98, 14.79, 6.48, 15.82, 7.47)
      ..lineTo(18.69, 4.6)
      ..cubicTo(16.96, 2.99, 14.7, 2, 12, 2)
      ..cubicTo(8.09, 2, 4.71, 4.24, 3.06, 7.5)
      ..lineTo(6.4, 10.1)
      ..cubicTo(7.19, 7.73, 9.4, 5.98, 12, 5.98)
      ..close();
    final yellow = Path()
      ..moveTo(6.4, 13.9)
      ..cubicTo(6, 12.67, 6, 11.33, 6.4, 10.1)
      ..lineTo(3.06, 7.5)
      ..cubicTo(1.65, 10.33, 1.65, 13.67, 3.06, 16.5)
      ..close();
    final green = Path()
      ..moveTo(12, 22)
      ..cubicTo(14.7, 22, 16.96, 21.1, 18.62, 19.58)
      ..lineTo(15.39, 17.07)
      ..cubicTo(14.49, 17.67, 13.35, 18.03, 12, 18.03)
      ..cubicTo(9.4, 18.03, 7.19, 16.27, 6.4, 13.9)
      ..lineTo(3.06, 16.5)
      ..cubicTo(4.71, 19.76, 8.09, 22, 12, 22)
      ..close();
    final blue = Path()
      ..moveTo(21.6, 12.23)
      ..cubicTo(21.6, 11.52, 21.54, 10.84, 21.42, 10.18)
      ..lineTo(12, 10.18)
      ..lineTo(12, 14.05)
      ..lineTo(17.38, 14.05)
      ..cubicTo(17.15, 15.31, 16.44, 16.37, 15.39, 17.07)
      ..lineTo(18.62, 19.58)
      ..cubicTo(20.51, 17.84, 21.6, 15.28, 21.6, 12.23)
      ..close();

    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint();
    canvas.drawPath(red, paint..color = AppColors.googleRed);
    canvas.drawPath(yellow, paint..color = AppColors.googleYellow);
    canvas.drawPath(green, paint..color = AppColors.googleGreen);
    canvas.drawPath(blue, paint..color = AppColors.googleBlue);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
