import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/images.dart';
import 'package:shimoa/data/model/novels_model_f.dart';

/// صورة القصة. أثناء التحميل أو عند الفشل يظهر غلاف بديل بدل مساحة فارغة.
class NovelImage extends StatelessWidget {
  final NovelsModelFire novel;
  const NovelImage({super.key, required this.novel});

  @override
  Widget build(BuildContext context) {
    final fallback = _FallbackCover(seed: novel.id.hashCode);
    if (novel.image.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: novel.image,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      memCacheWidth: 900,
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final int seed;
  const _FallbackCover({required this.seed});

  static const _tones = [
    Color(0xFF5B4A6B),
    Color(0xFF3F5673),
    Color(0xFF6B4B50),
    Color(0xFF3E5F62),
    Color(0xFF6A5A45),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_tones[seed % _tones.length], AppColor.surface],
        ),
      ),
      child: Align(
        alignment: const Alignment(0, -0.3),
        child: FractionallySizedBox(
          widthFactor: 0.6,
          heightFactor: 0.5,
          child: Image.asset(AppImage.logo,
              color: AppColor.candle.withValues(alpha: 0.75)),
        ),
      ),
    );
  }
}
