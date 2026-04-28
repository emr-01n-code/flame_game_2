import 'dart:async';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class Ground extends PositionComponent {
  static const String keyName = 'single_ground_key';

  Ground({required super.position, required super.size})
    : super(anchor: Anchor.center, key: ComponentKey.named(keyName));

  late Sprite sprite;

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('finger_tap.png');
    // add(SpriteComponent(sprite: sprite, size: Vector2.all(100))); // sprite eklemenin bir yolu.
    await super.onLoad();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    sprite.render(
      canvas,
      size: Vector2.all(100),
      position: Vector2(56, 0),
    );
  }
}
