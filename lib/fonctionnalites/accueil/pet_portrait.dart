import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../donnees/pet_profile.dart';

class PetPortrait extends StatelessWidget {
  const PetPortrait({
    super.key,
    required this.profile,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final PetProfile profile;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    if (profile.photo.isNotEmpty) {
      return Image.asset(
        profile.photo,
        fit: fit,
        width: width,
        height: height,
        semanticLabel: 'Portrait de démonstration de ${profile.name}',
      );
    }

    return Semantics(
      label: 'Illustration de démonstration de ${profile.name}',
      child: CustomPaint(
        painter: _PetIllustrationPainter(
          kind: profile.kind,
          seed: profile.id.codeUnits.fold(
            0,
            (hash, character) => (hash * 31 + character) & 0x7fffffff,
          ),
        ),
        child: SizedBox(
          width: width,
          height: height,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PetIllustrationPainter extends CustomPainter {
  const _PetIllustrationPainter({required this.kind, required this.seed});

  final PetKind kind;
  final int seed;

  static const _coats = [
    Color(0xFFD59B62),
    Color(0xFF8A6751),
    Color(0xFF55545A),
    Color(0xFFE6D4B5),
    Color(0xFFB36C49),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final shortSide = math.min(size.width, size.height);
    final scale = shortSide / 300;
    final coat = _coats[seed.abs() % _coats.length];
    final background = Color.lerp(
      const Color(0xFFE8ECE4),
      const Color(0xFFF0E2D6),
      (seed.abs() % 100) / 100,
    )!;
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [background, const Color(0xFFF8F4EA)],
        ).createShader(bounds),
    );

    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center.translate(0, 12 * scale),
      120 * scale,
      Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .3),
    );
    canvas.save();
    canvas.translate(center.dx, center.dy + 15 * scale);
    canvas.scale(scale);
    _drawAnimal(canvas, coat);
    canvas.restore();
  }

  void _drawAnimal(Canvas canvas, Color coat) {
    final fur = Paint()..color = coat;
    final innerEar = Paint()..color = const Color(0xFFE7A6A0);
    final dark = Paint()..color = const Color(0xFF35413B);
    final cream = Paint()..color = const Color(0xFFFFF1D9);
    final eye = Paint()..color = const Color(0xFF27352F);

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 95), width: 138, height: 170),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 112), width: 72, height: 116),
      cream,
    );

    switch (kind) {
      case PetKind.dog:
        _drawDogEars(canvas, fur);
      case PetKind.cat:
      case PetKind.other:
        _drawPointedEars(canvas, fur, innerEar);
      case PetKind.rabbit:
        _drawRabbitEars(canvas, fur, innerEar);
      case PetKind.rodent:
        _drawRoundEars(canvas, fur, innerEar);
    }

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -9), width: 164, height: 132),
      fur,
    );
    canvas.drawCircle(const Offset(-35, -20), 8, eye);
    canvas.drawCircle(const Offset(35, -20), 8, eye);

    if (kind == PetKind.rodent || kind == PetKind.rabbit) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 19), width: 74, height: 50),
        cream,
      );
      canvas.drawCircle(const Offset(0, 3), 5, Paint()..color = innerEar.color);
      canvas.drawLine(
        const Offset(0, 8),
        const Offset(0, 31),
        Paint()
          ..color = dark.color
          ..strokeWidth = 3,
      );
      canvas.drawLine(
        const Offset(-10, 31),
        const Offset(10, 31),
        Paint()
          ..color = dark.color
          ..strokeWidth = 3,
      );
      if (kind == PetKind.rodent) {
        canvas.drawRect(
          const Rect.fromLTWH(-6, 31, 5, 10),
          Paint()..color = const Color(0xFFFFFFFF),
        );
        canvas.drawRect(
          const Rect.fromLTWH(1, 31, 5, 10),
          Paint()..color = const Color(0xFFFFFFFF),
        );
      }
      _drawWhiskers(canvas, dark);
      return;
    }

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 20), width: 58, height: 40),
      cream,
    );
    canvas.drawCircle(const Offset(0, 7), 6, dark);
    canvas.drawLine(
      const Offset(0, 13),
      const Offset(0, 31),
      Paint()
        ..color = dark.color
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      const Offset(-11, 31),
      const Offset(11, 31),
      Paint()
        ..color = dark.color
        ..strokeWidth = 3,
    );
    if (kind == PetKind.cat) _drawWhiskers(canvas, dark);
  }

  void _drawDogEars(Canvas canvas, Paint fur) {
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-77, 1), width: 40, height: 82),
      fur,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(77, 1), width: 40, height: 82),
      fur,
    );
  }

  void _drawPointedEars(Canvas canvas, Paint fur, Paint innerEar) {
    for (final side in const [-1.0, 1.0]) {
      final ear = Path()
        ..moveTo(side * 40, -55)
        ..lineTo(side * 69, -111)
        ..lineTo(side * 82, -42)
        ..close();
      canvas.drawPath(ear, fur);
      final inner = Path()
        ..moveTo(side * 50, -57)
        ..lineTo(side * 68, -91)
        ..lineTo(side * 74, -49)
        ..close();
      canvas.drawPath(inner, innerEar);
    }
  }

  void _drawRabbitEars(Canvas canvas, Paint fur, Paint innerEar) {
    for (final side in const [-1.0, 1.0]) {
      final center = Offset(side * 38, -111);
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 31, height: 112),
        fur,
      );
      canvas.drawOval(
        Rect.fromCenter(center: center.translate(0, 2), width: 13, height: 78),
        innerEar,
      );
    }
  }

  void _drawRoundEars(Canvas canvas, Paint fur, Paint innerEar) {
    for (final side in const [-1.0, 1.0]) {
      canvas.drawCircle(Offset(side * 73, -52), 24, fur);
      canvas.drawCircle(Offset(side * 73, -52), 13, innerEar);
    }
  }

  void _drawWhiskers(Canvas canvas, Paint dark) {
    final whiskers = Paint()
      ..color = dark.color.withValues(alpha: .55)
      ..strokeWidth = 2;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawLine(Offset(side * 34, 15), Offset(side * 76, 8), whiskers);
      canvas.drawLine(Offset(side * 34, 23), Offset(side * 76, 28), whiskers);
    }
  }

  @override
  bool shouldRepaint(covariant _PetIllustrationPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.seed != seed;
}
