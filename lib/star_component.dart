import 'dart:math';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class StarComponent extends PositionComponent {
  StarComponent({required super.position, Vector2? size})
    : super(anchor: Anchor.center, size: size ?? Vector2.all(28));

  late Sprite _starSprite;

  final _particlesPaint = Paint();

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _starSprite = await Sprite.load('star.png');
    //decorator.addLast(PaintDecorator.tint(Colors.white)); // bu şekilde yapınca star'ın rengi değişiyor.

    add(
      CircleHitbox(
        radius: size.x / 2,
        anchor: anchor,
        position: size / 2,
        collisionType: CollisionType.passive,
      ),
    );
  }

  @override
  void render(Canvas canvas) {
    _starSprite.render(canvas, position: size / 2, size: size, anchor: anchor);
    super.render(canvas);
  }

  void showCollectedEffect() {
    final rnd = Random();
    Vector2 randomVector2() =>
        (Vector2.random(rnd) - Vector2.random(rnd)) * 100; // buradaki 100 birimlik mesafe ile parçacıkların birbirinden uzaklaşmasını sağlıyor.

    parent!.add(
      ParticleSystemComponent(
        position: position,
        particle: Particle.generate(
          count: 30,
          lifespan: 1,
          generator: (i) {
            return AcceleratedParticle(
              speed: randomVector2(),
              acceleration: randomVector2(),
              child: RotatingParticle(
                to: rnd.nextDouble() * 2 * math.pi,
                child: ComputedParticle(
                  renderer: (canvas, particle) {
                    _starSprite.render(
                      canvas,
                      size: (size / 2) * (1 - particle.progress),
                      anchor: Anchor.center,
                      overridePaint: _particlesPaint
                        ..color = Colors.yellow.withAlpha(
                          ((1 - particle.progress) * 255).toInt(),
                        ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );

    removeFromParent();
  }
}
