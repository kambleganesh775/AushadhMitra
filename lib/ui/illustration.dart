import 'package:flutter/material.dart';

/// Vector artwork for the daily summary. Scales with the available space.
class MedicineIllustration extends CustomPainter {
  const MedicineIllustration();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160, size.height / 160);
    final paint = Paint()..isAntiAlias = true;
    void box(double x, double y, double w, double h, double r, int color) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          paint..color = Color(color));
    }

    void sparkle(double x, double y, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      canvas.drawPath(
          Path()
            ..moveTo(0, -9)
            ..quadraticBezierTo(0, 0, 7, 0)
            ..quadraticBezierTo(0, 0, 0, 9)
            ..quadraticBezierTo(0, 0, -7, 0)
            ..quadraticBezierTo(0, 0, 0, -9),
          paint..color = const Color(0xffffedb3));
      canvas.restore();
    }

    canvas.drawCircle(
        const Offset(85, 81), 64, paint..color = const Color(0x206af4cb));
    canvas.drawOval(const Rect.fromLTWH(18, 131, 126, 12),
        paint..color = const Color(0x33003b39));
    canvas.drawPath(
        Path()
          ..moveTo(100, 126)
          ..quadraticBezierTo(104, 66, 144, 54)
          ..quadraticBezierTo(145, 94, 100, 126),
        paint..color = const Color(0xff51ceb2));
    canvas.drawPath(
        Path()
          ..moveTo(96, 130)
          ..quadraticBezierTo(126, 86, 158, 94)
          ..quadraticBezierTo(142, 130, 96, 130),
        paint..color = const Color(0xff94e5c8));
    canvas.drawPath(
        Path()
          ..moveTo(62, 129)
          ..quadraticBezierTo(13, 118, 12, 68)
          ..quadraticBezierTo(49, 79, 62, 129),
        paint..color = const Color(0xff43c5a6));

    // Bottle and ribbed lid.
    canvas.save();
    canvas.translate(78, 79);
    canvas.rotate(.16);
    box(-24, -39, 48, 22, 6, 0xffb5ded9);
    box(-35, -28, 70, 83, 16, 0xffc2e8e1);
    box(-35, -28, 62, 78, 15, 0xfffffdf5);
    box(-29, -53, 58, 20, 6, 0xffffac60);
    box(-29, -53, 58, 15, 5, 0xffffce84);
    for (int x = -21; x <= 21; x += 7) {
      box(x.toDouble(), -50, 3, 13, 2, 0xffffa451);
    }
    box(-35, -10, 70, 46, 1, 0xff67d8bf);
    box(-35, -10, 62, 46, 1, 0xff95edd5);
    box(-6, -3, 12, 32, 3, 0xff087567);
    box(-16, 7, 32, 12, 3, 0xff087567);
    canvas.restore();

    // Two-tone capsule and a scored tablet.
    canvas.save();
    canvas.translate(40, 122);
    canvas.rotate(-.57);
    box(-27, -12, 54, 26, 13, 0xffcee9e5);
    box(-27, -12, 54, 22, 11, 0xfffffff7);
    canvas.clipRect(const Rect.fromLTWH(-30, -16, 30, 32));
    box(-27, -12, 54, 26, 13, 0xfff78555);
    box(-27, -12, 54, 21, 11, 0xffffad68);
    box(-20, -8, 10, 3, 2, 0xffffce96);
    canvas.restore();
    canvas.save();
    canvas.translate(115, 127);
    canvas.rotate(.38);
    box(-18, -8, 36, 24, 12, 0xffffab5b);
    box(-18, -12, 36, 22, 11, 0xffffdb92);
    box(-2, -12, 4, 22, 2, 0xffffad60);
    canvas.restore();
    sparkle(25, 46, 1);
    sparkle(130, 31, .8);
    sparkle(42, 19, .5);
    sparkle(144, 122, .6);
  }

  @override
  bool shouldRepaint(MedicineIllustration oldDelegate) => false;
}
