import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

enum CardDecor { bubble, rings, diamonds, watermark, dots, waves }

class FeatureCardLook {
  const FeatureCardLook({
    required this.color,
    required this.deep,
    required this.decor,
    this.filled = false,
    this.darkText = false,
  });

  static const all = [
    FeatureCardLook(
      color: AppColors.orange,
      deep: AppColors.orangeDeep,
      decor: CardDecor.bubble,
    ),
    FeatureCardLook(
      color: AppColors.sky,
      deep: AppColors.skyDeep,
      decor: CardDecor.rings,
      filled: true,
    ),
    FeatureCardLook(
      color: Color(0xFF22B893),
      deep: Color(0xFF14946F),
      decor: CardDecor.diamonds,
    ),
    FeatureCardLook(
      color: Color(0xFF8B6CFF),
      deep: Color(0xFF6A4BE0),
      decor: CardDecor.dots,
      filled: true,
    ),
    FeatureCardLook(
      color: Color(0xFFFF5D8F),
      deep: Color(0xFFE23E72),
      decor: CardDecor.watermark,
    ),
    FeatureCardLook(
      color: AppColors.sun,
      deep: AppColors.sunDeep,
      decor: CardDecor.waves,
      filled: true,
      darkText: true,
    ),
  ];

  static FeatureCardLook forIndex(int index) => all[index % all.length];

  final Color color;
  final Color deep;
  final CardDecor decor;
  final bool filled;
  final bool darkText;

  Color soft(Brightness brightness) =>
      color.withValues(alpha: brightness == Brightness.dark ? 0.22 : 0.16);

  Color get onFilled => darkText ? AppColors.ink : Colors.white;
}

class CardDecoration extends StatelessWidget {
  const CardDecoration({super.key, required this.look, required this.icon});

  final FeatureCardLook look;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final shade = look.filled
        ? look.onFilled.withValues(alpha: look.darkText ? 0.1 : 0.16)
        : look.soft(brightness);

    return switch (look.decor) {
      CardDecor.bubble => Stack(
        children: [
          Positioned(
            top: -30,
            right: -30,
            child: _Shape(size: 100, color: shade, circle: true),
          ),
          Positioned(
            bottom: 40,
            right: -14,
            child: _Shape(
              size: 28,
              color: look.color.withValues(alpha: 0.3),
              circle: true,
            ),
          ),
        ],
      ),
      CardDecor.rings => Stack(
        children: [
          Positioned(
            top: -46,
            right: -46,
            child: _Ring(size: 130, color: shade),
          ),
          Positioned(
            top: -16,
            right: -16,
            child: _Ring(size: 70, color: shade),
          ),
          Positioned(
            bottom: -24,
            left: -24,
            child: _Shape(size: 64, color: shade, circle: true),
          ),
        ],
      ),
      CardDecor.diamonds => Stack(
        children: [
          Positioned(
            top: -18,
            right: -10,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: _Shape(size: 64, color: shade, radius: 16),
            ),
          ),
          Positioned(
            top: 40,
            right: 36,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: _Shape(
                size: 20,
                color: look.color.withValues(alpha: 0.35),
                radius: 6,
              ),
            ),
          ),
        ],
      ),
      CardDecor.dots => Stack(
        children: [
          Positioned(
            top: 14,
            right: 14,
            child: Column(
              spacing: 7,
              children: [
                for (var r = 0; r < 4; r++)
                  Row(
                    spacing: 7,
                    children: [
                      for (var c = 0; c < 4; c++)
                        _Shape(size: 6, color: shade, circle: true),
                    ],
                  ),
              ],
            ),
          ),
          Positioned(
            bottom: -40,
            right: -30,
            child: _Shape(size: 110, color: shade, circle: true),
          ),
        ],
      ),
      CardDecor.watermark => Stack(
        children: [
          Positioned(
            top: -14,
            right: -18,
            child: Transform.rotate(
              angle: -0.25,
              child: Icon(icon, size: 110, color: shade),
            ),
          ),
        ],
      ),
      CardDecor.waves => Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _WavesPainter(shade))),
        ],
      ),
    };
  }
}

class _Shape extends StatelessWidget {
  const _Shape({
    required this.size,
    required this.color,
    this.circle = false,
    this.radius = 0,
  });

  final double size;
  final Color color;
  final bool circle;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 10),
      ),
    );
  }
}

class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 2; i++) {
      final base = size.height * (0.72 + i * 0.12);
      final path = Path()..moveTo(0, base);
      path.cubicTo(
        size.width * 0.3,
        base - 26,
        size.width * 0.6,
        base + 22,
        size.width,
        base - 14,
      );
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) => oldDelegate.color != color;
}
