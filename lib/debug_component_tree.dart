import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

/// Flame component ağacını konsola yazar. Breakpoint'te veya geçici olarak çağır.
///
/// [maxDepth] çok derin ağaçlarda çıktıyı sınırlar.
void debugPrintComponentTree(
  Component root, {
  String indent = '',
  int depth = 0,
  int maxDepth = 64,
}) {
  if (depth > maxDepth) {
    debugPrint('$indent... (maxDepth=$maxDepth)');
    return;
  }

  final buffer = StringBuffer(indent)..write(root.runtimeType);

  final key = root.key;
  if (key != null) {
    buffer.write(' key=$key');
  }

  if (root is PositionComponent) {
    buffer
      ..write(
        ' pos=(${root.position.x.toStringAsFixed(1)},'
        '${root.position.y.toStringAsFixed(1)})',
      )
      ..write(
        ' size=(${root.size.x.toStringAsFixed(1)},'
        '${root.size.y.toStringAsFixed(1)})',
      );
  }

  debugPrint(buffer.toString());

  for (final child in root.children) {
    debugPrintComponentTree(
      child,
      indent: '$indent  ',
      depth: depth + 1,
      maxDepth: maxDepth,
    );
  }
}
