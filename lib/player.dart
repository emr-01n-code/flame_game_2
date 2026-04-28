import 'dart:async';
import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flame_game_2/circle_rotator.dart';
import 'package:flame_game_2/color_switcher.dart';
import 'package:flame_game_2/ground.dart';
import 'package:flame_game_2/my_game.dart';
import 'package:flame_game_2/star_component.dart';
import 'package:flutter/material.dart';

class Player extends PositionComponent
    with HasGameReference<MyGame>, CollisionCallbacks {
  double velocity = 0.0;
  final gravity = 280;
  final jumpSpeed = 250.0;
  bool _hasTriggeredGameOver = false;

  final double playerRadius;
  Color playerColor = Colors.white;
  final _playerPaint = Paint();

  Player({required super.position, this.playerRadius = 13})
    : super(size: Vector2.all(playerRadius * 2), anchor: Anchor.center, priority: 100);

  @override
  FutureOr<void> onLoad() {
    add(
      CircleHitbox(
        radius: playerRadius,
        anchor: anchor,
        position: size / 2,
        collisionType: CollisionType.active,
      ),
    );
    return super.onLoad();
  }

  @override
  void update(double dt) {
    position.y += velocity * dt;
    Ground ground = game.findByKeyName(Ground.keyName)!;
    if (positionOfAnchor(Anchor.bottomCenter).y > ground.position.y) {
      // positionofanchor kullanarak bottom center'ın y'si alınır.
      velocity = 0;
      position.y =
          ground.position.y -
          (size.y / 2) - // player'ın yarısı kadar yukarıda olmalıdır.
          ground.size.y /
              2; // ground'un yüksekliği 2 birim olduğu için 1 birim yukarıda olmalıdır.
    } else {
      velocity += gravity * dt;
    }
    super.update(dt);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    canvas.drawCircle(
      size.toOffset() / 2,
      playerRadius,
      _playerPaint
        ..color = playerColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  void onCollision(Set<Vector2> points, PositionComponent other) {
    if (other is ColorSwitcher) {
      other.removeFromParent();
      _changePlayerColor();
    } else if (other is CircleArc) {
      if (!_hasTriggeredGameOver && other.color != playerColor) {
        _hasTriggeredGameOver = true;
        FlameAudio.play('explosion.wav');
        game.gameOver();
      }
    } else if (other is StarComponent) {
      //other.removeFromParent();
      other.showCollectedEffect();
      game.incrementScore();
      FlameAudio.play('collect.wav');
      game.checkToGenerateNextBatch(other);
    }
    super.onCollision(points, other);
  }

  void jump() {
    velocity = -jumpSpeed;
  }

  void _changePlayerColor() {
    playerColor =
        game.circleColors[math.Random().nextInt(game.circleColors.length)];
  }
}
