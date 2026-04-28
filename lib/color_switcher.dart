import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_game_2/my_game.dart';
import 'package:flutter/material.dart';

class ColorSwitcher extends PositionComponent
    with HasGameReference<MyGame>, CollisionCallbacks {
  ColorSwitcher({required super.position, this.radius = 20})
    : super(anchor: Anchor.center, size: Vector2.all(radius * 2));

  final double radius;
  final _circlePaint = Paint();

  @override
  void onLoad() {
    add(CircleHitbox(radius: radius, anchor: anchor, position: size / 2, collisionType: CollisionType.passive));
    super.onLoad();
  }

  @override
  void render(Canvas canvas) {
    final circle = math.pi * 2;
    final sweepAngle = circle / game.circleColors.length;
    for (var i = 0; i < game.circleColors.length; i++) {
      canvas.drawArc(
        size.toRect(),
        i * sweepAngle,
        sweepAngle,
        true,
        _circlePaint..color = game.circleColors[i],
      );
    }
    super.render(canvas);
  }
}
