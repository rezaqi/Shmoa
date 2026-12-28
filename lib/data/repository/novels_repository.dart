import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shimoa/data/model/novels_model_f.dart';

abstract class NovelsRepository {
  /// النسخة المحفوظة على الجهاز (تظهر فورًا وبدون إنترنت).
  Future<List<NovelsModelFire>> cached();

  /// أحدث نسخة من الخادم، وترمي استثناءً عند الفشل.
  Future<List<NovelsModelFire>> remote();
}

class FirestoreNovelsRepository implements NovelsRepository {
  @override
  Future<List<NovelsModelFire>> cached() => _get(Source.cache);

  @override
  Future<List<NovelsModelFire>> remote() =>
      _get(Source.server).timeout(const Duration(seconds: 20));

  Future<List<NovelsModelFire>> _get(Source source) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("novels")
        .get(GetOptions(source: source));
    return snapshot.docs.map(NovelsModelFire.fromFirestore).toList();
  }
}
