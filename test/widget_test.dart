import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/core/class/status_request.dart';
import 'package:shimoa/core/services/services.dart';
import 'package:shimoa/core/utils/arabic_text.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/data/repository/novels_repository.dart';
import 'package:shimoa/main.dart';

const _novels = [
  NovelsModelFire(
      id: "a",
      title: "الأنبا بولا",
      nickName: "أول السواح",
      story: "@ نشأته ✞ ^ وُلد في مصر"),
  NovelsModelFire(id: "b", title: "إيليا النبى", bce: "0"),
  NovelsModelFire(id: "c", title: "مار مرقس", bce: "2"),
  NovelsModelFire(id: "d", title: "أبانوب", child: "0"),
];

class _FakeRepository implements NovelsRepository {
  Object? error;
  List<NovelsModelFire> cache = [];

  @override
  Future<List<NovelsModelFire>> cached() async => cache;

  @override
  Future<List<NovelsModelFire>> remote() async =>
      error == null ? _novels : throw error!;
}

Future<LibraryController> _controller(_FakeRepository repo,
    [Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final c = LibraryController(repo, await SharedPreferences.getInstance());
  await c.load();
  return c;
}

void main() {
  final unavailable =
      FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');

  group('parseStory', () {
    test('يستخرج العناوين وينظف الرموز', () {
      final parts = parseStory(
          "@ @ نشأته ✞ ^ وُلد   في مصر ^ ثم رحل @ حياته          عاش ناسكًا");
      expect(parts.map((p) => p.heading), ["نشأته", "حياته"]);
      expect(parts.map((p) => p.body), ["وُلد في مصر\n\nثم رحل", "عاش ناسكًا"]);
    });

    test('لا يفقد نصًا بلا عنوان أو يبدأ بصليب', () {
      expect(parseStory("✞ حياته ✞ نص").single.body, contains("نص"));
      expect(parseStory("نص عادي").single.heading, isNull);
      expect(parseStory("نص عادي").single.body, "نص عادي");
      expect(parseStory(""), isEmpty);
    });
  });

  group('LibraryController', () {
    test('البحث يتجاهل الهمزات واللقب مشمول والأقسام صحيحة', () async {
      final c = await _controller(_FakeRepository());
      c.setQuery("الانبا");
      expect(c.results.single.id, "a");
      c.setQuery("اول السواح");
      expect(c.results.single.id, "a");
      c.setQuery("");
      c.setCategory(NovelCategory.beforeChrist);
      expect(c.results.single.id, "b");
      c.setCategory(NovelCategory.apostles);
      expect(c.results.single.id, "c");
      c.setCategory(NovelCategory.children);
      expect(c.results.single.id, "d");
    });

    test('يحافظ على المفضلة القديمة ويحفظ التغييرات', () async {
      final c = await _controller(_FakeRepository(), {
        "fav": ["b"]
      });
      expect(c.favorites.single.id, "b");
      c.toggleFavorite("a");
      c.toggleFavorite("b");
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList("fav"), ["a"]);
    });

    test('بدون إنترنت: خطأ إن لم توجد نسخة محفوظة وإلا تظهر', () async {
      final repo = _FakeRepository()..error = unavailable;
      expect((await _controller(repo)).status, StatusRequest.offline);
      repo.cache = _novels;
      expect((await _controller(repo)).status, StatusRequest.success);
      repo
        ..cache = []
        ..error = Exception("x");
      expect((await _controller(repo)).status, StatusRequest.serverFailure);
    });
  });

  group('الواجهة', () {
    Future<void> start(WidgetTester tester, _FakeRepository repo,
        {bool seen = true}) async {
      Get.reset();
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(seen ? {"step": "2"} : {});
      await initialServices();
      Get.put(LibraryController(repo, Get.find<MyServices>().sharedPref));
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
    }

    testWidgets('الترحيب ثم الرئيسية', (tester) async {
      await start(tester, _FakeRepository(), seen: false);
      await tester.tap(find.text("التالي"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("تخطي"));
      await tester.pumpAndSettle();
      expect(find.text("قصة اليوم"), findsOneWidget);
    });

    testWidgets('إضافة للمفضلة تظهر فورًا في صفحتها', (tester) async {
      await start(tester, _FakeRepository());
      await tester.tap(find.text("القصص"));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), "بولا");
      await tester.pumpAndSettle();
      await tester.tap(find.text("الأنبا بولا").last, warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip("إضافة إلى المفضلة"));
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text("المفضلة").last);
      await tester.pumpAndSettle();
      expect(find.text("لا توجد قصص بعد"), findsNothing);
      expect(find.text("الأنبا بولا"), findsWidgets);
    });

    testWidgets('حالة الخطأ ثم إعادة المحاولة', (tester) async {
      final repo = _FakeRepository()..error = unavailable;
      await start(tester, repo);
      expect(find.text("لا يوجد اتصال بالإنترنت"), findsOneWidget);
      repo.error = null;
      await tester.tap(find.text("إعادة المحاولة"));
      await tester.pumpAndSettle();
      expect(find.text("قصة اليوم"), findsOneWidget);
    });
  });
}
