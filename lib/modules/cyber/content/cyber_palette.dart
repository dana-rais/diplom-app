import 'package:flutter/painting.dart';

/// Fixed colours of the «phone screen» shown inside scenes. Every text colour
/// here is >= 4.5:1 against the colour it sits on, in both app themes.
abstract final class CyberPalette {
  static const screen = Color(0xFF262B33);
  static const onScreen = Color(0xFFFFFFFF);
  static const onScreen2 = Color(0xFFD5DAE1);
  static const bubble = Color(0xFFFFFFFF);
  static const onBubble = Color(0xFF1B1A17);
  static const onBubble2 = Color(0xFF4A463F);
  static const marker = Color(0xFFFFC21A);
  static const onMarker = Color(0xFF000000);
  static const hangUp = Color(0xFFC62828);
  static const ring = Color(0xFFD5DAE1);
}
