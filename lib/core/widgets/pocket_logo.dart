import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class PocketLogo extends StatelessWidget {
  const PocketLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: const CustomPaint(painter: _BackpackPainter()),
    );
  }
}

Future<Uint8List> pocketLogoPng(int size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final side = size.toDouble();
  canvas.drawCircle(
    Offset(side / 2, side / 2),
    side / 2,
    Paint()..color = AppColors.cream,
  );
  final logo = side * 0.74;
  canvas.translate((side - logo) / 2, (side - logo) / 2);
  const _BackpackPainter().paint(canvas, Size.square(logo));
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

class _BackpackPainter extends CustomPainter {
  const _BackpackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Rect r(double l, double t, double rr, double b) =>
        Rect.fromLTRB(l * s, t * s, rr * s, b * s);
    Radius c(double v) => Radius.circular(v * s);

    final edgeStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.018 * s
      ..color = AppColors.orangeDeep;

    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.39, 0.05, 0.61, 0.22), c(0.08)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.04 * s
        ..color = AppColors.orangeDeep,
    );

    final strapPaint = Paint()..color = AppColors.orangeDeep;
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.1, 0.4, 0.2, 0.8), c(0.05)),
      strapPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.8, 0.4, 0.9, 0.8), c(0.05)),
      strapPaint,
    );

    final bodyRect = r(0.17, 0.15, 0.83, 0.93);
    final body = RRect.fromRectAndCorners(
      bodyRect,
      topLeft: c(0.24),
      topRight: c(0.24),
      bottomLeft: c(0.12),
      bottomRight: c(0.12),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.orangeLight, AppColors.orange],
        ).createShader(bodyRect),
    );
    canvas.drawRRect(body, edgeStroke);

    final flap = RRect.fromRectAndCorners(
      r(0.21, 0.19, 0.79, 0.44),
      topLeft: c(0.2),
      topRight: c(0.2),
      bottomLeft: c(0.1),
      bottomRight: c(0.1),
    );
    canvas.drawRRect(flap, Paint()..color = AppColors.orangeDeep);
    canvas.drawRRect(flap, edgeStroke..strokeWidth = 0.014 * s);

    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.46, 0.36, 0.54, 0.52), c(0.02)),
      Paint()..color = AppColors.orangeShadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.425, 0.43, 0.575, 0.51), c(0.025)),
      Paint()..color = AppColors.sun,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.46, 0.455, 0.54, 0.485), c(0.012)),
      Paint()..color = AppColors.sunDeep,
    );

    final pocket = RRect.fromRectAndRadius(r(0.26, 0.58, 0.74, 0.87), c(0.08));
    canvas.drawRRect(pocket, Paint()..color = AppColors.sky);
    canvas.drawRRect(
      pocket,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012 * s
        ..color = AppColors.skyDeep,
    );

    canvas.drawLine(
      Offset(0.32 * s, 0.64 * s),
      Offset(0.68 * s, 0.64 * s),
      Paint()
        ..color = AppColors.sun
        ..strokeWidth = 0.014 * s
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r(0.62, 0.63, 0.66, 0.71), c(0.015)),
      Paint()..color = AppColors.sun,
    );

    final keyhole = Paint()..color = AppColors.ink;
    final keyCenter = Offset(0.5 * s, 0.735 * s);
    canvas.drawCircle(keyCenter, 0.035 * s, keyhole);
    canvas.drawPath(
      Path()
        ..moveTo(0.485 * s, 0.745 * s)
        ..lineTo(0.515 * s, 0.745 * s)
        ..lineTo(0.53 * s, 0.81 * s)
        ..lineTo(0.47 * s, 0.81 * s)
        ..close(),
      keyhole,
    );
  }

  @override
  bool shouldRepaint(covariant _BackpackPainter oldDelegate) => false;
}
