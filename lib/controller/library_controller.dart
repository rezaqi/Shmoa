import 'dart:async';
import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimoa/core/class/status_request.dart';
import 'package:shimoa/core/utils/arabic_text.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/data/repository/novels_repository.dart';

enum NovelCategory {
  all("الكل"),
  beforeChrist("قبل الميلاد"),
  apostles("الرسل"),
  children("الأطفال");

  const NovelCategory(this.label);
  final String label;

  bool matches(NovelsModelFire n) => switch (this) {
        all => true,
        beforeChrist => n.isBeforeChrist,
        apostles => n.isApostle,
        children => n.isForChildren,
      };
}

/// المصدر الوحيد للقصص والمفضلة والمحفوظات، فتبقى كل الشاشات متزامنة.
class LibraryController extends GetxController {
  LibraryController(this._repository, this._prefs);

  final NovelsRepository _repository;
  final SharedPreferences _prefs;

  StatusRequest status = StatusRequest.loading;
  List<NovelsModelFire> novels = [];
  late final List<String> _favorites = _prefs.getStringList("fav") ?? [];
  late final List<String> _saved = _prefs.getStringList("save") ?? [];

  NovelCategory category = NovelCategory.all;
  String query = '';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    if (novels.isEmpty) {
      status = StatusRequest.loading;
      update();
      try {
        _show(await _repository.cached());
      } catch (e) {
        debugPrint('Novels cache: $e');
      }
    }
    try {
      _show(await _repository.remote());
      status = StatusRequest.success;
    } catch (e) {
      debugPrint('Novels server: $e');
      if (novels.isEmpty) {
        final offline = e is TimeoutException ||
            (e is FirebaseException && e.code == 'unavailable');
        status = offline ? StatusRequest.offline : StatusRequest.serverFailure;
      }
    }
    update();
  }

  void _show(List<NovelsModelFire> list) {
    if (list.isEmpty) return;
    novels = list;
    status = StatusRequest.success;
    update();
  }

  // ------------------------------ الرئيسية ------------------------------ //

  static int get _today {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  /// قصة واحدة ثابتة طوال اليوم.
  NovelsModelFire? get novelOfTheDay =>
      novels.isEmpty ? null : novels[_today % novels.length];

  /// ترتيب عشوائي يتغير يوميًا ولا يقفز مع كل تحديث للشاشة.
  List<NovelsModelFire> get suggestions {
    final today = novelOfTheDay;
    return (novels.where((n) => n != today).toList()..shuffle(Random(_today)))
        .take(8)
        .toList();
  }

  List<NovelsModelFire> byCategory(NovelCategory c) =>
      novels.where(c.matches).toList();

  // ------------------------------ البحث ------------------------------ //

  List<NovelsModelFire> get results {
    final words = normalizeArabic(query).split(RegExp(r'\s+'));
    return byCategory(category).where((n) {
      final text = normalizeArabic('${n.title} ${n.nickName}');
      return words.every(text.contains);
    }).toList();
  }

  void setCategory(NovelCategory value) {
    category = value;
    update();
  }

  void setQuery(String value) {
    query = value;
    update();
  }

  // ------------------------------ المفضلة والمحفوظات ------------------------------ //

  bool isFavorite(String id) => _favorites.contains(id);
  bool isSaved(String id) => _saved.contains(id);

  List<NovelsModelFire> get favorites => _pick(_favorites);
  List<NovelsModelFire> get saved => _pick(_saved);

  /// الأحدث إضافةً أولًا.
  List<NovelsModelFire> _pick(List<String> ids) => [
        for (final id in ids.reversed) ...novels.where((n) => n.id == id),
      ];

  void toggleFavorite(String id) => _toggle("fav", _favorites, id);
  void toggleSaved(String id) => _toggle("save", _saved, id);

  void _toggle(String key, List<String> ids, String id) {
    if (!ids.remove(id)) ids.add(id);
    _prefs.setStringList(key, ids);
    update();
  }
}
