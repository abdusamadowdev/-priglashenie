import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

const bool musicSupported = true;

web.HTMLAudioElement? _audio;

/// Бояд аз пахши корбар даъват шавад, вагарна браузер садоро манъ мекунад.
void playMusic(String asset) {
  final audio = _audio ??= web.HTMLAudioElement()
    ..src = ui_web.assetManager.getAssetUrl(asset)
    ..loop = true
    ..volume = .6;
  audio.play().toDart.then(
    (_) {},
    onError: (Object e) => debugPrint('Мусиқа сар нашуд: $e'),
  );
}

void pauseMusic() => _audio?.pause();
