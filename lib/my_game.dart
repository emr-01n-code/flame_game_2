import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flame/rendering.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flame_game_2/circle_rotator.dart';
import 'package:flame_game_2/color_switcher.dart';
import 'package:flame_game_2/ground.dart';
import 'package:flame_game_2/player.dart';
import 'package:flame_game_2/star_component.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class MyGame extends FlameGame
    with TapCallbacks, HasCollisionDetection, HasDecorator, HasTimeScale {
  late Player myPlayer;
  final List<Color> circleColors;
  bool _isResetting = false;
  final ValueNotifier<int> _currentScore = ValueNotifier(0);
  List<PositionComponent> _gameComponents = [];

  MyGame({
    this.circleColors = const [
      Colors.redAccent,
      Colors.greenAccent,
      Colors.blueAccent,
      Colors.yellowAccent,
    ],
  }) : super(
         camera: CameraComponent.withFixedResolution(width: 600, height: 1000),
       );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    decorator = PaintDecorator.blur(0);
    FlameAudio.bgm.initialize();
    Flame.images.loadAll(['finger_tap.png', 'star.png']);
    FlameAudio.audioCache.loadAll([
      'background.mp3',
      'collect.wav',
      'explosion.wav',
    ]);
    //debugMode = true;
  }

  @override
  void onMount() {
    _initializeGameComponents();
    super.onMount();
  }

  @override
  void onTapDown(TapDownEvent event) {
    myPlayer.jump();
    super.onTapDown(event);
  }

  @override
  void update(double dt) {
    final cameraY = camera.viewfinder.position.y;
    final playerY = myPlayer.position.y;
    camera.viewfinder.zoom = 1;
    if (playerY < cameraY) {
      camera.viewfinder.position = Vector2(
        camera.viewfinder.position.x,
        playerY,
      );
    }
    super.update(dt);
  }

  @override
  Color backgroundColor() => Color(0xff222222);

  void _initializeGameComponents() {
    _currentScore.value = 0;
    world.add(Ground(position: Vector2(0, 400), size: Vector2(200, 2)));
    world.add(myPlayer = Player(position: Vector2(0, 250)));
    camera.moveTo(Vector2(0, 0));
    _generateGameComponents(Vector2(0, 0));
    FlameAudio.bgm.play('background.mp3');
  }

  void _addComponent(PositionComponent component) {
    _gameComponents.add(component);
    world.add(component);
  }

  void _generateGameComponents(Vector2 position) {
    _addComponent(ColorSwitcher(position: position + Vector2(0, 180)));
    _addComponent(
      CircleRotator(
        position: position + Vector2(0, 0),
        size: Vector2(200, 200),
        thickness: 8,
      ),
    );
    _addComponent(
      StarComponent(position: position + Vector2(0, 0), size: Vector2(40, 40)),
    );

    position -= Vector2(0, 380);

    _addComponent(ColorSwitcher(position: position + Vector2(0, 180)));
    _addComponent(
      CircleRotator(
        position: position + Vector2(0, 0),
        size: Vector2(200, 200),
        thickness: 8,
      ),
    );
    _addComponent(
      StarComponent(position: position + Vector2(0, 0), size: Vector2(40, 40)),
    );

    _addComponent(ColorSwitcher(position: position + Vector2(0, -200)));
    _addComponent(
      CircleRotator(
        position: position + Vector2(0, -400),
        size: Vector2(150, 150),
        thickness: 8,
      ),
    );
    _addComponent(
      CircleRotator(
        position: position + Vector2(0, -400),
        size: Vector2(180, 180),
        thickness: 8,
      ),
    );
    _addComponent(
      StarComponent(
        position: position + Vector2(0, -400),
        size: Vector2(40, 40),
      ),
    );
  }

  Future<void> gameOver() async {
    if (_isResetting) {
      return;
    }
    _isResetting = true;
    try {
      FlameAudio.bgm.stop();
      for (var element in world.children.toList()) {
        element.removeFromParent();
      }
      await Future.delayed(Duration.zero);
      _initializeGameComponents();
    } finally {
      _isResetting = false;
    }
  }

  bool get isGamePaused => timeScale == 0;
  ValueListenable<int> get currentScore => _currentScore;

  void pauseGame() {
    //pauseEngine(); // bu şekilde yapınca decoratorlar uygulanmıyor
    FlameAudio.bgm.pause();
    (decorator as PaintDecorator).addBlur(10);
    timeScale = 0;
  }

  void resumeGame() {
    //resumeEngine();
    FlameAudio.bgm.resume();
    (decorator as PaintDecorator).addBlur(0);
    timeScale = 1;
  }

  void incrementScore() {
    _currentScore.value++;
  }

  void checkToGenerateNextBatch(StarComponent starComponent) {
    final allStars = _gameComponents.whereType<StarComponent>().toList();
    final length = allStars.length;
    for (int i = 0; i < length; i++) {
      if (starComponent == allStars[i] && i >= length - 2) {
        final lastStar = allStars.last;
        _generateGameComponents(lastStar.position - Vector2(0, 450));
        _tryToGarbageCollect(starComponent);
      }
    }
  }

  void _tryToGarbageCollect(StarComponent starComponent) {
    for (int i = 0; i < _gameComponents.length; i++) {
      if (starComponent == _gameComponents[i] && i >= 15) {
        _removeComponentsFromGame(i - 7);
        break;
      }
    }
  }

  void _removeComponentsFromGame(int n) {
    for (int i = n - 1; i >= 0; i--) {
      _gameComponents[i].removeFromParent();
      _gameComponents.removeAt(i);
    }
  }
}
