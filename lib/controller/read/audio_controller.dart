import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioNovelController extends ChangeNotifier {
  AudioNovelController() {
    _subscriptions = [
      _player.onDurationChanged.listen((d) => _set(() => total = d)),
      _player.onPositionChanged.listen((p) => _set(() => position = p)),
      _player.onPlayerComplete.listen((_) => _set(() {
            isPlaying = false;
            position = Duration.zero;
            _url = null;
          })),
    ];
  }

  final AudioPlayer _player = AudioPlayer();
  late final List<StreamSubscription<void>> _subscriptions;

  /// الملف المحمَّل حاليًا، وnull إن لم يُحمَّل شيء.
  String? _url;
  bool isPlaying = false;
  bool isLoading = false;
  bool hasError = false;
  Duration position = Duration.zero;
  Duration total = Duration.zero;
  int _request = 0;
  bool _disposed = false;

  void _set(VoidCallback change) {
    if (_disposed) return;
    change();
    notifyListeners();
  }

  Future<void> toggle(String url) async {
    if (isLoading) return;
    if (isPlaying) {
      await _player.pause();
      _set(() => isPlaying = false);
      return;
    }
    if (_url == url) {
      await _player.resume();
      _set(() => isPlaying = true);
      return;
    }

    final request = ++_request;
    _set(() {
      isLoading = true;
      hasError = false;
    });
    try {
      await _player.play(UrlSource(url));
      // خرج المستخدم من الصفحة أثناء التحميل.
      if (request != _request) return await _player.stop();
      _set(() {
        _url = url;
        isPlaying = true;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Audio: $e');
      if (request != _request) return;
      _set(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> seek(Duration to) => _player.seek(to);

  Future<void> stop() async {
    _request++;
    _url = null;
    isPlaying = false;
    isLoading = false;
    hasError = false;
    position = Duration.zero;
    total = Duration.zero;
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('Audio: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subscriptions) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
