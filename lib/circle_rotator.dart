import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame_game_2/my_game.dart';
import 'package:flutter/material.dart';

class CircleRotator extends PositionComponent with HasGameReference<MyGame> {
  CircleRotator({
    required super.position,
    required super.size,
    this.thickness = 8,
    this.rotationSpeed = 2,
  }) : assert(
         thickness > 0,
         size!.x == size.y,
       ), // assert kullanarak thickness'in 0'dan büyük olmasını ve size'ın x ve y'sinin eşit olmasını sağlıyoruz.
       super(anchor: Anchor.center);

  final double thickness;
  final double rotationSpeed;

  @override
  void onLoad() {
    super.onLoad();
    const circle = math.pi * 2;
    final sweepAngle = circle / game.circleColors.length;
    for (var i = 0; i < game.circleColors.length ; i++) {
      add(
        CircleArc(
          color: game.circleColors[i],
          startAngle: i * sweepAngle,
          sweepAngle: sweepAngle,
        ),
      );
    }
    add(
      RotateEffect.to(
        circle,
        EffectController(
          speed: rotationSpeed,
          infinite: true,
          curve: Curves.linear,
        ),
      ),
    );
  }
}

class CircleArc extends PositionComponent with ParentIsA<CircleRotator> {
  final Color color;
  final double startAngle;
  final double sweepAngle;
  final _arcPaint = Paint();

  CircleArc({
    required this.color,
    required this.startAngle,
    required this.sweepAngle,
  }) : super(anchor: Anchor.center);

  @override
  void onMount() {
    size = parent.size;
    position = size / 2; // parent.size'ın merkezine konumlandırıyoruz.
    _addHitbox();
    super.onMount();
  }

  void _addHitbox() {
    final center = size / 2;
    const precision = 8;
    final segment = sweepAngle / (precision - 1);
    final radius = size.x / 2;
    List<Vector2> vertices = <Vector2>[];
    for (var i = 0; i < precision; i++) {
      final angle = startAngle + i * segment;
      vertices.add(
        Vector2(radius * math.cos(angle), radius * math.sin(angle)) + center,
      );
    }
    for (var i = precision - 1; i >= 0; i--) {
      final angle = startAngle + i * segment;
      vertices.add(
        Vector2(
              math.cos(angle),
              math.sin(angle),
            ) *
            (radius - parent.thickness) +
            center,
      );
    }
    add(PolygonHitbox(vertices, collisionType: CollisionType.passive));
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawArc(
      size.toRect().deflate(
        parent.thickness / 2,
      ), // parent.thickness / 2 kadar içeriden çiziyoruz.
      startAngle,
      sweepAngle,
      false,
      _arcPaint
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = parent.thickness,
    );
  }
}
