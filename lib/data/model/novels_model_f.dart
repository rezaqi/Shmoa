import 'package:cloud_firestore/cloud_firestore.dart';

class NovelsModelFire {
  final String id;
  final String title;
  final String nickName;
  final String intro;
  final String story;
  final String audio;
  final String image;
  final String begin;
  final String end;

  /// "0" قبل الميلاد، "2" الرسل.
  final String bce;

  /// "0" قصص الأطفال.
  final String child;

  const NovelsModelFire({
    required this.id,
    required this.title,
    this.nickName = '',
    this.intro = '',
    this.story = '',
    this.audio = '',
    this.image = '',
    this.begin = '',
    this.end = '',
    this.bce = '1',
    this.child = '1',
  });

  factory NovelsModelFire.fromFirestore(DocumentSnapshot doc) =>
      NovelsModelFire.fromMap(
          doc.id, doc.data() as Map<String, dynamic>? ?? const {});

  factory NovelsModelFire.fromMap(String id, Map<String, dynamic> data) {
    String read(String key, [String fallback = '']) =>
        (data[key] ?? fallback).toString().trim();
    return NovelsModelFire(
      id: id,
      title: read('title'),
      nickName: read('nickname'),
      intro: read('intro'),
      story: read('story'),
      audio: read('audio'),
      image: read('image'),
      begin: read('begin'),
      end: read('end'),
      bce: read('BCE', '1'),
      child: read('child', '1'),
    );
  }

  bool get isBeforeChrist => bce == '0';
  bool get isApostle => bce == '2';
  bool get isForChildren => child == '0';
}
